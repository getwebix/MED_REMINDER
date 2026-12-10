import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/invites/family_invite.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/setup_flow.dart';
import '../../repositories/auth_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import 'join_source.dart';

/// Join with a code: the other end of an invite. The person types the code
/// they were given, sees who invited them and exactly what they will be able
/// to do, and accepts. The server rules give them exactly what the invite
/// offered and no more.
///
/// An invite that does not exist, was used, revoked or has expired is said
/// plainly, before anything is changed. The person's own invite, and a profile
/// they are already on, are recognised too.
///
/// [source] and [clock] are for tests (null = Firestore and the real time).
class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key, this.source, this.clock, this.openApp});

  final JoinSource? source;

  /// Opens the app on the joined profile (null = clear the first-time setup
  /// and open the main screen, whatever was open before).
  final VoidCallback? openApp;
  final DateTime Function()? clock;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  late final JoinSource _source = widget.source ?? FirebaseJoinSource();

  final _controller = TextEditingController();
  String? _error;
  bool _busy = false;

  /// The invite found for the code, shown for acceptance.
  FamilyInvite? _invite;

  /// The profile that was joined (the invite), when it worked.
  FamilyInvite? _joined;

  DateTime get _now => widget.clock?.call() ?? DateTime.now();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  // ============================================================
  // LOOK UP
  // ============================================================

  Future<void> _lookUp() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();

    final code = InviteCode.parse(_controller.text);
    if (code == null) {
      setState(() {
        _error = l10n.joinBadCode;
        _invite = null;
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _invite = null;
    });

    try {
      final invite = await _source.lookup(code);
      if (!mounted) return;

      String? problem;
      if (invite == null) {
        problem = l10n.joinNotFound;
      } else if (invite.status == InviteStatus.revoked) {
        problem = l10n.joinRevoked;
      } else if (invite.status == InviteStatus.accepted) {
        problem = invite.acceptedBy == _source.currentUid
            ? l10n.joinAlready
            : l10n.joinUsed;
      } else if (invite.isExpired(_now)) {
        problem = l10n.joinExpired;
      } else if (invite.inviterUidIs(_source.currentUid)) {
        problem = l10n.joinOwnInvite;
      } else if (await _source.alreadyHasAccess(invite.profileId)) {
        problem = l10n.joinAlready;
      }
      if (!mounted) return;

      setState(() {
        _busy = false;
        _error = problem;
        _invite = problem == null ? invite : null;
      });
    } catch (e) {
      debugPrint('Join: lookup failed — $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.joinLookupFailed;
      });
    }
  }

  // ============================================================
  // ACCEPT
  // ============================================================

  Future<void> _accept() async {
    final invite = _invite;
    if (invite == null || _busy) return;
    final l10n = AppLocalizations.of(context);

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _source.accept(invite);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _joined = invite;
        _invite = null;
      });
    } catch (e) {
      debugPrint('Join: accept failed — $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.joinFailed;
        // The invite may be used up now: the person looks the code up again.
        _invite = null;
      });
    }
  }

  Future<void> _openProfile(FamilyInvite joined) async {
    await ProfileController.instance.selectProfile(
      memberId: joined.profileId,
      displayName: joined.profileName,
    );
    if (!mounted) return;
    final open = widget.openApp;
    if (open != null) {
      open();
      return;
    }
    // Joining during the first-time setup must not send the person back to
    // the start of that setup: it counts as done.
    final uid = AuthRepository.instance.currentUid;
    if (uid != null) SetupFlow.clear(uid);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MedRemindShell()),
      (route) => false,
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
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    child: _buildBody(),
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
                key: const Key('join-back'),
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
                  AppLocalizations.of(context).joinTitle,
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

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context);
    final joined = _joined;
    if (joined != null) return _buildJoined(joined, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.joinHint,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('join-code'),
          controller: _controller,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          onSubmitted: (_) => _lookUp(),
          onChanged: (_) {
            if (_error != null || _invite != null) {
              setState(() {
                _error = null;
                _invite = null;
              });
            }
          },
          inputFormatters: [
            LengthLimitingTextInputFormatter(20),
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 \-]')),
          ],
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
          decoration: InputDecoration(
            labelText: l10n.joinCodeLabel,
            hintText: 'XXXX-XXXX-XXXX',
            errorText: _error,
            errorMaxLines: 3,
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        _button(
          key: 'join-lookup',
          label: _busy && _invite == null ? l10n.joinChecking : l10n.joinLookUp,
          busy: _busy && _invite == null,
          onTap: _lookUp,
        ),
        if (_invite != null) ...[
          const SizedBox(height: 20),
          _buildOffer(_invite!, l10n),
        ],
      ],
    );
  }

  Widget _buildOffer(FamilyInvite invite, AppLocalizations l10n) {
    final date = DateFormat.yMMMd(l10n.localeName).format(invite.expiresAt);
    final lines = <String>[
      if (invite.role == InviteRole.viewer) l10n.joinCanView,
      if (invite.role == InviteRole.caregiver) ...[
        l10n.joinCanView,
        if (invite.editMedications) l10n.invPermEdit,
        if (invite.logDoses) l10n.invPermLog,
      ],
      if (invite.health) l10n.invPermHealth,
    ];

    return Container(
      key: const Key('join-offer'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.formAccent, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            invite.inviterName.isEmpty
                ? l10n.joinFromUnknown(invite.profileName)
                : l10n.joinFrom(invite.inviterName, invite.profileName),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            invite.role == InviteRole.viewer
                ? l10n.invViewer
                : l10n.invCaregiver,
            style: const TextStyle(
              color: AppColors.textTeal,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.joinYouCan,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: AppColors.formAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (invite.role == InviteRole.viewer)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.joinCannotChange,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text(
            l10n.joinUntil(date),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          _button(
            key: 'join-accept',
            label: _busy ? l10n.joinJoining : l10n.joinAccept,
            busy: _busy,
            onTap: _accept,
          ),
        ],
      ),
    );
  }

  Widget _buildJoined(FamilyInvite joined, AppLocalizations l10n) {
    return Column(
      key: const Key('join-done'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        const Icon(
          Icons.check_circle_rounded,
          size: 56,
          color: AppColors.formAccent,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.joinDone(joined.profileName),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 20),
        _button(
          key: 'join-open',
          label: l10n.joinOpen,
          onTap: () => _openProfile(joined),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            key: const Key('join-finish'),
            onPressed: () => Navigator.of(context).maybePop(),
            style: TextButton.styleFrom(
              minimumSize: const Size(64, 48),
              foregroundColor: AppColors.primary,
            ),
            child: Text(l10n.joinDoneButton),
          ),
        ),
      ],
    );
  }

  Widget _button({
    required String key,
    required String label,
    required VoidCallback onTap,
    bool busy = false,
  }) {
    return Semantics(
      button: true,
      enabled: !busy,
      child: InkWell(
        key: Key(key),
        borderRadius: BorderRadius.circular(14),
        onTap: busy ? null : onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: busy
                ? AppColors.formAccent.withValues(alpha: 0.6)
                : AppColors.formAccent,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy) ...[
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
