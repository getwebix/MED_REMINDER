import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../core/constants/app_colors.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/reports/report_builder_controller.dart';
import '../../core/reports/report_options.dart';
import '../../core/reports/report_pro_rule.dart';
import '../../core/reports/report_range.dart';
import '../../core/reports/report_sharer.dart';
import '../../core/services/pro_access.dart';
import '../../core/services/report_service.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/notification_bell.dart';
import '../settings/subscription_screen.dart';
import 'report_parts.dart';
import 'report_pdf_viewer_screen.dart';

/// The Reports tab: pick a profile's date range and what to include, then
/// Generate. The data is read from Firestore and the PDF and CSV are made on
/// the phone (no server); the finished files can be previewed and shared.
///
/// All the logic lives in [ReportBuilderController]; this screen only draws it.
/// Adherence Detail's export opens it with the range chosen there.
class ReportPreviewScreen extends StatefulWidget {
  const ReportPreviewScreen({
    super.key,
    this.initialRange,
    this.initialOptions,
    this.controller,
    this.sharer,
    this.proCheck,
    this.unseenNotifications,
    this.embedded = false,
  });

  /// True when this is the Reports tab of the main shell: the shell already
  /// has the bottom bar and there is nothing to go back to, so neither the
  /// bottom bar nor the back arrow is drawn.
  final bool embedded;

  /// The sections to start with (null = the builder's default).
  final ReportOptions? initialOptions;

  /// The range of the screen we came from (ignored when it is not valid).
  final ReportRange? initialRange;

  /// For tests: a controller with fake loading.
  @visibleForTesting
  final ReportBuilderController? controller;

  @visibleForTesting
  final ReportSharer? sharer;

  /// For tests: replaces the real "is this user Pro?" check.
  @visibleForTesting
  final Future<bool> Function()? proCheck;

  /// For tests: replaces the real "how many new notifications" check.
  @visibleForTesting
  final Future<int> Function(String profileId)? unseenNotifications;

  @override
  State<ReportPreviewScreen> createState() => _ReportPreviewScreenState();
}

class _ReportPreviewScreenState extends State<ReportPreviewScreen> {
  late final ReportBuilderController _c;
  late final bool _ownsController;
  final ScrollController _scroll = ScrollController();

  late final ReportSharer _sharer =
      widget.sharer ??
      ReportSharer(
        tempDir: getTemporaryDirectory,
        share: (path, mime, subject) async {
          await SharePlus.instance.share(
            ShareParams(
              files: [XFile(path, mimeType: mime)],
              subject: subject,
            ),
          );
        },
      );
  bool _sharing = false;

  /// null until the first check has answered.
  bool? _isPro;

  Future<bool> _checkPro() async {
    final check = widget.proCheck ?? ProAccess.gate.isPro;
    bool pro;
    try {
      pro = await check();
    } catch (_) {
      pro = false; // fail closed
    }
    if (mounted) setState(() => _isPro = pro);
    return pro;
  }

  /// True when a report of [days] days may be made; otherwise the upgrade
  /// dialog has been shown.
  Future<bool> _allowDays(int days) async {
    if (!ReportProRule.needsPro(days)) return true;
    if (await _checkPro()) return true;
    if (mounted) await _showProDialog();
    return false;
  }

