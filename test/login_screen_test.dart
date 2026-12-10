import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/features/auth/login_failure.dart';
import 'package:med_remind_app/features/auth/login_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

AppException fb(String code, {AppExceptionType? type}) => AppException(
  type: type ?? AppExceptionType.validation,
  message: 'raw english developer text [$code]',
  code: code,
);

class Fakes {
  Fakes({this.signInError, this.resendError, this.uid = 'u1'});

  Object? signInError;
  Object? resendError;
  final String uid;

  final signIns = <List<String>>[];
  final resends = <List<String>>[];
  final homes = <String>[];

  Future<String> signIn(String email, String password) async {
    signIns.add([email, password]);
    if (signInError != null) throw signInError!;
    return uid;
  }

  Future<void> resend(String email, String password) async {
    resends.add([email, password]);
    if (resendError != null) throw resendError!;
  }

  Future<Widget> resolveHome(String uid) async {
    homes.add(uid);
    return const Scaffold(body: Center(child: Text('HOME-SCREEN')));
  }
}

Widget app(
  Fakes f, {
  Locale? locale,
  double textScale = 1.0,
  bool asRoot = true,
}) {
  final login = LoginScreen(
    signIn: f.signIn,
    resendVerification: f.resend,
    resolveHome: f.resolveHome,
    signUpBuilder: (_) => const Scaffold(body: Text('SIGNUP-SCREEN')),
  );
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: asRoot
        ? login
        : Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => login)),
                child: const Text('open'),
              ),
            ),
          ),
  );
}

Future<void> open(
  WidgetTester t,
  Fakes f, {
  double w = 390,
  double h = 844,
  Locale? locale,
  double textScale = 1.0,
  bool asRoot = true,
}) async {
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    app(f, locale: locale, textScale: textScale, asRoot: asRoot),
  );
  await t.pump();
}

Finder get emailField => find.byType(TextField).at(0);
Finder get passwordField => find.byType(TextField).at(1);

Future<void> fill(
  WidgetTester t, {
  String email = 'a@b.co',
  String pw = 'pw',
}) async {
  await t.enterText(emailField, email);
  await t.enterText(passwordField, pw);
  await t.pump();
}

