import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/features/auth/verify_email_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class Fakes {
  Fakes({this.verifiedAfter = 1000, this.checkError, this.resendError});

  /// The check answers "verified" from this call on.
  int verifiedAfter;
  Object? checkError;
  Object? resendError;
  int checks = 0;
  int resends = 0;

  Future<bool> check(String email, String password) async {
    checks++;
    if (checkError != null) throw checkError!;
    return checks >= verifiedAfter;
  }

  Future<void> resend(String email, String password) async {
    resends++;
    if (resendError != null) throw resendError!;
  }
}

Widget app(
  Fakes f, {
  bool emailSent = true,
  Duration poll = const Duration(minutes: 10),
  Duration wait = Duration.zero,
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: VerifyEmailScreen(
      email: 'a@example.test',
      password: 'pw',
      emailSent: emailSent,
      check: f.check,
      resend: f.resend,
      pollEvery: poll,
      resendWait: wait,
      loginBuilder: (_) => const Scaffold(body: Text('LOGIN-SCREEN')),
    ),
  );
}

void main() {
  testWidgets('shows the address and what to do', (t) async {
    await t.pumpWidget(app(Fakes()));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.verifyTitle), findsOneWidget);
    expect(find.textContaining('a@example.test'), findsOneWidget);
    expect(find.text(l10n.verifySpamHint), findsOneWidget);
  });

  testWidgets('a first e-mail that was not sent says so', (t) async {
    await t.pumpWidget(app(Fakes(), emailSent: false));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.verifyBodyNotSent('a@example.test')), findsOneWidget);
  });

  testWidgets('"I have verified" while not verified: a hint, stays', (t) async {
    final f = Fakes();
    await t.pumpWidget(app(f));
    await t.tap(find.byKey(const Key('verify-check')));
    await t.pumpAndSettle();
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(f.checks, 1);
    expect(find.text(l10n.verifyNotYet), findsOneWidget);
    expect(find.text('LOGIN-SCREEN'), findsNothing);
  });

  testWidgets('once verified it leaves for Log In with a note', (t) async {
    final f = Fakes(verifiedAfter: 1);
    await t.pumpWidget(app(f));
    await t.tap(find.byKey(const Key('verify-check')));
    await t.pumpAndSettle();
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text('LOGIN-SCREEN'), findsOneWidget);
    expect(find.text(l10n.verifyDone), findsOneWidget);
  });

  testWidgets('it checks by itself every few seconds', (t) async {
    final f = Fakes(verifiedAfter: 3);
    await t.pumpWidget(app(f, poll: const Duration(seconds: 6)));
    await t.pump(const Duration(seconds: 6));
    await t.pump(const Duration(seconds: 6));
    expect(find.text('LOGIN-SCREEN'), findsNothing);
    await t.pump(const Duration(seconds: 6));
    await t.pumpAndSettle();
    expect(find.text('LOGIN-SCREEN'), findsOneWidget);
  });

  testWidgets('it checks when the app comes back to the front', (t) async {
    final f = Fakes(verifiedAfter: 1);
    await t.pumpWidget(app(f));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(f.checks, 1);
    expect(find.text('LOGIN-SCREEN'), findsOneWidget);
  });

  testWidgets('a failing check shows a plain message, never raw text', (
    t,
  ) async {
    final f = Fakes(checkError: Exception('raw boom'));
    await t.pumpWidget(app(f));
    await t.tap(find.byKey(const Key('verify-check')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('verify-message')), findsOneWidget);
    expect(find.textContaining('raw boom'), findsNothing);
    expect(find.text('LOGIN-SCREEN'), findsNothing);
  });

  testWidgets('a failing background check stays silent', (t) async {
    final f = Fakes(checkError: Exception('raw boom'));
    await t.pumpWidget(app(f, poll: const Duration(seconds: 6)));
    await t.pump(const Duration(seconds: 6));
    await t.pump();
    expect(f.checks, 1);
    expect(find.byKey(const Key('verify-message')), findsNothing);
  });

  testWidgets('resend sends once, then waits before the next one', (t) async {
    final f = Fakes();
    await t.pumpWidget(app(f, wait: const Duration(seconds: 30)));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    // Right after sign-up the first e-mail just left: wait first.
    expect(find.text(l10n.verifyResendWait(30)), findsOneWidget);
    await t.tap(find.byKey(const Key('verify-resend')), warnIfMissed: false);
    await t.pump();
    expect(f.resends, 0);
    await t.pump(const Duration(seconds: 31));
    await t.tap(find.byKey(const Key('verify-resend')));
    await t.pump();
    await t.pump();
    expect(f.resends, 1);
    expect(find.text(l10n.resendSent), findsOneWidget);
    expect(find.text(l10n.verifyResendWait(30)), findsOneWidget);
  });

  testWidgets('resend is open at once when the first e-mail was not sent', (
    t,
  ) async {
    final f = Fakes();
    await t.pumpWidget(
      app(f, emailSent: false, wait: const Duration(seconds: 30)),
    );
    await t.tap(find.byKey(const Key('verify-resend')));
    await t.pump();
    expect(f.resends, 1);
    await t.pump(const Duration(seconds: 31));
  });

  testWidgets('resend for an address that is already verified moves on', (
    t,
  ) async {
    final f = Fakes(
      resendError: const AppException(
        type: AppExceptionType.validation,
        message: 'Email is already verified.',
        code: emailAlreadyVerifiedCode,
      ),
    );
    await t.pumpWidget(app(f));
    await t.tap(find.byKey(const Key('verify-resend')));
    await t.pumpAndSettle();
    expect(find.text('LOGIN-SCREEN'), findsOneWidget);
  });

  testWidgets('"Back to Log In" leaves without a note', (t) async {
    await t.pumpWidget(app(Fakes()));
    await t.tap(find.byKey(const Key('verify-login')));
    await t.pumpAndSettle();
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text('LOGIN-SCREEN'), findsOneWidget);
    expect(find.text(l10n.verifyDone), findsNothing);
  });

  testWidgets('the phone back button goes to Log In, not out of the app', (
    t,
  ) async {
    await t.pumpWidget(app(Fakes()));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('LOGIN-SCREEN'), findsOneWidget);
  });

  testWidgets('big text and a small screen do not overflow', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('hi'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: VerifyEmailScreen(
          email: 'a-rather-long-address@example.test',
          password: 'pw',
          check: Fakes().check,
          resend: Fakes().resend,
        ),
      ),
    );
    await t.pump();
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
