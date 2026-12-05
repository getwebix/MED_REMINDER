import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/invites/family_invite.dart';
import '../../core/invites/member_access.dart';
import '../../l10n/app_localizations.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/app_avatar.dart';
import '../../widgets/skeleton.dart';
import 'invite_member_screen.dart';
import 'permissions_source.dart';

/// Permissions: who has access to one profile and what each person may do.
/// The OWNER of the profile changes a person's role (viewer / caregiver), what
/// a caregiver may do (change medicines, record doses), whether they see
/// health data, or removes their access completely. People are added through
/// invites (Invite screen), never here.
///
/// The change reaches the person at once: the server rules read these same
/// fields on every request.
///
/// [source] is for tests (null = Firestore).
class MemberPermissionsScreen extends StatefulWidget {
  const MemberPermissionsScreen({
    super.key,
    required this.profileId,
    required this.profileName,
    this.source,
  });

  final String profileId;
  final String profileName;
  final PermissionsSource? source;

  @override
  State<MemberPermissionsScreen> createState() =>
      _MemberPermissionsScreenState();
}

class _MemberPermissionsScreenState extends State<MemberPermissionsScreen> {
  late final PermissionsSource _source =
      widget.source ??
      FirebasePermissionsSource(() => AuthRepository.instance.currentUid);

