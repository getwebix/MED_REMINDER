import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/reminders/alarm_payload_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'other': 'kept'}));

  test('payloads are found by notification id and forgotten again', () async {
    await AlarmPayloadStore.save(1, 'one');
    await AlarmPayloadStore.save(2, 'two');
    expect(await AlarmPayloadStore.read([1, 2, 3]), ['one', 'two']);

    await AlarmPayloadStore.keepOnly({2});
    expect(await AlarmPayloadStore.read([1, 2]), ['two']);

    await AlarmPayloadStore.keepOnly(const {});
    expect(await AlarmPayloadStore.read([2]), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('other'), 'kept');
  });
}