  Future<void> _showProDialog() {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.rptProTitle),
        content: Text(l10n.rptProBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
              );
            },
            child: Text(l10n.proGateSeePlans),
          ),
        ],
      ),
    );
  }

  Future<void> _selectPreset(int days) async {
    if (!await _allowDays(days)) return;
    _c.selectPreset(days);
  }

  AppLocalizations? _l10nAtGenerate;
  bool _rtlAtGenerate = false;

  String? get _memberId {
    final id = ProfileController.instance.memberId;
    return (id == null || id.isEmpty) ? null : id;
  }

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _c =
        widget.controller ??
        ReportBuilderController(
          initialRange: widget.initialRange,
          initialOptions:
              widget.initialOptions ??
              const ReportOptions({
                ReportSection.adherence,
                ReportSection.vitals,
              }),
          loadData: (range, options) {
            final memberId = _memberId;
            if (memberId == null) {
              throw StateError('No profile selected');
            }
            final name = ProfileController.instance.displayName.trim();
            return ReportService.instance.load(
              memberId: memberId,
              profileName: name.isEmpty ? null : name,
              range: range,
              options: options,
            );
          },
          buildFiles: (data) => ReportService.instance.buildFiles(
            data: data,
            l10n: _l10nAtGenerate!,
            rtl: _rtlAtGenerate,
          ),
        );
    _c.addListener(_onChanged);
    _checkPro();
  }

  @override
  void dispose() {
    _c.removeListener(_onChanged);
    if (_ownsController) _c.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  // ------------------------------------------------------------
  // actions
  // ------------------------------------------------------------

  Future<void> _generate() async {
    if (!await _allowDays(_c.dayCount)) return;
    if (!mounted) return;
    _l10nAtGenerate = AppLocalizations.of(context);
    _rtlAtGenerate = Directionality.of(context) == TextDirection.rtl;
    await _c.generate();
    if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _share({required bool pdf}) async {
    final files = _c.files;
    if (files == null || _sharing) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      final subject = l10n.rptShareSubject;
      if (pdf) {
        await _sharer.sharePdf(
          files.pdf,
          fileName: ReportSharer.pdfName(files.csv.fileName),
          subject: subject,
        );
      } else {
        await _sharer.shareCsv(
          files.csv.bytes,
          fileName: files.csv.fileName,
          subject: subject,
        );
      }
    } catch (e) {
      debugPrint('share failed: $e');
      messenger.showSnackBar(SnackBar(content: Text(l10n.rptShareFailed)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _openPreview() {
    final files = _c.files;
    if (files == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReportPdfViewerScreen(
          pdf: files.pdf,
          onShare: () => _share(pdf: true),
        ),
      ),
    );
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: DateTimeRange(
        start: _c.from.isAfter(_c.to) ? _c.to : _c.from,
        end: _c.to,
      ),
    );
    if (picked == null) return;
    final days = ReportRange.custom(picked.start, picked.end).dayCount;
    if (!await _allowDays(days)) return;
    _c.setCustomRange(picked.start, picked.end);
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  // ------------------------------------------------------------
  // build
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.permissionsHeader,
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
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: _c.phase == ReportBuilderPhase.ready
                        ? _buildReady()
                        : _buildForm(),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: widget.embedded
            ? null
            : AppBottomNavigation(
                currentIndex: 3,
                onTap: _onBottomNavigationTap,
              ),
      ),
    );
  }

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.permissionsHeader,
        boxShadow: [
          BoxShadow(
            color: AppColors.reportHeaderShadow,
            blurRadius: 20,
            offset: Offset(0, 4),
            spreadRadius: -2,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(widget.embedded ? 16 : 8, 6, 16, 10),
          child: Row(
            children: [
              if (!widget.embedded) ...[
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.surface,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 2),
              ],
              Expanded(
                child: Text(
                  _c.phase == ReportBuilderPhase.ready
                      ? l10n.rptReadyTitle
                      : l10n.rptTitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              NotificationBell(
                profileId: _memberId,
                unseenNotifications: widget.unseenNotifications,
                bellKey: const Key('report-bell'),
                dotKey: const Key('report-bell-dot'),
              ),
              const AppAvatar(
                size: 32,
                ringColor: AppColors.surface,
                ringWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // the form
  // ------------------------------------------------------------

  Widget _buildForm() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportLabel(l10n.rptProfile),
        const SizedBox(height: 6),
        ReportProfileCard(name: ProfileController.instance.displayName.trim()),
        const SizedBox(height: 6),
        ReportNote(l10n.rptProfileHelp),
        const SizedBox(height: 16),
        _rangeSection(),
        const SizedBox(height: 16),
        _dataSection(),
        const SizedBox(height: 16),
        _summaryCard(),
        const SizedBox(height: 16),
        _phaseMessage(),
        _generateButton(),
      ],
    );
  }

  // ---- range ----

  String _date(DateTime d) =>
      DateFormat.yMMMd(AppLocalizations.of(context).localeName).format(d);

  Widget _rangeSection() {
    final l10n = AppLocalizations.of(context);
    final errors = _c.rangeErrors;
    final String? error = errors.contains(ReportRangeError.fromAfterTo)
        ? l10n.rptErrFromAfterTo
        : errors.contains(ReportRangeError.tooLong)
        ? l10n.rptErrTooLong
        : errors.contains(ReportRangeError.inFuture)
        ? l10n.rptErrFuture
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: ReportLabel(l10n.rptDateRange)),
            const SizedBox(width: 8),
            if (_c.dayCount > 0)
              ReportDaysBadge(l10n.rptDaysTotal(_c.dayCount)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ReportRangeChip(
                label: l10n.rptPreset7,
                active: _c.activePreset == 7,
                onTap: _busyOr(() => _selectPreset(7)),
              ),
              const SizedBox(width: 8),
              ReportRangeChip(
                label: l10n.rptPreset30,
                active: _c.activePreset == 30,
                onTap: _busyOr(() => _selectPreset(30)),
                locked: _isPro == false,
              ),
              const SizedBox(width: 8),
              ReportRangeChip(
                label: l10n.rptPreset90,
                active: _c.activePreset == 90,
                onTap: _busyOr(() => _selectPreset(90)),
                locked: _isPro == false,
              ),
              const SizedBox(width: 8),
              ReportRangeChip(
                label: l10n.rptPresetCustom,
                active: _c.activePreset == null,
                onTap: _busyOr(_pickRange),
                locked: _isPro == false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ReportDateCard(
                label: l10n.rptFrom,
                value: _date(_c.from),
                icon: Icons.calendar_today_outlined,
                onTap: _busyOr(_pickRange),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ReportDateCard(
                label: l10n.rptTo,
                value: _date(_c.to),
                icon: Icons.calendar_month_outlined,
                onTap: _busyOr(_pickRange),
              ),
            ),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: 6),
          ReportNote(error, color: AppColors.permissionsErrorText),
        ],
      ],
    );
  }

  /// An action that does nothing while the report is being made.
  VoidCallback? _busyOr(VoidCallback action) => _c.isBusy ? null : action;

  // ---- sections ----

  String _sectionName(ReportSection s) {
    final l10n = AppLocalizations.of(context);
    switch (s) {
      case ReportSection.adherence:
        return l10n.rptOptAdherence;
      case ReportSection.vitals:
        return l10n.rptOptVitals;
      case ReportSection.sideEffects:
        return l10n.rptOptSideEffects;
    }
  }

  Widget _dataSection() {
    final l10n = AppLocalizations.of(context);
    final info = <ReportSection, (String, IconData, Color, Color)>{
      ReportSection.adherence: (
        l10n.rptOptAdherenceDesc,
        Icons.verified,
        AppColors.permissionsBadgeBackground.withValues(alpha: 0.3),
        AppColors.permissionsGreen,
      ),
      ReportSection.vitals: (
        l10n.rptOptVitalsDesc,
        Icons.monitor_heart,
        AppColors.reportVitalsTile.withValues(alpha: 0.4),
        AppColors.permissionsSecondary,
      ),
      ReportSection.sideEffects: (
        l10n.rptOptSideEffectsDesc,
        Icons.healing_outlined,
        AppColors.reportSurfaceContainer,
        AppColors.permissionsSecondary,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: ReportLabel(l10n.rptData)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.rptSelectedCount(_c.options.sections.length),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.permissionsSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: reportCardDecoration,
          child: Column(
            children: [
              for (final s in ReportSection.values) ...[
                if (s != ReportSection.values.first)
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(vertical: 14),
                    color: AppColors.permissionsInactiveFill,
                  ),
                ReportOptionRow(
                  title: _sectionName(s),
                  description: info[s]!.$1,
                  icon: info[s]!.$2,
                  iconBackground: info[s]!.$3,
                  iconColor: info[s]!.$4,
                  selected: _c.options.sections.contains(s),
                  onTap: () => _c.toggleSection(s),
                ),
              ],
            ],
          ),
        ),
        if (_c.options.needsHealthAccess) ...[
          const SizedBox(height: 6),
          ReportNote(l10n.rptHealthAccessNote),
        ],
      ],
    );
  }

  // ---- summary ----

  Widget _summaryCard() {
    final l10n = AppLocalizations.of(context);
    final names = [
      for (final s in ReportSection.values)
        if (_c.options.sections.contains(s)) _sectionName(s),
    ];
    return ReportSummaryCard(
      line: [
        if (_c.dayCount > 0) l10n.rptDaysTotal(_c.dayCount),
        ...names,
      ].join(' · '),
      showLargeNote: _c.isLargeRange,
    );
  }

  // ---- result messages + button ----

  Widget _phaseMessage() {
    final l10n = AppLocalizations.of(context);
    String? title;
    String? body;
    IconData icon = Icons.info_outline_rounded;
    var retry = false;

    switch (_c.phase) {
      case ReportBuilderPhase.empty:
        title = l10n.rptNoDataTitle;
        body = l10n.rptNoDataBody;
        icon = Icons.event_busy_outlined;
      case ReportBuilderPhase.tooLarge:
        title = l10n.rptTooLargeTitle;
        body = l10n.rptTooLargeBody;
        icon = Icons.unfold_more_double_outlined;
      case ReportBuilderPhase.failed:
        title = l10n.rptErrorTitle;
        body = l10n.rptErrorBody;
        icon = Icons.cloud_off_outlined;
        retry = true;
      case ReportBuilderPhase.editing:
      case ReportBuilderPhase.loading:
      case ReportBuilderPhase.building:
      case ReportBuilderPhase.ready:
        return const SizedBox.shrink();
    }

    return ReportMessageCard(
      icon: icon,
      title: title,
      body: body,
      onRetry: retry && _c.canGenerate ? _generate : null,
    );
  }

  Widget _generateButton() {
    final noProfile = _memberId == null && widget.controller == null;
    return ReportGenerateButton(
      busy: _c.isBusy,
      loading: _c.phase == ReportBuilderPhase.loading,
      enabled: _c.canGenerate && !noProfile,
      noSection: !_c.options.isValid,
      noProfile: noProfile,
      onGenerate: _generate,
    );
  }

  // ------------------------------------------------------------
  // the finished report
  // ------------------------------------------------------------

  /// A file size with the digits of the app's language (for example "1.5 MB").
  String _size(int bytes) {
    final locale = AppLocalizations.of(context).localeName;
    final whole = NumberFormat.decimalPattern(locale);
    if (bytes < 1024) {
      return '${whole.format(bytes)} B';
    }
    if (bytes < 1024 * 1024) {
      return '${whole.format((bytes / 1024).round())} KB';
    }
    final mb = NumberFormat('0.0', locale).format(bytes / (1024 * 1024));
    return '$mb MB';
  }

  Widget _buildReady() {
    final l10n = AppLocalizations.of(context);
    final data = _c.data!;
    final files = _c.files!;
    final range = data.range;

    final notes = <String>[
      for (final s in data.unavailable)
        l10n.rptSectionNotIncluded(_sectionName(s)),
      for (final s in data.truncated) l10n.rptSectionTruncated(_sectionName(s)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportReadyCard(
          period:
              '${_date(range.from)} – ${_date(range.to)} · '
              '${l10n.rptDaysTotal(range.dayCount)}',
          counts: data.adherence?.total,
          notes: notes,
          fileInfo: l10n.rptFileInfo(
            _size(files.pdf.length),
            _size(files.csv.bytes.length),
          ),
        ),
        const SizedBox(height: 16),
        ReportActionButton(
          key: const Key('report-preview'),
          icon: Icons.picture_as_pdf_outlined,
          label: l10n.rptPreviewPdf,
          filled: true,
          onTap: _sharing ? null : _openPreview,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ReportActionButton(
                key: const Key('report-share-pdf'),
                icon: Icons.share_outlined,
                label: l10n.rptSharePdf,
                onTap: _sharing ? null : () => _share(pdf: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ReportActionButton(
                key: const Key('report-share-csv'),
                icon: Icons.table_chart_outlined,
                label: l10n.rptShareCsv,
                onTap: _sharing ? null : () => _share(pdf: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: _c.edit,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            side: const BorderSide(color: AppColors.permissionsSecondary),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
          child: Text(
            l10n.rptChangeOptions,
            style: const TextStyle(
              color: AppColors.permissionsSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
