import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/meds/meds_screen.dart';

void main() {
  test('every picture under the search box is a real file', () {
    for (final path in MedsToolAssets.all) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('the four tools use four different pictures', () {
    expect(MedsToolAssets.all.toSet().length, 4);
  });
}