Future<void> tapLogin(WidgetTester t) async {
  // A field that just got the focus may still be scrolling into view.
  await t.pump(const Duration(milliseconds: 300));
  await t.ensureVisible(find.text('Log In'));
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(find.text('Log In'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  group('LoginFailures.classify', () {
    test('wrong password, unknown account and bad address read the same', () {
      for (final code in [
        'wrong-password',
        'invalid-credential',
        'user-not-found',
        'invalid-email',
      ]) {
        expect(
          LoginFailures.classify(fb(code)),
          LoginFailure.badCredentials,
          reason: code,
        );
      }
    });

    test('the special cases', () {
      expect(
        LoginFailures.classify(fb(emailNotVerifiedCode)),
        LoginFailure.notVerified,
      );
      expect(
        LoginFailures.classify(fb(emailAlreadyVerifiedCode)),
        LoginFailure.alreadyVerified,
      );
      expect(
        LoginFailures.classify(fb('too-many-requests')),
        LoginFailure.tooManyAttempts,
      );
      expect(
        LoginFailures.classify(fb('user-disabled')),
        LoginFailure.disabled,
      );
    });

    test('anything else is "other"', () {
      expect(LoginFailures.classify(fb('internal-error')), LoginFailure.other);
      expect(LoginFailures.classify(StateError('x')), LoginFailure.other);
      expect(
        LoginFailures.classify(
          const AppException(type: AppExceptionType.network, message: 'm'),
        ),
        LoginFailure.other,
      );
    });
  });

  group('form', () {
    testWidgets('empty form: both messages, nothing sent', (t) async {
      final f = Fakes();
      await open(t, f);
      await tapLogin(t);
      expect(find.byKey(const Key('login-email-error')), findsOneWidget);
      expect(find.byKey(const Key('login-password-error')), findsOneWidget);
      expect(f.signIns, isEmpty);
    });

    testWidgets('only the password missing', (t) async {
      final f = Fakes();
      await open(t, f);
      await t.enterText(emailField, 'a@b.co');
      await tapLogin(t);
      expect(find.byKey(const Key('login-email-error')), findsNothing);
      expect(find.byKey(const Key('login-password-error')), findsOneWidget);
      expect(f.signIns, isEmpty);
    });

    testWidgets('typing clears the message', (t) async {
      final f = Fakes();
      await open(t, f);
      await tapLogin(t);
      await t.enterText(emailField, 'a');
      await t.pump();
      expect(find.byKey(const Key('login-email-error')), findsNothing);
      expect(find.byKey(const Key('login-password-error')), findsOneWidget);
    });

    testWidgets('the e-mail is trimmed, the password is NOT', (t) async {
      final f = Fakes();
      await open(t, f);
      await fill(t, email: '  me@example.com ', pw: ' secret ');
      await tapLogin(t);
      expect(f.signIns.single, ['me@example.com', ' secret ']);
    });

    testWidgets('the keyboard Done key on the password logs in', (t) async {
      final f = Fakes();
      await open(t, f);
      await fill(t);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(f.signIns.length, 1);
    });

    testWidgets('there are no Google / Apple buttons', (t) async {
      await open(t, Fakes());
      expect(find.text('Google'), findsNothing);
      expect(find.text('Apple'), findsNothing);
      expect(find.text('or continue with'), findsNothing);
    });
  });

  group('signing in', () {
    testWidgets('success: welcome note, then the screen resolveHome gives', (
      t,
    ) async {
      final f = Fakes(uid: 'abc');
      await open(t, f);
      await fill(t);
      await tapLogin(t);
      await t.pumpAndSettle();
      expect(f.homes, ['abc']);
      expect(find.text('HOME-SCREEN'), findsOneWidget);
      expect(find.text('Welcome back!'), findsOneWidget);
      expect(find.text('Log In'), findsNothing, reason: 'login is replaced');
    });

    testWidgets('wrong password: a plain message, stays on the screen', (
      t,
    ) async {
      final f = Fakes(signInError: fb('wrong-password'));
      await open(t, f);
      await fill(t);
      await tapLogin(t);
      expect(find.text('Incorrect email or password.'), findsOneWidget);
      expect(find.textContaining('raw english'), findsNothing);
      expect(f.homes, isEmpty);
      expect(find.text('Log In'), findsOneWidget);
    });

    testWidgets('unknown account reads exactly like a wrong password', (
      t,
    ) async {
      final f = Fakes(
        signInError: fb('user-not-found', type: AppExceptionType.notFound),
      );
      await open(t, f);
      await fill(t);
      await tapLogin(t);
      expect(find.text('Incorrect email or password.'), findsOneWidget);
    });

    testWidgets('too many attempts', (t) async {
      final f = Fakes(
        signInError: fb('too-many-requests', type: AppExceptionType.network),
      );
      await open(t, f);
      await fill(t);
      await tapLogin(t);
      expect(find.textContaining('Too many attempts'), findsOneWidget);
    });

    testWidgets('disabled account', (t) async {
      final f = Fakes(
        signInError: fb('user-disabled', type: AppExceptionType.notFound),
      );
      await open(t, f);
      await fill(t);
      await tapLogin(t);
      expect(find.textContaining('has been disabled'), findsOneWidget);
    });

    testWidgets('no internet: the app-wide network message', (t) async {
      final f = Fakes(
        signInError: fb(
          'network-request-failed',
          type: AppExceptionType.network,
        ),
      );
      await open(t, f);
      await fill(t);
      await tapLogin(t);
      expect(find.byKey(const Key('login-error')), findsOneWidget);
      expect(find.textContaining('raw english'), findsNothing);
    });

    testWidgets('an unexpected error shows no raw text', (t) async {
      final f = Fakes(signInError: StateError('internal boom'));
      await open(t, f);
      await fill(t);
      await tapLogin(t);
      expect(find.byKey(const Key('login-error')), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
    });

    testWidgets(
      'while signing in the button says so and a 2nd tap is ignored',
      (t) async {
        final f = Fakes();
        var calls = 0;
        t.view.physicalSize = const Size(780, 1688);
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: LoginScreen(
              signIn: (e, p) async {
                calls++;
                await Future<void>.delayed(const Duration(milliseconds: 300));
                return 'u';
              },
              resendVerification: f.resend,
              resolveHome: f.resolveHome,
            ),
          ),
        );
        await fill(t);
        await t.tap(find.text('Log In'));
        await t.pump();
        expect(find.text('Logging in...'), findsOneWidget);
        await t.tap(find.text('Logging in...'), warnIfMissed: false);
        await t.pump();
        expect(calls, 1);
        await t.pumpAndSettle();
        expect(find.text('HOME-SCREEN'), findsOneWidget);
      },
    );
  });

  testWidgets('editing a field removes the error message', (t) async {
    final f = Fakes(signInError: fb('wrong-password'));
    await open(t, f);
    await fill(t);
    await tapLogin(t);
    expect(find.byKey(const Key('login-error')), findsOneWidget);
    await t.enterText(passwordField, 'other');
    await t.pump();
    expect(find.byKey(const Key('login-error')), findsNothing);
  });

  testWidgets('a new attempt removes the old message first', (t) async {
    final f = Fakes(signInError: fb('wrong-password'));
    await open(t, f);
    await fill(t);
    await tapLogin(t);
    f.signInError = null;
    await tapLogin(t);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('login-error')), findsNothing);
    expect(find.text('HOME-SCREEN'), findsOneWidget);
  });

  group('e-mail not verified', () {
    Future<Fakes> toNotVerified(WidgetTester t, {Object? resendError}) async {
      final f = Fakes(
        signInError: fb(emailNotVerifiedCode),
        resendError: resendError,
      );
      await open(t, f);
      await fill(t, email: 'me@example.com', pw: 'pw1');
      await tapLogin(t);
      return f;
    }

    testWidgets('shows the message with a Resend Email action', (t) async {
      await toNotVerified(t);
      expect(find.textContaining('not verified yet'), findsOneWidget);
      expect(find.text('Resend Email'), findsOneWidget);
    });

    testWidgets('a wrong password does NOT offer Resend', (t) async {
      final f = Fakes(signInError: fb('wrong-password'));
      await open(t, f);
      await fill(t);
      await tapLogin(t);
      expect(find.text('Resend Email'), findsNothing);
    });

    testWidgets('Resend: asks for the password, sends, confirms', (t) async {
      final f = await toNotVerified(t);
      await t.ensureVisible(find.byKey(const Key('login-resend')));
      await t.pump();
      await t.tap(find.byKey(const Key('login-resend')));
      await t.pumpAndSettle();
      expect(find.text('Resend Verification Email'), findsOneWidget);
      expect(find.text('me@example.com'), findsWidgets);

      // The Resend button is off until a password is typed.
      final confirm = find.byKey(const Key('resend-confirm'));
      expect(t.widget<TextButton>(confirm).onPressed, isNull);
      await t.enterText(find.byKey(const Key('resend-password')), 'pw1');
      await t.pump();
      expect(t.widget<TextButton>(confirm).onPressed, isNotNull);

      await t.tap(confirm);
      await t.pumpAndSettle();
      expect(f.resends.single, ['me@example.com', 'pw1']);
      expect(
        find.text('Verification email sent! Please check your inbox.'),
        findsOneWidget,
      );
    });

    testWidgets('Resend: Cancel sends nothing', (t) async {
      final f = await toNotVerified(t);
      await t.ensureVisible(find.byKey(const Key('login-resend')));
      await t.pump();
      await t.tap(find.byKey(const Key('login-resend')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('resend-cancel')));
      await t.pumpAndSettle();
      expect(f.resends, isEmpty);
    });

    testWidgets('Resend with a wrong password says so', (t) async {
      final f = await toNotVerified(t, resendError: fb('wrong-password'));
      await t.ensureVisible(find.byKey(const Key('login-resend')));
      await t.pump();
      await t.tap(find.byKey(const Key('login-resend')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('resend-password')), 'nope');
      await t.pump();
      await t.tap(find.byKey(const Key('resend-confirm')));
      await t.pumpAndSettle();
      expect(f.resends.length, 1);
      expect(find.text('Incorrect email or password.'), findsOneWidget);
    });

    testWidgets('Resend for an already verified e-mail', (t) async {
      await toNotVerified(t, resendError: fb(emailAlreadyVerifiedCode));
      await t.ensureVisible(find.byKey(const Key('login-resend')));
      await t.pump();
      await t.tap(find.byKey(const Key('login-resend')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('resend-password')), 'pw1');
      await t.pump();
      await t.tap(find.byKey(const Key('resend-confirm')));
      await t.pumpAndSettle();
      expect(find.textContaining('already verified'), findsOneWidget);
    });
  });

  group('links', () {
    testWidgets('Forgot Password opens the reset screen', (t) async {
      await open(t, Fakes());
      await t.tap(find.byKey(const Key('login-forgot')));
      await t.pumpAndSettle();
      expect(find.text('Reset Password'), findsOneWidget);
    });

    testWidgets('Sign Up goes back when there is a screen behind', (t) async {
      await open(t, Fakes(), asRoot: false);
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('login-signup')));
      await t.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      expect(find.text('SIGNUP-SCREEN'), findsNothing);
    });

    testWidgets('Sign Up opens Sign Up when Login is the only screen', (
      t,
    ) async {
      await open(t, Fakes());
      await t.tap(find.byKey(const Key('login-signup')));
      await t.pumpAndSettle();
      expect(find.text('SIGNUP-SCREEN'), findsOneWidget);
    });

    testWidgets('the back arrow shows only when there is somewhere to go', (
      t,
    ) async {
      await open(t, Fakes());
      expect(find.byKey(const Key('login-back')), findsNothing);
    });

    testWidgets('the back arrow works when Login was pushed', (t) async {
      await open(t, Fakes(), asRoot: false);
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('login-back')));
      await t.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });
  });

  group('looks fine on every size and language', () {
    final sizes = <String, Size>{
      'small phone 320x568': const Size(320, 568),
      'phone 390x844': const Size(390, 844),
      'phone landscape 844x390': const Size(844, 390),
      'tablet 768x1024': const Size(768, 1024),
      'wide tablet 1280x800': const Size(1280, 800),
    };
    for (final e in sizes.entries) {
      testWidgets('${e.key}: no overflow, error message shown', (t) async {
        final f = Fakes(signInError: fb(emailNotVerifiedCode));
        await open(t, f, w: e.value.width, h: e.value.height);
        await tapLogin(t);
        await fill(t);
        await tapLogin(t);
        expect(t.takeException(), isNull);
        expect(find.textContaining('not verified yet'), findsOneWidget);
      });
    }

    for (final scale in [1.3, 2.0, 3.0]) {
      testWidgets('text x$scale on a small phone', (t) async {
        final f = Fakes(signInError: fb('wrong-password'));
        await open(t, f, w: 320, h: 568, textScale: scale);
        await tapLogin(t);
        await fill(t);
        await tapLogin(t);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('the Resend dialog fits a small phone with big text', (
      t,
    ) async {
      final f = Fakes(signInError: fb(emailNotVerifiedCode));
      await open(t, f, w: 320, h: 568, textScale: 2.0);
      await fill(
        t,
        email: 'a.very.long.address.for.testing@example-domain.com',
      );
      await tapLogin(t);
      await t.ensureVisible(find.byKey(const Key('login-resend')));
      await t.pump();
      await t.tap(find.byKey(const Key('login-resend')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: translated, no overflow', (t) async {
        final f = Fakes(signInError: fb(emailNotVerifiedCode));
        await open(t, f, w: 320, h: 568, textScale: 1.5, locale: Locale(code));
        expect(find.text('Welcome Back'), findsNothing);
        expect(find.text('Log In'), findsNothing);
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pump();
        await t.enterText(emailField, 'a@b.co');
        await t.enterText(passwordField, 'pw');
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        expect(t.takeException(), isNull);
        expect(find.byKey(const Key('login-error')), findsOneWidget);
      });
    }
  });
}