  ProfileAccess? _access;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _access == null;
      _failed = false;
    });
    try {
      final access = await _source.load(widget.profileId);
      if (!mounted) return;
      setState(() {
        _access = access;
        _loading = false;
        _failed = access == null;
      });
    } catch (e) {
      debugPrint('Permissions: could not load — $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = _access == null;
      });
      if (_access != null) {
        _showMessage(AppLocalizations.of(context).mpLoadFailed);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _name(MemberAccess m, AppLocalizations l10n) =>
      m.name.isEmpty ? l10n.mpMemberFallback : m.name;

  Future<void> _edit(MemberAccess member) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await showModalBottomSheet<_SheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditSheet(
        member: member,
        title: l10n.mpEditTitle(_name(member, l10n)),
        profileName: _access?.profileName ?? widget.profileName,
        source: _source,
        profileId: widget.profileId,
        name: _name(member, l10n),
      ),
    );
    if (outcome == null || !mounted) return;
    _showMessage(
      outcome == _SheetResult.saved
          ? l10n.mpSaved
          : l10n.mpRemoved(_name(member, l10n)),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    // The status bar style is set for this screen only and reverts on pop.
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
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    child: _buildBody(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: AppColors.permissionsHeader,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 10),
          child: Row(
            children: [
              IconButton(
                key: const Key('permissions-back'),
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
                  AppLocalizations.of(context).mpTitle,
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const AppAvatar(
                size: 34,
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
    if (_loading) return const SkeletonList(count: 3);
    final access = _access;
    if (_failed || access == null) {
      return Padding(
        key: const Key('permissions-failed'),
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Text(
              l10n.mpLoadFailed,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            TextButton(
              key: const Key('permissions-retry'),
              onPressed: _load,
              style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
              child: Text(l10n.hpRetry),
            ),
          ],
        ),
      );
    }
    if (!access.isOwner) {
      return Padding(
        key: const Key('permissions-not-owner'),
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(
          l10n.mpOnlyOwner(access.profileName),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.mpSubtitle(access.profileName),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        if (access.members.isEmpty)
          _buildEmpty(access, l10n)
        else
          for (final m in access.members) ...[
            _buildMemberCard(m, l10n),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _buildEmpty(ProfileAccess access, AppLocalizations l10n) {
    return Container(
      key: const Key('permissions-empty'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Text(
            l10n.mpEmpty(access.profileName),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.mpEmptyHint,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            key: const Key('permissions-invite'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InviteMemberScreen()),
            ),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
            label: Text(l10n.mpInvite),
          ),
        ],
      ),
    );
  }

  /// "Caregiver" / "Viewer" and what they may do.
  String _summary(MemberAccess m, AppLocalizations l10n) {
    final parts = <String>[
      if (m.role == InviteRole.caregiver && m.editMedications) l10n.invPermEdit,
      if (m.role == InviteRole.caregiver && m.logDoses) l10n.invPermLog,
      if (m.health) l10n.invPermHealth,
    ];
    if (parts.isEmpty) return l10n.mpReadOnly;
    return parts.join(' · ');
  }

  Widget _buildMemberCard(MemberAccess m, AppLocalizations l10n) {
    final joined = m.joinedAt == null
        ? null
        : l10n.mpJoined(DateFormat.yMMMd(l10n.localeName).format(m.joinedAt!));
    return Semantics(
      button: true,
      child: InkWell(
        key: Key('member-${m.uid}'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => _edit(m),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              const AppAvatar(size: 44, useSelectedProfileImage: false),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name(m, l10n),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      m.role == InviteRole.viewer
                          ? l10n.invViewer
                          : l10n.invCaregiver,
                      style: const TextStyle(
                        color: AppColors.textTeal,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _summary(m, l10n),
                      key: Key('member-summary-${m.uid}'),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                    if (joined != null)
                      Text(
                        joined,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.fieldHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _SheetResult { saved, removed }

/// The editor of one person's access.
class _EditSheet extends StatefulWidget {
  const _EditSheet({
    required this.member,
    required this.title,
    required this.profileName,
    required this.source,
    required this.profileId,
    required this.name,
  });

  final MemberAccess member;
  final String title;
  final String profileName;
  final PermissionsSource source;
  final String profileId;
  final String name;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late MemberAccess _draft = widget.member;
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    if (_draft.sameAccessAs(widget.member)) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.source.save(widget.profileId, _draft.normalized());
      if (!mounted) return;
      Navigator.of(context).pop(_SheetResult.saved);
    } catch (e) {
      debugPrint('Permissions: save failed — $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.mpSaveFailed;
      });
    }
  }

  Future<void> _remove() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.mpRemoveTitle(widget.name)),
        content: Text(l10n.mpRemoveBody(widget.name, widget.profileName)),
        actions: [
          TextButton(
            key: const Key('member-remove-cancel'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('member-remove-confirm'),
            style: TextButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.mpRemove,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.source.remove(widget.profileId, widget.member.uid);
      if (!mounted) return;
      Navigator.of(context).pop(_SheetResult.removed);
    } catch (e) {
      debugPrint('Permissions: remove failed — $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.mpRemoveFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caregiver = _draft.role == InviteRole.caregiver;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            _roleCard(
              key: 'member-role-viewer',
              title: l10n.invViewer,
              subtitle: l10n.invViewerSub,
              selected: !caregiver,
              onTap: () => setState(
                () => _draft = _draft.copyWith(role: InviteRole.viewer),
              ),
            ),
            const SizedBox(height: 8),
            _roleCard(
              key: 'member-role-caregiver',
              title: l10n.invCaregiver,
              subtitle: l10n.invCaregiverSub,
              selected: caregiver,
              onTap: () => setState(
                () => _draft = _draft.copyWith(role: InviteRole.caregiver),
              ),
            ),
            const SizedBox(height: 8),
            if (caregiver) ...[
              _switchRow(
                key: 'member-perm-edit',
                label: l10n.invPermEdit,
                value: _draft.editMedications,
                onChanged: (v) => setState(
                  () => _draft = _draft.copyWith(editMedications: v),
                ),
              ),
              _switchRow(
                key: 'member-perm-log',
                label: l10n.invPermLog,
                value: _draft.logDoses,
                onChanged: (v) =>
                    setState(() => _draft = _draft.copyWith(logDoses: v)),
              ),
            ],
            _switchRow(
              key: 'member-perm-health',
              label: l10n.invPermHealth,
              value: _draft.health,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(health: v)),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  key: const Key('member-error'),
                  style: const TextStyle(color: AppColors.error, fontSize: 13),
                ),
              ),
            const SizedBox(height: 14),
            _primary(
              key: 'member-save',
              label: _busy ? l10n.mpSaving : l10n.mpSave,
              busy: _busy,
              onTap: _save,
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              key: const Key('member-remove'),
              onPressed: _busy ? null : _remove,
              style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
              icon: const Icon(
                Icons.person_remove_outlined,
                color: AppColors.error,
                size: 18,
              ),
              label: Text(
                l10n.mpRemove,
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleCard({
    required String key,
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
        onTap: _busy ? null : onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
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
      onTap: _busy ? null : () => onChanged(!value),
      child: ExcludeSemantics(
        child: InkWell(
          key: Key(key),
          onTap: _busy ? null : () => onChanged(!value),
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
                  onChanged: _busy ? null : onChanged,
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

  Widget _primary({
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
