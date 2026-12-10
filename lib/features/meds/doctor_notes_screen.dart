import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/doctors/appointment_models.dart';
import '../../core/doctors/doctor_note_models.dart';
import '../../core/doctors/doctor_note_validator.dart';
import '../../core/doctors/note_day.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/queued_write.dart';
import '../../core/services/appointment_reminders.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/pro_gate_widgets.dart';
import '../../widgets/skeleton.dart';
import 'appointment_screen.dart';
import 'doctor_notes_source.dart';
import '../../core/profile/profile_access.dart';

/// Notes for Doctor: a running list of questions and notes to bring to the
/// next visit. A note stays "open" until it is ticked off after being
/// discussed, so it carries from one visit to the next.
///
/// A note can be linked to the next appointment, ticked / unticked, edited
/// (tap its text), deleted, and the discussed ones can be cleared.
///
/// The data comes from [DoctorNotesSource] (Firestore unless a test gives
/// another) for ONE profile: [profileId], or the profile selected in the app.
/// The newest 500 notes are read.
class NotesForDoctorScreen extends StatefulWidget {
  const NotesForDoctorScreen({
    super.key,
    this.source,
    this.profileId,
    this.clock,
  });

  /// Where the notes come from (null = Firestore).
  final DoctorNotesSource? source;

  /// The profile to show (null = the selected profile).
  final String? profileId;

  /// "Now" for "Today" / "Yesterday" (null = the real time).
  final DateTime Function()? clock;

  @override
  State<NotesForDoctorScreen> createState() => _NotesForDoctorScreenState();
}

class _NotesForDoctorScreenState extends State<NotesForDoctorScreen> {
  late final DoctorNotesSource _source =
      widget.source ?? FirebaseDoctorNotesSource();

  final TextEditingController _noteController = TextEditingController();

  DoctorNotesSnapshot? _data;
  bool _loading = true;
  bool _failed = false;
  bool _busy = false;
  bool _linkToNext = false;
  String? _addError;

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  String? get _memberId {
    final id = widget.profileId ?? ProfileController.instance.memberId;
    return (id == null || id.isEmpty) ? null : id;
  }

  List<DoctorNote> get _notes => _data?.notes ?? const [];
  Appointment? get _next => _data?.nextAppointment;
  bool get _canWrite => _data?.canWrite ?? true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // ============================================================
  // DATA
  // ============================================================

