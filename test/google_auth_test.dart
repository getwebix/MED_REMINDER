import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/features/auth/google_auth.dart';
import 'package:med_remind_app/features/auth/login_screen.dart';
import 'package:med_remind_app/features/auth/signup_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class GoogleFake {
  GoogleFake({this.isNew = true, this.error});

  bool isNew;
  Object? error;
  final calls = <bool>[];
  final created = <String>[];

  Future<GoogleAuthResult> signIn({required bool acceptedTerms}) async {
    calls.add(acceptedTerms);
    if (error != null) throw error!;
    return GoogleAuthResult(uid: 'g1', isNew: isNew);
  }

  Future<void> onCreated(String uid) async => created.add(uid);

  Future<Widget> home(String uid) async => Scaffold(body: Text('HOME $uid'));
}

Widget wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

Widget signup(GoogleFake g) => wrap(
  SignupScreen(
    signUp: ({required email, required password, required name}) async => 'u',
    onAccountCreated: g.onCreated,
    googleSignIn: g.signIn,
    resolveHome: g.home,
  ),
);

Widget login(GoogleFake g) => wrap(
  LoginScreen(
    signIn: (email, password) async => 'u',
    googleSignIn: g.signIn,
    onAccountCreated: g.onCreated,
    resolveHome: g.home,
  ),
);

const _cancelled = AppException(
  type: AppExceptionType.validation,
  message: 'Google sign-in was cancelled.',
  code: googleCancelledCode,
);

Future<void> agree(WidgetTester t) async {
  await t.ensureVisible(find.byKey(const Key('signup-agree')));
  await t.tap(find.byKey(const Key('signup-agree')));
  await t.pump();
}

Future<void> tapGoogle(WidgetTester t, String key) async {
  await t.ensureVisible(find.byKey(Key(key)));
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

void main() {
  group('Create Account', () {
    testWidgets('the Google button waits for the Terms box', (t) async {
      final g = GoogleFake();
      await t.pumpWidget(signup(g));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.text(l10n.authContinueGoogle), findsOneWidget);
      expect(find.text(l10n.authOr), findsOneWidget);
      await tapGoogle(t, 'signup-google');
      expect(g.calls, isEmpty);
    });

    testWidgets('a new Google account: setup marked, then Home', (t) async {
      final g = GoogleFake();
      await t.pumpWidget(signup(g));
      await agree(t);
      await tapGoogle(t, 'signup-google');
      expect(g.calls, [true]);
      expect(g.created, ['g1']);
      expect(find.text('HOME g1'), findsOneWidget);
    });

    testWidgets('an existing Google account: no setup mark', (t) async {
      final g = GoogleFake(isNew: false);
      await t.pumpWidget(signup(g));
      await agree(t);
      await tapGoogle(t, 'signup-google');
      expect(g.created, isEmpty);
      expect(find.text('HOME g1'), findsOneWidget);
    });

    testWidgets('closing the Google chooser shows nothing', (t) async {
      final g = GoogleFake(error: _cancelled);
      await t.pumpWidget(signup(g));
      await agree(t);
      await tapGoogle(t, 'signup-google');
      expect(find.byKey(const Key('signup-error')), findsNothing);
      expect(find.textContaining('HOME'), findsNothing);
    });

    testWidgets('a failure shows a plain message, never raw text', (t) async {
      final g = GoogleFake(
        error: const AppException(
          type: AppExceptionType.network,
          message: 'raw network text',
        ),
      );
      await t.pumpWidget(signup(g));
      await agree(t);
      await tapGoogle(t, 'signup-google');
      expect(find.byKey(const Key('signup-error')), findsOneWidget);
      expect(find.textContaining('raw network text'), findsNothing);
    });
  });

  group('Log In', () {
    testWidgets('Google from Log In did not tick the Terms box', (t) async {
      final g = GoogleFake();
      await t.pumpWidget(login(g));
      await tapGoogle(t, 'login-google');
      expect(g.calls, [false]);
      expect(g.created, ['g1']);
      expect(find.text('HOME g1'), findsOneWidget);
    });

    testWidgets('closing the chooser on Log In shows nothing', (t) async {
      final g = GoogleFake(error: _cancelled);
      await t.pumpWidget(login(g));
      await tapGoogle(t, 'login-google');
      expect(find.textContaining('HOME'), findsNothing);
      expect(find.textContaining('cancelled'), findsNothing);
    });
  });

  testWidgets('big text on a small phone: no overflow', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final g = GoogleFake();
    for (final screen in [signup(g), login(g)]) {
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(2),
          ),
          child: screen,
        ),
      );
      await t.pump();
      expect(t.takeException(), isNull);
    }
  });
}
