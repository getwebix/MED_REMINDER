import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/invites/family_invite.dart';
import '../../core/profile/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../main_shell.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/skeleton.dart';
import 'invite_source.dart';
import 'profiles_data.dart';

/// What the Invite screen did.
enum InviteMemberResult {
  /// A dependent profile was created.
  dependentCreated,
}

/// Invite Member: share the selected profile with another adult, or create a
/// dependent profile.
///
/// An adult is invited with a CODE the owner reads out or sends (Spark has no
/// server to send emails or texts). The code names the profile and what the
/// person may do; it works once, for 7 days, and the owner can revoke it. Only
/// the owner of a profile can invite to it.
///
/// A dependent profile (someone with no login, such as a child) is created
/// at once and managed from the owner's account.
///
/// [source], [profileId], [copy] and [share] are for tests.
class InviteMemberScreen extends StatefulWidget {
  const InviteMemberScreen({
    super.key,
    this.source,
    this.profileId,
    this.copy,
    this.share,
  });

  final InviteSource? source;
  final String? profileId;

  /// Puts text on the clipboard.
  final Future<void> Function(String text)? copy;

  /// Opens the phone's share sheet.
  final Future<void> Function(String text)? share;

  @override
  State<InviteMemberScreen> createState() => _InviteMemberScreenState();
}

enum _Kind { adult, dependent }

class _InviteMemberScreenState extends State<InviteMemberScreen> {
  late final InviteSource _source = widget.source ?? FirebaseInviteSource();

  /// The relationships offered (the stored words; shown translated).
  static const List<String> _relationships = [
    'Mother',
    'Father',
    'Son',
    'Daughter',
    'Other',
  ];

  _Kind _kind = _Kind.adult;

  InviteProfileInfo? _info;
  bool _loadingInfo = true;
  bool _infoFailed = false;

  InviteRole _role = InviteRole.viewer;
  bool _editMedications = false;
  bool _logDoses = false;
  bool _health = false;
  String? _relationship;

  final _nameController = TextEditingController();
  String? _nameError;

  bool _busy = false;
  FamilyInvite? _created;
  List<FamilyInvite> _open = const [];
  bool _openFailed = false;

  /// The open invites, without the one whose code is on screen right now.
  List<FamilyInvite> get _otherOpen =>
      _open.where((i) => i.code != _created?.code).toList();

  String? get _profileId {
    final id = widget.profileId ?? ProfileController.instance.memberId;
    return (id == null || id.isEmpty) ? null : id;
  }

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD
  // ============================================================

  Future<void> _loadInfo() async {
    final id = _profileId;
    if (id == null) {
      setState(() => _loadingInfo = false);
      return;
    }
    setState(() {
      _loadingInfo = true;
      _infoFailed = false;
    });
    try {
      final info = await _source.profileInfo(id);
      if (!mounted) return;
      setState(() {
        _info = info;
        _loadingInfo = false;
      });
      if (info != null && info.isOwner) _loadOpen();
    } catch (e) {
      debugPrint('Invite: profile not read — $e');
      if (!mounted) return;
      setState(() {
        _loadingInfo = false;
        _infoFailed = true;
      });
    }
  }

  Future<void> _loadOpen() async {
    final id = _profileId;
    if (id == null) return;
    try {
      final list = await _source.openInvites(id);
      if (!mounted) return;
      setState(() {
        _open = list;
        _openFailed = false;
      });
    } catch (e) {
      debugPrint('Invite: open invites not read — $e');
      if (!mounted) return;
      setState(() => _openFailed = true);
    }
  }

