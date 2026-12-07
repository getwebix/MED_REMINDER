import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/account_setup.dart';
import 'package:med_remind_app/features/auth/signup_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

void main() {
  group('after the account exists', () {
    late List<String> log;
    setUp(() => log = []);

    Future<bool> run({bool failMail = false, Future<void> Function()? save}) =>
        finishNewAccount(
          sendVerification: () async {
            if (failMail) throw Exception('offline');
            log.add('mail');
          },
          saveData: save ?? () async => log.add('save'),
          signOut: () async => log.add('out'),
          limit: const Duration(milliseconds: 20),
        );

    test('mail, data, sign-out', () async {
      expect(await run(), isTrue);
      expect(log, ['mail', 'save', 'out']);
    });

    test('a failed save is not a failed sign-up', () async {
      expect(await run(save: () async => throw Exception('denied')), isTrue);
      expect(log, ['mail', 'out']);
    });

    test('a save that never answers does not hang', () async {
      expect(await run(save: () => Completer<void>().future), isTrue);
      expect(log, ['mail', 'out']);
    });

    test('a failed e-mail is reported, data is still saved', () async {
      expect(await run(failMail: true), isFalse);
      expect(log, ['save', 'out']);
    });
  });

  group('after a password sign-in', () {
    test('success keeps the session', () async {
      var out = 0;
      expect(
        await completeSignIn(steps: () async => 7, signOut: () async => out++),
        7,
      );
      expect(out, 0);
    });

    test('a failure signs out and passes the error on', () async {
      var out = 0;
      await expectLater(
        completeSignIn<void>(
          steps: () async => throw const FormatException('x'),
          signOut: () async => out++,
        ),
        throwsFormatException,
      );
      expect(out, 1);
    });

    test('no answer ends as a time-out, signed out', () async {
      var out = 0;
      await expectLater(
        completeSignIn<void>(
          steps: () => Completer<void>().future,
          signOut: () async => out++,
          limit: const Duration(milliseconds: 20),
        ),
        throwsA(isA<TimeoutException>()),
      );
      expect(out, 1);
    });

    test('only unverified password accounts must verify', () {
      bool need(bool verified, String provider) => needsEmailVerification(
        emailVerified: verified,
        providers: [provider],
      );
      expect(need(false, 'password'), isTrue);
      expect(need(true, 'password'), isFalse);
      expect(need(false, 'google.com'), isFalse);
    });
  });

  testWidgets('e-mail not sent: says so and goes to Log In', (t) async {
    String? marked;
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SignupScreen(
          signUp: ({required email, required password, required name}) async =>
              throw const VerificationNotSent('u1'),
          onAccountCreated: (uid) async => marked = uid,
          loginBuilder: (_) => const Scaffold(body: Text('log in page')),
        ),
      ),
    );
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), 'Test Person');
    await t.enterText(fields.at(1), 'a@example.test');
    await t.enterText(fields.at(2), 'a-long-test-value');
    await t.ensureVisible(find.byKey(const Key('signup-agree')));
    await t.tap(find.byKey(const Key('signup-agree')));
    await t.pump();
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(marked, 'u1');
    expect(find.text('log in page'), findsOneWidget);
    expect(find.text(l10n.signupCreatedNoEmail), findsOneWidget);
  });
}