  /// Reads the notes. After a change the list is refreshed in place (no
  /// skeleton, no jump); the skeleton is only for the first read.
  Future<void> _load() async {
    final memberId = _memberId;
    if (memberId == null) {
      setState(() {
        _loading = false;
        _data = const DoctorNotesSnapshot(notes: []);
      });
      return;
    }

    setState(() {
      _loading = _data == null;
      _failed = false;
    });

    try {
      final data = await _source.load(memberId);
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
        if (data.nextAppointment == null) _linkToNext = false;
      });
    } catch (e) {
      debugPrint('DoctorNotes: could not load — $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        // The notes already on screen stay; a message says they may be old.
        _failed = _data == null;
      });
      if (_data != null) {
        _showMessage(AppLocalizations.of(context).notesLoadFailed);
      }
    }
  }

  int get _openCount => _notes.where((n) => n.isOpen).length;
  int get _discussedCount => _notes.where((n) => !n.isOpen).length;

  Appointment? _appointmentFor(DoctorNote note) {
    final id = note.appointmentId;
    if (id == null) return null;
    for (final a in _data?.upcoming ?? const <Appointment>[]) {
      if (a.id == id) return a;
    }
    return null;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _noteError(String text, AppLocalizations l10n) {
    final errors = DoctorNoteValidator.validate(text);
    if (errors.contains(DoctorNoteError.bodyMissing)) return l10n.notesErrEmpty;
    if (errors.contains(DoctorNoteError.bodyTooLong)) {
      return l10n.notesErrTooLong;
    }
    return null;
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  // ============================================================
  // WRITES
  // ============================================================

  /// Runs one change: plan check (when [needsPlan]), spinner, error message,
  /// "saved on this phone" notice, then refreshes the list. Returns true when
  /// the change went through.
  Future<bool> _change(
    Future<SaveOutcome> Function(String profileId) action, {
    required String failedMessage,
    String? doneMessage,
    bool needsPlan = true,
  }) async {
    final memberId = _memberId;
    if (memberId == null || _busy) return false;
    final l10n = AppLocalizations.of(context);

    if (needsPlan && !_canWrite) {
      await showProRequiredDialog(context);
      return false;
    }

    setState(() => _busy = true);
    SaveOutcome outcome;
    try {
      outcome = await action(memberId);
    } catch (e) {
      debugPrint('DoctorNotes: change failed — $e');
      if (!mounted) return false;
      setState(() => _busy = false);
      if (isProDenied(e)) {
        await showProRequiredDialog(context);
      } else {
        _showMessage(failedMessage);
      }
      return false;
    }
    if (!mounted) return true;
    setState(() => _busy = false);
    if (outcome == SaveOutcome.queued) {
      _showMessage(l10n.savedQueuedNotice);
    } else if (doneMessage != null) {
      _showMessage(doneMessage);
    }
    await _load();
    return true;
  }

  Future<void> _addNote() async {
    if (!accessAllows(context, (a) => a.canWriteHealth)) return;
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final text = _noteController.text.trim();

    if (_memberId == null) {
      _showMessage(l10n.vitalsErrNoProfile);
      return;
    }

    final problem = _noteError(text, l10n);
    setState(() => _addError = problem);
    if (problem != null) return;

    final appointmentId = _linkToNext ? _next?.id : null;
    final ok = await _change(
      (id) => _source.add(id, text, appointmentId: appointmentId),
      failedMessage: l10n.notesSaveFailed,
    );
    if (!ok || !mounted) return;
    _noteController.clear();
    FocusScope.of(context).unfocus();
    setState(() => _linkToNext = false);
  }

  Future<void> _toggleDiscussed(DoctorNote note) {
    if (!accessAllows(context, (a) => a.canWriteHealth)) return Future.value();
    final l10n = AppLocalizations.of(context);
    return _change(
      (id) => note.isOpen
          ? _source.markDone(id, note.id)
          : _source.reopen(id, note.id),
      failedMessage: l10n.notesSaveFailed,
    );
  }

  Future<void> _editNote(DoctorNote note) async {
    if (!accessAllows(context, (a) => a.canWriteHealth)) return;
    if (_busy) return;
    final l10n = AppLocalizations.of(context);

    if (!_canWrite) {
      await showProRequiredDialog(context);
      return;
    }

    final updatedText = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _EditNoteDialog(initial: note.body),
    );
    if (updatedText == null || !mounted || updatedText == note.body) return;

    await _change(
      (id) => _source.editBody(id, note.id, updatedText),
      failedMessage: l10n.notesSaveFailed,
    );
  }

  Future<bool> _confirm({
    required String title,
    String? body,
    required String action,
  }) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            key: const Key('notes-confirm-cancel'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('notes-confirm-ok'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(action, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _deleteNote(DoctorNote note) async {
    if (!accessAllows(context, (a) => a.canWriteHealth)) return;
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      title: l10n.notesDeleteTitle,
      action: l10n.notesDeleteAction,
    )) {
      return;
    }
    if (!mounted) return;
    await _change(
      (id) => _source.delete(id, note.id),
      failedMessage: l10n.notesDeleteFailed,
      doneMessage: l10n.notesDeleted,
      needsPlan: false,
    );
  }

  Future<void> _clearDiscussed() async {
    if (!accessAllows(context, (a) => a.canWriteHealth)) return;
    if (_discussedCount == 0 || _busy) return;
    final l10n = AppLocalizations.of(context);
    if (!await _confirm(
      title: l10n.notesClearTitle,
      body: l10n.notesClearBody(_discussedCount),
      action: l10n.notesClearDiscussed,
    )) {
      return;
    }
    if (!mounted) return;
    await _change(
      (id) => _source.clearDone(id),
      failedMessage: l10n.notesDeleteFailed,
      doneMessage: l10n.notesCleared,
      needsPlan: false,
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    // The status bar style is set for this screen only and reverts on pop.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerDark,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    child: _buildContent(),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNavigation(
          currentIndex: 0,
          onTap: _onBottomNavigationTap,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: AppColors.headerDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
          child: Row(
            children: [
              IconButton(
                key: const Key('notes-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.surface,
                  size: 24,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).notesTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const AppAvatar(
                size: 35,
                ringColor: AppColors.surface,
                ringWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_loading && !_failed && !_canWrite) const ProReadOnlyBanner(),
        _buildInfoBanner(),
        const SizedBox(height: 12),
        _buildAddNoteRow(),
        if (_next != null) _buildLinkSwitch(),
        const SizedBox(height: 12),
        if (_loading && _data == null)
          const SkeletonList(count: 3)
        else if (_failed && _data == null)
          _buildErrorState()
        else if (_notes.isEmpty)
          _buildEmptyState()
        else
          for (final note in _notes) ...[
            _buildNoteCard(note),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 4),
        if (_data != null) _buildSummaryRow(),
        const SizedBox(height: 14),
        _buildNextAppointmentCard(),
      ],
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.upcomingBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.textTeal.withValues(alpha: 0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.textTeal,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).notesBanner,
              style: const TextStyle(
                color: AppColors.textTeal,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ADD NOTE
  // ============================================================

  Widget _buildAddNoteRow() {
    final l10n = AppLocalizations.of(context);
    final hasError = _addError != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: TextField(
                  key: const Key('notes-input'),
                  controller: _noteController,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addNote(),
                  onChanged: (_) {
                    if (_addError != null) setState(() => _addError = null);
                  },
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(DoctorNoteLimits.bodyMax),
                  ],
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.notesAddHint,
                    hintStyle: const TextStyle(
                      color: AppColors.fieldHint,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: hasError ? AppColors.error : AppColors.textTeal,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: hasError ? AppColors.error : AppColors.primary,
                        width: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: l10n.notesAddHint,
              child: Semantics(
                button: true,
                label: l10n.notesAddHint,
                excludeSemantics: true,
                child: Material(
                  color: AppColors.primaryDark,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const Key('notes-add'),
                    onTap: _busy ? null : _addNote,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: _busy
                          ? const Padding(
                              padding: EdgeInsets.all(17),
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.surface,
                              ),
                            )
                          : const Icon(
                              Icons.add_rounded,
                              color: AppColors.surface,
                              size: 30,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              _addError!,
              key: const Key('notes-input-error'),
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  /// "Link to next appointment (Fri, Nov 20)": only when one exists.
  Widget _buildLinkSwitch() {
    final l10n = AppLocalizations.of(context);
    final label = l10n.notesLinkSwitch(_shortDate(_next!.startsAt));

    void toggle(bool v) => setState(() => _linkToNext = v);

    return Semantics(
      container: true,
      toggled: _linkToNext,
      label: label,
      onTap: _busy ? null : () => toggle(!_linkToNext),
      child: ExcludeSemantics(
        child: InkWell(
          key: const Key('notes-link'),
          onTap: _busy ? null : () => toggle(!_linkToNext),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textTeal,
                      fontSize: 12,
                    ),
                  ),
                ),
                Switch(
                  key: const Key('notes-link-switch'),
                  value: _linkToNext,
                  onChanged: _busy ? null : toggle,
                  activeThumbColor: AppColors.surface,
                  activeTrackColor: AppColors.primaryDark,
                  inactiveThumbColor: AppColors.surface,
                  inactiveTrackColor: AppColors.divider,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // NOTE CARD
  // ============================================================

  Widget _buildNoteCard(DoctorNote note) {
    final l10n = AppLocalizations.of(context);
    final discussed = !note.isOpen;
    final linked = _appointmentFor(note);

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox: green once discussed. 48 px to touch, 26 px to see.
          Semantics(
            checked: discussed,
            label: note.body,
            onTap: _busy ? null : () => _toggleDiscussed(note),
            excludeSemantics: true,
            child: InkWell(
              key: Key('note-check-${note.id}'),
              onTap: _busy ? null : () => _toggleDiscussed(note),
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: discussed ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: discussed
                            ? AppColors.primary
                            : AppColors.textTeal,
                      ),
                    ),
                    child: discussed
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: AppColors.surface,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  button: true,
                  child: InkWell(
                    key: Key('note-text-${note.id}'),
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => _editNote(note),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Text(
                        note.body,
                        style: TextStyle(
                          color: discussed
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.35,
                          decoration: discussed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                if (discussed)
                  _buildTag(l10n.notesDiscussed, discussed: true)
                else if (linked != null)
                  _buildTag(
                    l10n.notesLinkedTag(_shortDate(linked.startsAt)),
                    discussed: false,
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _formatTimestamp(
                          discussed && note.doneAt != null
                              ? note.doneAt!
                              : note.createdAt,
                        ),
                        style: const TextStyle(
                          color: AppColors.textTeal,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    IconButton(
                      key: Key('note-delete-${note.id}'),
                      tooltip: l10n.notesDeleteAction,
                      onPressed: _busy ? null : () => _deleteNote(note),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                      ),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, {required bool discussed}) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.upcomingBackground,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              discussed ? Icons.check_rounded : Icons.event_outlined,
              size: 12,
              color: AppColors.textTeal,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textTeal,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SUMMARY
  // ============================================================

  Widget _buildSummaryRow() {
    final l10n = AppLocalizations.of(context);

    // A Wrap, so a long translation or large text puts the button on its own
    // line instead of overflowing.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.notesSummary(_openCount, _discussedCount),
          key: const Key('notes-summary'),
          style: const TextStyle(
            color: AppColors.textTeal,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        TextButton(
          key: const Key('notes-clear'),
          onPressed: (_discussedCount == 0 || _busy) ? null : _clearDiscussed,
          style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
          child: Text(
            l10n.notesClearDiscussed,
            style: TextStyle(
              color: _discussedCount == 0
                  ? AppColors.fieldHint
                  : AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // NEXT APPOINTMENT — tap opens Appointments
  // ============================================================

  Widget _buildNextAppointmentCard() {
    final appointment = _next;
    if (appointment == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final who =
        _data?.nextDoctorName ??
        AppointmentTexts.typeLabel(l10n, appointment.type);

    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('notes-next'),
        borderRadius: BorderRadius.circular(12),
        onTap: _openAppointments,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.upcomingBackground,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.textTeal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.notesNextAppointment,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$who · ${_shortDate(appointment.startsAt)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textTeal,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTeal,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ERROR / EMPTY
  // ============================================================

  Widget _buildErrorState() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('notes-error'),
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: AppColors.fieldHint,
            size: 42,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.notesLoadFailed,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('notes-retry'),
            onPressed: _load,
            style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
            child: Text(l10n.notesRetry),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const Key('notes-empty'),
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.note_alt_outlined,
            color: AppColors.textTeal,
            size: 34,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.notesEmptyTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            l10n.notesEmptySubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textTeal, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _openAppointments() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const AppointmentsScreen()));
  }

  // ============================================================
  // DATE FORMAT (app language)
  // ============================================================

  String _shortDate(DateTime date) =>
      DateFormat.MMMEd(AppLocalizations.of(context).localeName).format(date);

  String _formatTimestamp(DateTime date) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final local = date.toLocal();
    final time = DateFormat.jm(locale).format(local);

    switch (NoteDayResolver.of(local, now: _now)) {
      case NoteDay.today:
        return l10n.notesToday(time);
      case NoteDay.yesterday:
        return l10n.notesYesterday(time);
      case NoteDay.other:
        return l10n.notesDateTime(DateFormat.MMMd(locale).format(local), time);
    }
  }
}

/// Owns its text controller, so the controller is disposed only when the
/// dialog (and its closing animation) is really gone.
class _EditNoteDialog extends StatefulWidget {
  const _EditNoteDialog({required this.initial});

  final String initial;

  @override
  State<_EditNoteDialog> createState() => _EditNoteDialogState();
}

class _EditNoteDialogState extends State<_EditNoteDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final value = _controller.text.trim();
    // An empty note is not saved: the dialog stays open and says why.
    if (value.isEmpty) {
      setState(() => _error = l10n.notesErrEmpty);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(
        l10n.notesEditTitle,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: TextField(
        key: const Key('notes-edit-input'),
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        inputFormatters: [
          LengthLimitingTextInputFormatter(DoctorNoteLimits.bodyMax),
        ],
        decoration: InputDecoration(
          hintText: l10n.notesEditHint,
          errorText: _error,
          filled: true,
          fillColor: AppColors.background,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('notes-edit-cancel'),
          style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('notes-edit-save'),
          style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed: _save,
          child: Text(l10n.notesSave),
        ),
      ],
    );
  }
}
