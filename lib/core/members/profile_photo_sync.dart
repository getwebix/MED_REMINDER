import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// A profile picture lives as a file on the phone that chose it. Family
/// members on other phones cannot read that file (there is no Firebase
/// Storage on the Spark plan), so a small copy goes into the profile
/// document as `avatarThumb`: a `data:image/jpeg;base64,...` text of about
/// 5-15 KB.
class ProfilePhotoSync {
  ProfilePhotoSync({FirebaseFirestore? db}) : _dbOverride = db;

  static final ProfilePhotoSync instance = ProfilePhotoSync();

  final FirebaseFirestore? _dbOverride;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  /// The longest side of the small copy, in pixels.
  static const int thumbSize = 160;

  /// Above this the copy is not stored (the server rule allows 60 000).
  static const int maxThumbLength = 50000;

  static const String _prefix = 'data:image/jpeg;base64,';

  static bool isThumb(String? value) =>
      value != null && value.startsWith(_prefix);

  /// Pure: the small JPEG copy of [bytes] as a data URI, or null when the
  /// picture cannot be read or is still too big.
  static String? thumbOf(Uint8List bytes) {
    img.Image? decoded;
    try {
      decoded = img.decodeImage(bytes);
    } catch (_) {
      // Not a picture the library can read (it throws on some inputs).
      return null;
    }
    if (decoded == null) return null;
    final oriented = img.bakeOrientation(decoded);
    final square = img.copyResizeCropSquare(oriented, size: thumbSize);
    for (final quality in [75, 60, 45]) {
      final jpg = img.encodeJpg(square, quality: quality);
      final uri = '$_prefix${base64Encode(jpg)}';
      if (uri.length <= maxThumbLength) return uri;
    }
    return null;
  }

  /// What to draw for a profile on this phone: its own file when it is here,
  /// otherwise the small copy from the document, otherwise the stored value.
  static String? pick(String? avatarPath, String? avatarThumb) {
    final path = avatarPath?.trim();
    final local =
        path != null &&
        path.isNotEmpty &&
        !path.startsWith('assets/') &&
        !path.startsWith('http');
    if (local) {
      try {
        if (File(path).existsSync()) return path;
      } catch (_) {}
    } else if (path != null && path.isNotEmpty) {
      return path;
    }
    if (isThumb(avatarThumb)) return avatarThumb;
    return path == null || path.isEmpty ? null : path;
  }

  /// Saves the picture of [profileId]: the phone path and the small copy
  /// (both removed when [path] is null). Only the owner may change the
  /// profile document; for anyone else this fails quietly and the picture
  /// stays on this phone only.
  Future<void> save(String profileId, String? path) async {
    try {
      String? thumb;
      if (path != null && !path.startsWith('assets/')) {
        final bytes = await File(path).readAsBytes();
        thumb = await compute(thumbOf, bytes);
      }
      await _db.collection('profiles').doc(profileId).update({
        'avatarPath': path,
        'avatarThumb': thumb,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Profile photo not shared (${e.runtimeType})');
    }
  }
}