  // ============================================================
  // HELPERS
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onBottomNavigationTap(int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MedRemindShell(initialIndex: index)),
      (route) => false,
    );
  }

  String _roleLabel(AppLocalizations l10n, InviteRole role) =>
      role == InviteRole.viewer ? l10n.invViewer : l10n.invCaregiver;

  // ============================================================
  // ACTIONS
  // ============================================================

  Future<void> _createInvite() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final id = _profileId;
    final info = _info;
    if (id == null || info == null) return;

    setState(() => _busy = true);
    try {
      final invite = await _source.createInvite(
        profileId: id,
        profileName: info.name,
        offer: InviteOffer(
          role: _role,
          editMedications: _editMedications,
          logDoses: _logDoses,
          health: _health,
        ),
        relationship: _relationship,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _created = invite;
      });
      _loadOpen();
    } catch (e) {
      debugPrint('Invite: create failed — $e');
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage(l10n.invFailed);
    }
  }

  Future<void> _copyCode() async {
    final code = _created?.code;
    if (code == null) return;
    final l10n = AppLocalizations.of(context);
    final copy =
        widget.copy ?? (text) => Clipboard.setData(ClipboardData(text: text));
    await copy(InviteCode.format(code));
    if (!mounted) return;
    _showMessage(l10n.invCopied);
  }

  Future<void> _shareCode() async {
    final invite = _created;
    if (invite == null) return;
    final l10n = AppLocalizations.of(context);
    final text = l10n.invShareText(
      invite.profileName,
      InviteCode.format(invite.code),
    );
    final share =
        widget.share ??
        (String t) => SharePlus.instance.share(ShareParams(text: t));
    try {
      await share(text);
    } catch (e) {
      debugPrint('Invite: share failed — $e');
    }
  }

  Future<void> _revoke(FamilyInvite invite) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.invRevokeTitle),
        content: Text(l10n.invRevokeBody),
        actions: [
          TextButton(
            key: const Key('invite-revoke-cancel'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('invite-revoke-confirm'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.invRevoke,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _source.revoke(invite.code);
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (_created?.code == invite.code) _created = null;
      });
      _showMessage(l10n.invRevoked);
      _loadOpen();
    } catch (e) {
      debugPrint('Invite: revoke failed — $e');
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage(l10n.invRevokeFailed);
    }
  }

  Future<void> _createDependent() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) {
      setState(() => _nameError = l10n.invDepNameEmpty);
      return;
    }
    setState(() {
      _nameError = null;
      _busy = true;
    });
    try {
      await _source.createDependent(name: name, relationship: _relationship);
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage(l10n.invDepCreated(name));
      Navigator.of(context).pop(InviteMemberResult.dependentCreated);
    } catch (e) {
      debugPrint('Invite: dependent failed — $e');
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage(l10n.invDepFailed);
    }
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
                key: const Key('invite-back'),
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
                  AppLocalizations.of(context).invTitle,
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

    if (_profileId == null) {
      return _message(l10n.invNoProfile, key: 'invite-no-profile');
    }
    if (_loadingInfo) return const SkeletonList(count: 3);
    if (_infoFailed || _info == null) {
      return Column(
        children: [
          _message(l10n.invLoadFailed, key: 'invite-info-failed'),
          TextButton(
            key: const Key('invite-retry'),
            onPressed: _loadInfo,
            style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
            child: Text(l10n.hpRetry),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(l10n.invTypeSection),
        const SizedBox(height: 10),
        _typeCard(
          key: 'invite-type-adult',
          icon: Icons.person_add_alt_1_rounded,
          title: l10n.invTypeAdult,
          subtitle: l10n.invTypeAdultSub,
          selected: _kind == _Kind.adult,
          onTap: () => setState(() => _kind = _Kind.adult),
        ),
        const SizedBox(height: 10),
        _typeCard(
          key: 'invite-type-dependent',
          icon: Icons.child_care_rounded,
          title: l10n.invTypeDependent,
          subtitle: l10n.invTypeDependentSub,
          selected: _kind == _Kind.dependent,
          onTap: () => setState(() => _kind = _Kind.dependent),
        ),
        const SizedBox(height: 20),
        if (_kind == _Kind.adult) _buildAdult(l10n) else _buildDependent(l10n),
      ],
    );
  }

  Widget _message(String text, {required String key}) => Padding(
    key: Key(key),
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
    ),
  );

  Widget _section(String text) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
    ),
  );

  // ============================================================
  // ADULT
  // ============================================================

  Widget _buildAdult(AppLocalizations l10n) {
    final info = _info!;
    if (!info.isOwner) {
      return _message(l10n.invOnlyOwner(info.name), key: 'invite-not-owner');
    }

    final created = _created;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.invSharing(info.name),
          key: const Key('invite-sharing'),
          style: const TextStyle(
            color: AppColors.textTeal,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        if (created != null) ...[
          _buildCodeCard(created, l10n),
          const SizedBox(height: 16),
          _outlineButton(
            key: 'invite-another',
            label: l10n.invAnother,
            onTap: () => setState(() => _created = null),
          ),
        ] else ...[
          _section(l10n.invAccessSection),
          const SizedBox(height: 10),
          _typeCard(
            key: 'invite-role-viewer',
            icon: Icons.visibility_outlined,
            title: l10n.invViewer,
            subtitle: l10n.invViewerSub,
            selected: _role == InviteRole.viewer,
            onTap: () => setState(() => _role = InviteRole.viewer),
          ),
          const SizedBox(height: 10),
          _typeCard(
            key: 'invite-role-caregiver',
            icon: Icons.volunteer_activism_outlined,
            title: l10n.invCaregiver,
            subtitle: l10n.invCaregiverSub,
            selected: _role == InviteRole.caregiver,
            onTap: () => setState(() => _role = InviteRole.caregiver),
          ),
          const SizedBox(height: 10),
          if (_role == InviteRole.caregiver) ...[
            _switchRow(
              key: 'invite-perm-edit',
              label: l10n.invPermEdit,
              value: _editMedications,
              onChanged: (v) => setState(() => _editMedications = v),
            ),
            _switchRow(
              key: 'invite-perm-log',
              label: l10n.invPermLog,
              value: _logDoses,
              onChanged: (v) => setState(() => _logDoses = v),
            ),
          ],
          _switchRow(
            key: 'invite-perm-health',
            label: l10n.invPermHealth,
            value: _health,
            onChanged: (v) => setState(() => _health = v),
          ),
          const SizedBox(height: 14),
          _section(l10n.invRelationship),
          const SizedBox(height: 8),
          _relationshipChips(l10n),
          const SizedBox(height: 20),
          _primaryButton(
            key: 'invite-create',
            label: _busy ? l10n.invCreating : l10n.invCreate,
            busy: _busy,
            onTap: _createInvite,
          ),
        ],
        if (_otherOpen.isNotEmpty || _openFailed) ...[
          const SizedBox(height: 24),
          _section(l10n.invOpenSection),
          const SizedBox(height: 8),
          if (_openFailed)
            Text(
              l10n.invLoadFailed,
              key: const Key('invite-open-failed'),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          for (final invite in _otherOpen) _openRow(invite, l10n),
        ],
      ],
    );
  }

  Widget _buildCodeCard(FamilyInvite invite, AppLocalizations l10n) {
    return Container(
      key: const Key('invite-code-card'),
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
            l10n.invCodeTitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          // Read out loud or copied: the code is selectable text.
          SelectableText(
            InviteCode.format(invite.code),
            key: const Key('invite-code'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.invCodeNote(FirebaseInviteSource.validFor.inDays),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _outlineButton(
                  key: 'invite-copy',
                  label: l10n.invCopy,
                  icon: Icons.copy_rounded,
                  onTap: _copyCode,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _primaryButton(
                  key: 'invite-share',
                  label: l10n.invShare,
                  icon: Icons.share_rounded,
                  onTap: _shareCode,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _openRow(FamilyInvite invite, AppLocalizations l10n) {
    final date = DateFormat.yMMMd(l10n.localeName).format(invite.expiresAt);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.only(start: 14, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  InviteCode.format(invite.code),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  l10n.invOpenItem(_roleLabel(l10n, invite.role), date),
                  style: const TextStyle(
                    color: AppColors.textTeal,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            key: Key('invite-revoke-${invite.code}'),
            onPressed: _busy ? null : () => _revoke(invite),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            child: Semantics(
              label: l10n.invRevokeCode(InviteCode.format(invite.code)),
              excludeSemantics: true,
              child: Text(
                l10n.invRevoke,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DEPENDENT
  // ============================================================

  Widget _buildDependent(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.invDepNote,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        _section(l10n.invDepName),
        const SizedBox(height: 8),
        TextField(
          key: const Key('invite-dep-name'),
          controller: _nameController,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _createDependent(),
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          decoration: InputDecoration(
            hintText: l10n.invDepNameHint,
            errorText: _nameError,
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 14),
        _section(l10n.invRelationship),
        const SizedBox(height: 8),
        _relationshipChips(l10n),
        const SizedBox(height: 20),
        _primaryButton(
          key: 'invite-dep-create',
          label: _busy ? l10n.invCreating : l10n.invDepCreate,
          busy: _busy,
          onTap: _createDependent,
        ),
      ],
    );
  }

  // ============================================================
  // SMALL PARTS
  // ============================================================

  Widget _relationshipChips(AppLocalizations l10n) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final r in _relationships)
          Semantics(
            button: true,
            selected: _relationship == r,
            child: InkWell(
              key: Key('invite-rel-$r'),
              borderRadius: BorderRadius.circular(10),
              // Tapping the chosen one again clears it (it is optional).
              onTap: () =>
                  setState(() => _relationship = _relationship == r ? null : r),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: _relationship == r
                      ? AppColors.formAccent
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _relationship == r
                        ? AppColors.formAccent
                        : AppColors.divider,
                  ),
                ),
                // Centred, but only as wide as its text (a Container with an
                // alignment would stretch to the full row).
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    RelationshipTexts.of(l10n, stored: r, isSelf: false),
                    style: TextStyle(
                      color: _relationship == r
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _typeCard({
    required String key,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: Key(key),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? AppColors.successBackground : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.formAccent : AppColors.divider,
              width: selected ? 1.6 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.upcomingBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: AppColors.textTeal),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.formAccent,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switchRow({
    required String key,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Semantics(
      container: true,
      toggled: value,
      label: label,
      onTap: () => onChanged(!value),
      child: ExcludeSemantics(
        child: InkWell(
          key: Key(key),
          onTap: () => onChanged(!value),
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ),
                Switch(
                  value: value,
                  onChanged: onChanged,
                  activeThumbColor: AppColors.surface,
                  activeTrackColor: AppColors.formAccent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String key,
    required String label,
    required VoidCallback onTap,
    IconData? icon,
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
              if (busy)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else if (icon != null)
                Icon(icon, size: 18, color: Colors.white),
              if (busy || icon != null) const SizedBox(width: 8),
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

  Widget _outlineButton({
    required String key,
    required String label,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return Semantics(
      button: true,
      child: InkWell(
        key: Key(key),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.formAccent, width: 1.4),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.formAccent),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 14,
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
