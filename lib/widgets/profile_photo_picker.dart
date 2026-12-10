import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_colors.dart';
import '../core/profile/profile_controller.dart';
import '../l10n/app_localizations.dart';
import '../core/members/profile_photo_sync.dart';

/// The sheet for choosing, taking or removing the profile photo. The picture
/// is kept on this phone only.
Future<void> showProfilePhotoPicker(BuildContext context) async {
  final action = await showModalBottomSheet<_ProfilePhotoAction>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) {
      return const _ProfilePhotoPickerSheet();
    },
  );

  if (action == null || !context.mounted) {
    return;
  }

  switch (action) {
    case _ProfilePhotoAction.gallery:
      await _pickAndSaveImage(context, source: ImageSource.gallery);
      break;

    case _ProfilePhotoAction.camera:
      await _pickAndSaveImage(context, source: ImageSource.camera);
      break;

    case _ProfilePhotoAction.remove:
      await _removeProfileImage(context);
      break;
  }
}

// ============================================================
// ACTIONS
// ============================================================

enum _ProfilePhotoAction { gallery, camera, remove }

// ============================================================
// PICK + SAVE
// ============================================================

Future<void> _pickAndSaveImage(
  BuildContext context, {
  required ImageSource source,
}) async {
  final l10n = AppLocalizations.of(context);
  try {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: source,
      imageQuality: 88,
      maxWidth: 1400,
      maxHeight: 1400,
    );

    if (image == null || !context.mounted) {
      return;
    }

    await ProfileController.instance.saveProfileImage(image.path);
    await _share();

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.photoUpdated)));
  } catch (error) {
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            error is PlatformException && error.code.contains('denied')
                ? l10n.photoAccessDenied
                : l10n.photoUpdateFailed,
          ),
        ),
      );

    debugPrint('Profile image selection failed (${error.runtimeType})');
  }
}

/// The picture also goes to the profile (with a small copy), so family
/// members see it on their phones.
Future<void> _share() async {
  final id = ProfileController.instance.memberId;
  if (id == null || id.isEmpty) return;
  await ProfilePhotoSync.instance.save(
    id,
    ProfileController.instance.profileImagePath,
  );
}

// ============================================================
// REMOVE
// ============================================================

Future<void> _removeProfileImage(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  try {
    await ProfileController.instance.removeProfileImage();
    await _share();

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.photoRemoved)));
  } catch (error) {
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.photoRemoveFailed)));

    debugPrint('Profile image removal failed (${error.runtimeType})');
  }
}

// ============================================================
// BOTTOM SHEET
// ============================================================

class _ProfilePhotoPickerSheet extends StatelessWidget {
  const _ProfilePhotoPickerSheet();

  @override
  Widget build(BuildContext context) {
    final hasProfileImage = ProfileController.instance.profileImagePath != null;

    final l10n = AppLocalizations.of(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Text(
                l10n.photoTitle,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                l10n.photoSubtitle,
                style: TextStyle(color: AppColors.formSubtitle, fontSize: 14),
              ),

              const SizedBox(height: 20),

              _PhotoActionTile(
                icon: Icons.photo_library_outlined,
                title: l10n.photoGallery,
                subtitle: l10n.photoGalleryHint,
                onTap: () {
                  Navigator.of(context).pop(_ProfilePhotoAction.gallery);
                },
              ),

              const SizedBox(height: 10),

              _PhotoActionTile(
                icon: Icons.camera_alt_outlined,
                title: l10n.photoCamera,
                subtitle: l10n.photoCameraHint,
                onTap: () {
                  Navigator.of(context).pop(_ProfilePhotoAction.camera);
                },
              ),

              if (hasProfileImage) ...[
                const SizedBox(height: 10),

                _PhotoActionTile(
                  icon: Icons.delete_outline_rounded,
                  title: l10n.photoRemove,
                  subtitle: l10n.photoRemoveHint,
                  destructive: true,
                  onTap: () {
                    Navigator.of(context).pop(_ProfilePhotoAction.remove);
                  },
                ),
              ],

              const SizedBox(height: 12),

              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  l10n.cancel,
                  style: const TextStyle(
                    color: AppColors.formAccent,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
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

// ============================================================
// ACTION TILE
// ============================================================

class _PhotoActionTile extends StatelessWidget {
  const _PhotoActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final accentColor = destructive ? AppColors.error : AppColors.formAccent;

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: destructive
                      ? AppColors.hintBackground
                      : AppColors.successBackground,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accentColor, size: 23),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: destructive
                            ? AppColors.error
                            : AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.formSubtitle,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(Icons.chevron_right_rounded, color: accentColor, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
