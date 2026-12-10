import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:med_remind_app/core/members/profile_photo_sync.dart';
import 'package:med_remind_app/widgets/app_avatar.dart';

Uint8List photo(int w, int h) {
  final p = img.Image(width: w, height: h);
  img.fill(p, color: img.ColorRgb8(200, 80, 40));
  return Uint8List.fromList(img.encodeJpg(p, quality: 95));
}

void main() {
  test('a big photo becomes a small JPEG data URI', () {
    final thumb = ProfilePhotoSync.thumbOf(photo(1400, 900))!;
    expect(ProfilePhotoSync.isThumb(thumb), isTrue);
    expect(thumb.length, lessThanOrEqualTo(ProfilePhotoSync.maxThumbLength));
    final back = img.decodeJpg(UriData.parse(thumb).contentAsBytes())!;
    expect(back.width, ProfilePhotoSync.thumbSize);
    expect(back.height, ProfilePhotoSync.thumbSize);
  });

  test('something that is not a picture gives no copy', () {
    expect(ProfilePhotoSync.thumbOf(Uint8List.fromList([1, 2, 3])), isNull);
  });

  group('what is drawn on this phone', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('photo'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('the phone that chose it uses its own file', () {
      final f = File('${dir.path}/p.jpg')..writeAsBytesSync(photo(10, 10));
      expect(
        ProfilePhotoSync.pick(f.path, 'data:image/jpeg;base64,AA'),
        f.path,
      );
    });

    test('another phone (no such file) uses the small copy', () {
      expect(
        ProfilePhotoSync.pick(
          '${dir.path}/missing.jpg',
          'data:image/jpeg;base64,AA',
        ),
        'data:image/jpeg;base64,AA',
      );
    });

    test('no copy: the stored value (the avatar shows the icon)', () {
      expect(
        ProfilePhotoSync.pick('${dir.path}/missing.jpg', null),
        '${dir.path}/missing.jpg',
      );
      expect(ProfilePhotoSync.pick(null, null), isNull);
    });

    test('assets and web addresses are kept as they are', () {
      expect(
        ProfilePhotoSync.pick('assets/images/x.png', null),
        'assets/images/x.png',
      );
    });
  });

  testWidgets('the avatar draws the small copy', (t) async {
    final thumb = ProfilePhotoSync.thumbOf(photo(300, 300))!;
    await t.pumpWidget(
      MaterialApp(
        home: AppAvatar(
          size: 48,
          imagePath: thumb,
          useSelectedProfileImage: false,
        ),
      ),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.person), findsNothing);
  });

  testWidgets('a broken copy shows the person icon', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: AppAvatar(
          size: 48,
          imagePath: 'data:image/jpeg;base64,%%%',
          useSelectedProfileImage: false,
        ),
      ),
    );
    expect(find.byIcon(Icons.person), findsOneWidget);
  });
}
