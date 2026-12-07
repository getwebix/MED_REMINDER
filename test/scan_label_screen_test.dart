import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/services/camera_service.dart';
import 'package:med_remind_app/core/services/ocr_service.dart';
import 'package:med_remind_app/features/meds/scan_label_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/medication_scan_result.dart';

class FakeCamera implements CameraService {
  FakeCamera({this.ready = true, this.photos = const []});

  final bool ready;
  final List<String> photos;
  int taken = 0;
  int streams = 0;
  bool disposed = false;
  bool _flash = false;
  int initCalls = 0;

  @override
  Future<bool> initialize() async {
    initCalls++;
    return ready;
  }

  bool denied = false;

  @override
  bool get permissionDenied => denied;

  @override
  Widget preview() => const SizedBox.expand(key: Key('fake-preview'));

  @override
  Future<void> startImageStream(void Function(CameraImage) onImage) async {
    streams++;
  }

  @override
  Future<void> stopImageStream() async {}

  @override
  Future<XFile?> captureDocument() async {
    final path = photos.isEmpty ? null : photos[taken++ % photos.length];
    return path == null ? null : XFile(path);
  }

  @override
  Future<XFile?> pickFromGallery() async {
    final path = photos.isEmpty ? null : photos.first;
    return path == null ? null : XFile(path);
  }

  @override
  bool get flashOn => _flash;

  @override
  Future<bool> toggleFlash() async => _flash = !_flash;

  @override
  CameraController? get controller => null;

  @override
  int get sensorOrientation => 0;

  @override
  CameraLensDirection get lensDirection => CameraLensDirection.back;

