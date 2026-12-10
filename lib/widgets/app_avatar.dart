import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/profile/profile_controller.dart';
import '../core/members/profile_photo_sync.dart';

/// The one place a profile picture is drawn. [imagePath] (an asset, a file or
/// an http address) wins; without it the selected profile's picture is used
/// when [useSelectedProfileImage] is true, otherwise a person icon. A missing
/// or broken picture shows the icon.
///
/// For family members pass [useSelectedProfileImage] false, so the selected
/// profile's picture is not shown for someone without one.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.size,
    this.imagePath,
    this.useSelectedProfileImage = true,
    this.icon = Icons.person,
    this.ringColor,
    this.ringWidth = 0,
  });

  final double size;

  /// Supported values:
  /// - assets/images/profile.jpg
  /// - /device/app/documents/profiles/member.jpg
  /// - https://firebase...
  final String? imagePath;

  /// Whether the selected profile's picture is used when [imagePath] is null.
  /// False in family member lists, so each member keeps their own picture.
  final bool useSelectedProfileImage;

  final IconData icon;

  final Color? ringColor;
  final double ringWidth;

  @override
  Widget build(BuildContext context) {
    // A member's own picture does not follow the selected profile.
    if (!useSelectedProfileImage) {
      return _buildAvatar(imagePath);
    }

    return ListenableBuilder(
      listenable: ProfileController.instance,
      builder: (context, child) {
        final controller = ProfileController.instance;
        final effectiveImagePath =
            imagePath ??
            ProfilePhotoSync.pick(
              controller.profileImagePath,
              controller.sharedThumb,
            );

        return _buildAvatar(effectiveImagePath);
      },
    );
  }

  // ============================================================
  // AVATAR SHELL
  // ============================================================

  Widget _buildAvatar(String? effectiveImagePath) {
    return Container(
      width: size,
      height: size,
      padding: ringWidth > 0 ? const EdgeInsets.all(2) : null,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: (ringColor != null && ringWidth > 0)
            ? Border.all(color: ringColor!, width: ringWidth)
            : null,
      ),
      child: ClipOval(
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: _buildContent(effectiveImagePath),
        ),
      ),
    );
  }

  // ============================================================
  // CONTENT
  // ============================================================

  Widget _buildContent(String? value) {
    final path = value?.trim();

    if (path == null || path.isEmpty) {
      return _iconBox;
    }

    if (path.startsWith('data:image/')) {
      return _buildDataImage(path);
    }

    if (_isNetworkImage(path)) {
      return _buildNetworkImage(path);
    }

    if (_isAssetImage(path)) {
      return _buildAssetImage(path);
    }

    return _buildLocalFileImage(path);
  }

  // ============================================================
  // TYPE DETECTION
  // ============================================================

  bool _isNetworkImage(String path) {
    final uri = Uri.tryParse(path);

    if (uri == null) {
      return false;
    }

    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  bool _isAssetImage(String path) {
    return path.startsWith('assets/');
  }

  // ============================================================
  // ASSET IMAGE
  // ============================================================

  Widget _buildAssetImage(String path) {
    return Image.asset(
      path,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) {
        return _iconBox;
      },
    );
  }

  // ============================================================
  // SMALL COPY STORED IN THE PROFILE (data:image/jpeg;base64,...)
  // ============================================================

  static final Map<String, Uint8List> _decoded = {};

  Widget _buildDataImage(String uri) {
    Uint8List? bytes = _decoded[uri];
    if (bytes == null) {
      try {
        bytes = base64Decode(uri.substring(uri.indexOf(',') + 1));
        if (_decoded.length > 50) _decoded.clear();
        _decoded[uri] = bytes;
      } catch (_) {
        return _iconBox;
      }
    }
    return Image.memory(
      bytes,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => _iconBox,
    );
  }

  // ============================================================
  // LOCAL FILE IMAGE
  // ============================================================

  Widget _buildLocalFileImage(String path) {
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) {
        return _iconBox;
      },
    );
  }

  // ============================================================
  // NETWORK / FIREBASE STORAGE
  // ============================================================

  Widget _buildNetworkImage(String url) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return _loadingBox;
      },
      errorBuilder: (context, error, stackTrace) {
        return _iconBox;
      },
    );
  }

  // ============================================================
  // FALLBACK
  // ============================================================

  Widget get _iconBox {
    return Container(
      color: AppColors.avatarFill,
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.55, color: AppColors.fieldHint),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget get _loadingBox {
    return Container(
      color: AppColors.avatarFill,
      alignment: Alignment.center,
      child: SizedBox(
        width: size * 0.34,
        height: size * 0.34,
        child: const CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.formAccent,
        ),
      ),
    );
  }
}
