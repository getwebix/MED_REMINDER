import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/services/account_purge_service.dart';
import 'package:med_remind_app/features/settings/about_screen.dart';
import 'package:med_remind_app/features/settings/account_purge_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/widgets/legal_doc_sheet.dart';

Future<void> show(
  WidgetTester t,
  Widget screen, {
  String language = 'en',
  double w = 390,
  double h = 1400,
}) async {
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  group('About', () {
    testWidgets('name, version, the three documents and credits', (t) async {
      await show(t, const AboutScreen());
      expect(find.text('MedRemind'), findsOneWidget);
      expect(find.textContaining('Version 1.0.0'), findsOneWidget);
      expect(find.text('Terms of Service'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Open Source Licenses'), findsOneWidget);
      expect(find.text('openFDA'), findsOneWidget);
    });

    testWidgets('no claim the app cannot know: no "up to date"', (t) async {
      await show(t, const AboutScreen());
      expect(find.textContaining('UP TO DATE'), findsNothing);
      expect(find.textContaining('up to date'), findsNothing);
      expect(find.textContaining('RxNorm'), findsNothing);
    });

    testWidgets('each row opens its own document', (t) async {
      final opened = <String>[];
      await show(t, AboutScreen(showLegal: (_, id) => opened.add(id)));
      for (final id in ['terms', 'privacy', 'licenses']) {
        await t.tap(find.byKey(Key('about-$id')));
        await t.pump();
      }
      expect(opened, ['terms', 'privacy', 'licenses']);
    });
  });

  group('the legal sheet', () {
    Widget sheet(String id, {String? url, Future<bool> Function(Uri)? open}) =>
        Scaffold(
          body: LegalDocSheet(id: id, url: url, openUrl: open),
        );

    testWidgets('no address yet: it says so, and where to ask for a copy', (
      t,
    ) async {
      await show(t, sheet('terms'));
      expect(
        t.widget<Text>(find.byKey(const Key('legal-unavailable'))).data,
        contains('support@medremind.app'),
      );
      expect(find.byKey(const Key('legal-open')), findsNothing);
    });

    testWidgets('no made-up text, whatever the document', (t) async {
      for (final id in ['terms', 'privacy']) {
        await show(t, sheet(id));
        for (final text in [
          'SOC-2',
          'HIPAA',
          'cryptographically',
          'Certified',
          'Verified 2025',
          'Compliance',
          'conform strictly',
          'monetized',
        ]) {
          expect(find.textContaining(text), findsNothing, reason: '$id $text');
        }
      }
    });

    testWidgets('the title is the document', (t) async {
      await show(t, sheet('terms'));
      expect(
        t.widget<Text>(find.byKey(const Key('legal-title'))).data,
        'Terms of Service',
      );
      await show(t, sheet('privacy'));
      expect(
        t.widget<Text>(find.byKey(const Key('legal-title'))).data,
        'Privacy Policy',
      );
    });

    testWidgets('an https address: Open the full text opens it', (t) async {
      final opened = <Uri>[];
      await show(
        t,
        sheet(
          'privacy',
          url: 'https://medremind.app/privacy',
          open: (u) async {
            opened.add(u);
            return true;
          },
        ),
      );
      expect(find.byKey(const Key('legal-unavailable')), findsNothing);
      await t.tap(find.byKey(const Key('legal-open')));
      await t.pump();
      expect(opened.single.toString(), 'https://medremind.app/privacy');
    });

    testWidgets('the link cannot be opened: the person is told', (t) async {
      await show(
        t,
        sheet(
          'terms',
          url: 'https://medremind.app/terms',
          open: (_) async => false,
        ),
        language: 'es',
      );
      await t.tap(find.byKey(const Key('legal-open')));
      await t.pump();
      expect(
        find.text('No se pudo abrir el enlace. Inténtalo de nuevo.'),
        findsOneWidget,
      );
    });

    test('only https addresses are used', () {
      expect(LegalDocSheet.validUrl('https://a.b/c'), isNotNull);
      expect(LegalDocSheet.validUrl('http://a.b/c'), isNull);
      expect(LegalDocSheet.validUrl('javascript:alert(1)'), isNull);
      expect(LegalDocSheet.validUrl('file:///etc/passwd'), isNull);
      expect(LegalDocSheet.validUrl('https://'), isNull);
      expect(LegalDocSheet.validUrl(''), isNull);
      expect(LegalDocSheet.validUrl(null), isNull);
    });

    testWidgets('Done closes the sheet', (t) async {
      await show(
        t,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => const LegalDocSheet(id: 'terms'),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('legal-done')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('legal-title')), findsNothing);
    });
  });

  group('Account Purge', () {
    Widget purge({
      required Future<PurgeOutcome> Function() run,
      Future<void> Function()? cancel,
      Future<void> Function()? signOut,
    }) => AccountPurgeScreen(
      run: run,
      cancel: cancel ?? () async {},
      signOut: signOut ?? () async {},
      startPage: () => const Scaffold(body: Text('start-page')),
      appPage: () => const Scaffold(body: Text('app-page')),
    );

    testWidgets('while it runs: says so and asks to keep the app open', (
      t,
    ) async {
      final gate = Completer<PurgeOutcome>();
      await show(t, purge(run: () => gate.future));
      expect(find.byKey(const Key('purge-running')), findsOneWidget);
      expect(find.text('Deleting your account...'), findsOneWidget);
      gate.complete(PurgeOutcome.done);
      await t.pumpAndSettle();
    });

    testWidgets('done: back to the start', (t) async {
      await show(t, purge(run: () async => PurgeOutcome.done));
      await t.pumpAndSettle();
      expect(find.text('start-page'), findsOneWidget);
    });

    testWidgets('not due any more: just open the app', (t) async {
      await show(t, purge(run: () async => PurgeOutcome.notDue));
      await t.pumpAndSettle();
      expect(find.text('app-page'), findsOneWidget);
    });

    testWidgets('needs a fresh sign-in: says nothing was deleted yet', (
      t,
    ) async {
      var signedOut = 0;
      await show(
        t,
        purge(
          run: () async => PurgeOutcome.needsRecentLogin,
          signOut: () async => signedOut++,
        ),
      );
      await t.pump();
      expect(
        find.textContaining('Nothing has been deleted yet'),
        findsOneWidget,
      );
      await t.tap(find.byKey(const Key('purge-primary')));
      await t.pumpAndSettle();
      expect(signedOut, 1);
      expect(find.text('start-page'), findsOneWidget);
    });

    testWidgets('failed: Try again runs it again', (t) async {
      var runs = 0;
      await show(
        t,
        purge(
          run: () async {
            runs++;
            return runs == 1 ? PurgeOutcome.failed : PurgeOutcome.done;
          },
        ),
      );
      await t.pump();
      expect(find.textContaining('could not be finished'), findsOneWidget);
      await t.tap(find.byKey(const Key('purge-primary')));
      await t.pumpAndSettle();
      expect(runs, 2);
      expect(find.text('start-page'), findsOneWidget);
    });

    testWidgets('the person can cancel the deletion instead', (t) async {
      var cancelled = 0;
      await show(
        t,
        purge(
          run: () async => PurgeOutcome.failed,
          cancel: () async => cancelled++,
        ),
      );
      await t.pump();
      await t.tap(find.byKey(const Key('purge-cancel')));
      await t.pumpAndSettle();
      expect(cancelled, 1);
      expect(find.text('app-page'), findsOneWidget);
    });

    testWidgets('cancelling fails: localized message, stays here', (t) async {
      await show(
        t,
        purge(
          run: () async => PurgeOutcome.failed,
          cancel: () async => throw Exception('raw'),
        ),
      );
      await t.pump();
      await t.tap(find.byKey(const Key('purge-cancel')));
      await t.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('raw'), findsNothing);
      expect(find.text('app-page'), findsNothing);
    });
  });

  group('5 languages, all sizes', () {
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        final name = '$code ${size.width.toInt()}x${size.height.toInt()}';

        testWidgets('about $name', (t) async {
          await show(
            t,
            const AboutScreen(),
            language: code,
            w: size.width,
            h: size.height,
          );
          expect(t.takeException(), isNull);
          await t.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -3000),
          );
          await t.pump();
          expect(t.takeException(), isNull);
          if (code != 'en') {
            expect(find.text('Terms of Service'), findsNothing);
            expect(find.text('Open Source Licenses'), findsNothing);
          }
        });

        testWidgets('legal sheet $name', (t) async {
          await show(
            t,
            const Scaffold(body: LegalDocSheet(id: 'terms')),
            language: code,
            w: size.width,
            h: size.height,
          );
          expect(t.takeException(), isNull);
          if (code != 'en') {
            expect(find.text('Terms of Service'), findsNothing);
            expect(
              find.textContaining('not available in the app'),
              findsNothing,
            );
          }
        });

        testWidgets('purge (failed) $name', (t) async {
          await show(
            t,
            AccountPurgeScreen(
              run: () async => PurgeOutcome.needsRecentLogin,
              cancel: () async {},
              signOut: () async {},
              startPage: () => const SizedBox(),
              appPage: () => const SizedBox(),
            ),
            language: code,
            w: size.width,
            h: size.height,
          );
          await t.pump();
          expect(t.takeException(), isNull);
          if (code != 'en') {
            expect(find.text('Log In Again'), findsNothing);
          }
        });
      }
    }
  });
}