  @override
  Future<void> dispose() async => disposed = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeOcr implements OcrService {
  FakeOcr({this.text = '', this.medicines = const [], this.fail = false});

  final String text;
  final List<DetectedMedicine> medicines;
  final bool fail;

  @override
  Future<String> readText(File imageFile) async {
    if (fail) throw StateError('secret detail');
    return text;
  }

  @override
  List<DetectedMedicine> detectMedicines(String ocrText) => medicines;

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

File tempPhoto() {
  final dir = Directory.systemTemp.createTempSync('scan_test_');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return File('${dir.path}/photo.jpg')..writeAsBytesSync([1, 2, 3]);
}

const metformin = DetectedMedicine(
  name: 'Metformin',
  strength: '500 mg',
  form: 'Tablet',
  frequency: 'Twice daily',
);

class Host {
  MedicationScanResult? result;
  bool closed = false;
}

Future<Host> open(
  WidgetTester t, {
  required FakeCamera camera,
  FakeOcr? ocr,
  Locale locale = const Locale('en'),
  Size size = const Size(900, 2400),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final host = Host();
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          key: const Key('open'),
          onPressed: () async {
            host.result = await Navigator.of(context)
                .push<MedicationScanResult>(
                  MaterialPageRoute(
                    builder: (_) =>
                        ScanLabelScreen(camera: camera, ocr: ocr ?? FakeOcr()),
                  ),
                );
            host.closed = true;
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await t.tap(find.byKey(const Key('open')));
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
  return host;
}

Future<void> shoot(WidgetTester t) async {
  await t.tap(find.byKey(const Key('scan-shutter')));
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

String status(WidgetTester t) =>
    t.widget<Text>(find.byKey(const Key('scan-status'))).data ?? '';

void main() {
  group('the camera', () {
    testWidgets('starts, shows the preview and starts the live reading', (
      t,
    ) async {
      final camera = FakeCamera();
      await open(t, camera: camera);
      expect(find.byKey(const Key('fake-preview')), findsOneWidget);
      expect(camera.streams, 1);
      expect(
        find.text(
          'Fit the medicine label or full prescription inside the frame',
        ),
        findsOneWidget,
      );
    });

    testWidgets('camera access refused: says so and offers settings', (
      t,
    ) async {
      await open(t, camera: FakeCamera(ready: false)..denied = true);
      await t.pumpAndSettle();
      expect(find.text('Camera access is not allowed'), findsWidgets);
      expect(find.byKey(const Key('scan-open-settings')), findsOneWidget);
    expect(find.byKey(const Key('scan-status')), findsNothing);
    });

    testWidgets('no camera: it says so; Try again asks the camera again', (
      t,
    ) async {
      final camera = FakeCamera(ready: false);
      await open(t, camera: camera);
      expect(find.byKey(const Key('scan-camera-retry')), findsOneWidget);
      expect(camera.initCalls, 1);
      await t.tap(find.byKey(const Key('scan-camera-retry')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(camera.initCalls, 2);
    });

    testWidgets('closing the screen closes the camera', (t) async {
      final camera = FakeCamera();
      await open(t, camera: camera);
      await t.tap(find.byKey(const Key('scan-back')));
      await t.pumpAndSettle();
      expect(camera.disposed, isTrue);
    });
  });

  group('taking a photo', () {
    testWidgets('a medicine found: its details are shown and can be chosen', (
      t,
    ) async {
      final photo = tempPhoto();
      final host = await open(
        t,
        camera: FakeCamera(photos: [photo.path]),
        ocr: FakeOcr(text: 'Metformin 500 mg tablets', medicines: [metformin]),
      );
      await shoot(t);
      expect(find.text('Metformin'), findsOneWidget);
      expect(find.text('Strength: 500 mg'), findsOneWidget);
      expect(find.text('Frequency: Twice daily'), findsOneWidget);

      await t.tap(find.byKey(const Key('scan-confirm-0')));
      await t.pumpAndSettle();
      expect(host.closed, isTrue);
      expect(host.result!.strength, '500 mg');
      expect(host.result!.doseForm, 'Tablet');
      expect(host.result!.directions, 'Twice daily');
    });

    testWidgets('text but no medicine: it says so and gives no result', (
      t,
    ) async {
      final photo = tempPhoto();
      await open(
        t,
        camera: FakeCamera(photos: [photo.path]),
        ocr: FakeOcr(text: 'Some words on a box'),
      );
      await shoot(t);
      expect(
        find.text(
          'Text was detected, but medicine details could not be identified.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('scan-confirm-0')), findsNothing);
    });

    testWidgets('no text at all: it says so', (t) async {
      final photo = tempPhoto();
      await open(t, camera: FakeCamera(photos: [photo.path]));
      await shoot(t);
      expect(
        find.text(
          'No text detected. Keep the document clear, flat and well lit.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a reading that fails: plain words, no raw error', (t) async {
      final photo = tempPhoto();
      await open(
        t,
        camera: FakeCamera(photos: [photo.path]),
        ocr: FakeOcr(fail: true),
      );
      await shoot(t);
      expect(find.textContaining('secret'), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets(
      'a capture that gives no photo: it says so, live reading resumes',
      (t) async {
        final camera = FakeCamera();
        await open(t, camera: camera);
        await shoot(t);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(camera.streams, 2, reason: 'the live reading started again');
      },
    );
  });

  group('the photo does not stay on the phone', () {
    testWidgets('Retake deletes the photo', (t) async {
      final photo = tempPhoto();
      await open(
        t,
        camera: FakeCamera(photos: [photo.path]),
        ocr: FakeOcr(text: 'x', medicines: [metformin]),
      );
      await shoot(t);
      expect(photo.existsSync(), isTrue);
      await t.tap(find.byKey(const Key('scan-retake')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(photo.existsSync(), isFalse);
    });

    testWidgets('closing the screen deletes the photo', (t) async {
      final photo = tempPhoto();
      await open(
        t,
        camera: FakeCamera(photos: [photo.path]),
        ocr: FakeOcr(text: 'x', medicines: [metformin]),
      );
      await shoot(t);
      await t.tap(find.byKey(const Key('scan-back')));
      await t.pumpAndSettle();
      expect(photo.existsSync(), isFalse);
    });

    testWidgets('a file outside the temporary folder is never deleted', (
      t,
    ) async {
      final mine = File('${Directory.current.path}/test/_not_to_delete.jpg')
        ..writeAsBytesSync([9]);
      addTearDown(() {
        if (mine.existsSync()) mine.deleteSync();
      });
      await open(
        t,
        camera: FakeCamera(photos: [mine.path]),
        ocr: FakeOcr(text: 'x', medicines: [metformin]),
      );
      await t.tap(find.byKey(const Key('scan-gallery')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(const Key('scan-back')));
      await t.pumpAndSettle();
      expect(mine.existsSync(), isTrue);
    });
  });

  group('other ways', () {
    testWidgets('Enter manually gives back an empty result', (t) async {
      final host = await open(t, camera: FakeCamera());
      await t.tap(find.byKey(const Key('scan-manual')));
      await t.pumpAndSettle();
      expect(host.result!.drugName, isEmpty);
      expect(host.result!.rawText, isEmpty);
    });

    testWidgets('the flash can be switched', (t) async {
      final camera = FakeCamera();
      await open(t, camera: camera);
      await t.tap(find.byKey(const Key('scan-flash')));
      await t.pump();
      expect(camera.flashOn, isTrue);
    });

    testWidgets('the buttons are announced as buttons with names', (t) async {
      await open(t, camera: FakeCamera());
      for (final key in ['scan-flash', 'scan-gallery', 'scan-shutter']) {
        final node = t.getSemantics(find.byKey(Key(key)));
        expect(node.label, isNotEmpty, reason: key);
      }
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 640),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}', (
          t,
        ) async {
          final photo = tempPhoto();
          await open(
            t,
            camera: FakeCamera(photos: [photo.path]),
            ocr: FakeOcr(text: 'x', medicines: [metformin, metformin]),
            locale: Locale(code),
            size: size,
          );
          final l10n = await AppLocalizations.delegate.load(Locale(code));
          expect(find.text(l10n.scanFlash), findsOneWidget);
          expect(find.text(l10n.scanGallery), findsOneWidget);
          expect(find.text(l10n.scanShutter), findsOneWidget);
          expect(find.text(l10n.scanStatusReady), findsOneWidget);
          if (code != 'en') {
            expect(find.text('Gallery'), findsNothing);
          }
          expect(t.takeException(), isNull);

          await shoot(t);
          expect(find.text(l10n.scanStatusFound), findsOneWidget);
          expect(find.text(l10n.scanRetakePhoto), findsOneWidget);
          expect(t.takeException(), isNull);
        });
      }
    }

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: no camera message is translated', (t) async {
        await open(
          t,
          camera: FakeCamera(ready: false),
          locale: Locale(code),
          size: const Size(320, 640),
        );
        final l10n = await AppLocalizations.delegate.load(Locale(code));
        expect(find.text(l10n.scanCameraUnavailable), findsWidgets);
        expect(find.text(l10n.scanTryAgain), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  });
}
