import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/notification_privacy.dart';
import 'package:med_remind_app/core/reminders/alarm_profiles.dart';
import 'package:med_remind_app/core/reminders/dose_alarm_controller.dart';
import 'package:med_remind_app/features/settings/shared_alarms_card.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

AlarmProfile _p(String id, {bool own = false, bool canLog = true}) =>
    AlarmProfile(id: id, name: 'Name $id', own: own, canLog: canLog);

class _Source extends SharedAlarmsSource {
  _Source(this.rows);

  final List<(AlarmProfile, bool)> rows;
  final List<String> saved = [];

  @override
  Future<List<(AlarmProfile, bool)>> load() async => rows;
  @override
  Future<void> set(String profileId, bool on) async =>
      saved.add('$profileId:$on');
}

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  test('own profiles always ring; shared ones only when switched on', () {
    final all = [
      _p('mine', own: true),
      _p('child', own: true),
      _p('on'),
      _p('off'),
      _p('viewOnly', canLog: false),
    ];
    expect(AlarmProfiles.ringing(all, {'on', 'viewOnly'}).map((p) => p.id), [
      'mine',
      'child',
      'on',
    ]);
  });

  test('reading a profile: owner, caregiver, viewer, archived', () {
    final data = {
      'ownerUid': 'o',
      'name': ' Mum ',
      'roles': {'c': 'caregiver', 'v': 'viewer'},
      'permissions': {
        'c': {'logDoses': true},
        'v': {'logDoses': true},
      },
    };
    AlarmProfile? of(String uid) => AlarmProfile.fromData('p', data, uid);
    expect(of('o')!.own, isTrue);
    expect(of('o')!.name, 'Mum');
    expect(of('c')!.canLog, isTrue);
    expect(of('c')!.own, isFalse);
    expect(of('v')!.canLog, isFalse);
    expect(AlarmProfile.fromData('p', {...data, 'archivedAt': 1}, 'o'), isNull);
  });

  test('the switch is remembered for each account', () async {
    SharedPreferences.setMockInitialValues({});
    await AlarmProfiles.setShared('u1', 'p', true);
    expect(await AlarmProfiles.sharedOn('u1'), {'p'});
    expect(await AlarmProfiles.sharedOn('u2'), isEmpty);
    await AlarmProfiles.setShared('u1', 'p', false);
    expect(await AlarmProfiles.sharedOn('u1'), isEmpty);
  });

  test('the person name is in the title and the alarm', () {
    expect(ReminderText.forPerson(null, 'Medicine'), 'Medicine');
    expect(ReminderText.forPerson('Mum', 'Medicine'), 'Mum: Medicine');
    final request = AlarmRequest.parse(
      '{"doseId":"d","profileId":"p","person":"Mum"}',
    )!;
    expect(request.person, 'Mum');
  });

  testWidgets('no shared profile: nothing is shown', (tester) async {
    await tester.pumpWidget(_app(SharedAlarmsCard(source: _Source(const []))));
    await tester.pumpAndSettle();
    expect(find.byType(SwitchListTile), findsNothing);
  });

  testWidgets('switching a shared profile on saves it', (tester) async {
    final source = _Source([(_p('mum'), false)]);
    await tester.pumpWidget(_app(SharedAlarmsCard(source: source)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name mum'));
    await tester.pumpAndSettle();
    expect(source.saved, ['mum:true']);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });
}
