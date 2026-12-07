import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/profile/profile_controller.dart';
import 'package:med_remind_app/core/services/account_purge_service.dart';
import 'package:med_remind_app/core/services/app_lock_service.dart';
import 'package:med_remind_app/features/settings/account_purge_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/widgets/app_lock_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Refuses implements AppLockAuthenticator {
  @override
  Future<bool> isSupported() async => true;

  @override
  Future<bool> authenticate(String reason) async => false;
}

Widget app(
  Widget home,
  String code,
  double scale, {
  Widget? Function(Widget)? wrap,
}) => MaterialApp(
  locale: Locale(code),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: wrap?.call(child!) ?? child!,
  ),
  home: home,
);

void main() {
  test('clearing the profile leaves nobody selected', () async {
    SharedPreferences.setMockInitialValues({});
    await ProfileController.instance.selectProfile(
      memberId: 'p1',
      displayName: 'First Person',
    );
    ProfileController.instance.clear();
    expect(ProfileController.instance.memberId, isNull);
    expect(ProfileController.instance.displayName, isEmpty);
  });

  for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
    for (final (width, scale) in [
      (320.0, 1.0),
      (390.0, 1.0),
      (768.0, 1.0),
      (320.0, 2.0),
    ]) {
      testWidgets('lock and purge $code $width x$scale: no overflow', (
        t,
      ) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 560);
        addTearDown(t.view.reset);

        final lock = AppLockService(authenticator: Refuses())
          ..debugSetState(enabled: true, locked: true);
        await t.pumpWidget(
          app(
            const Text('private'),
            code,
            scale,
            wrap: (child) => AppLockGate(service: lock, child: child),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(find.bySemanticsLabel('private'), findsNothing);

        await t.pumpWidget(
          KeyedSubtree(
            key: UniqueKey(),
            child: app(
              AccountPurgeScreen(
                run: () async => PurgeOutcome.loginRemains,
                startPage: () => const Text('start-page'),
              ),
              code,
              scale,
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await t.ensureVisible(find.byKey(const Key('purge-close')));
        await t.tap(find.byKey(const Key('purge-close')));
        await t.pumpAndSettle();
        expect(find.text('start-page'), findsOneWidget);
      });
    }
  }

  testWidgets('a purge that throws offers a retry, not a spinner', (t) async {
    await t.pumpWidget(
      app(AccountPurgeScreen(run: () async => throw Exception('raw')), 'en', 1),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('purge-primary')), findsOneWidget);
    expect(find.textContaining('raw'), findsNothing);
  });
}
