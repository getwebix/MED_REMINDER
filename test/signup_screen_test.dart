import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/features/auth/signup_failure.dart';
import 'package:med_remind_app/features/auth/signup_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

AppException fb(String code, {AppExceptionType? type}) => AppException(
  type: type ?? AppExceptionType.validation,
  message: 'raw english developer text [$code]',
  code: code,
);

class Fakes {
  Fakes({this.error, this.uid = 'new-uid'});

  Object? error;
  final String uid;

  final signUps = <Map<String, String>>[];
  final created = <String>[];
  final legal = <String>[];

  Future<String> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    signUps.add({'email': email, 'password': password, 'name': name});
    if (error != null) throw error!;
    return uid;
  }

  Future<void> onCreated(String uid) async => created.add(uid);

  void openLegal(BuildContext context, String id) => legal.add(id);
}

Widget app(
  Fakes f, {
  Locale? locale,
  double textScale = 1.0,
  bool asRoot = true,
}) {
  final screen = SignupScreen(
    signUp: f.signUp,
    onAccountCreated: f.onCreated,
    openLegalDoc: f.openLegal,
    loginBuilder: (_) => const Scaffold(body: Text('LOGIN-SCREEN')),
    verifyBuilder: (_, email, password, sent) =>
        Scaffold(body: Text('VERIFY $email $sent')),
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
        ? screen
        : Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => screen)),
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

Finder get nameField => find.byType(TextField).at(0);
Finder get emailField => find.byType(TextField).at(1);
Finder get passwordField => find.byType(TextField).at(2);

/// Scrolls [target] well inside the screen (ensureVisible leaves it on the
/// very edge, where taps can miss).
Future<void> reveal(WidgetTester t, Finder target) async {
  await t.ensureVisible(target);
  await t.pump();
  final scroll = find.byType(SingleChildScrollView).first;
  await t.drag(scroll, const Offset(0, 120), warnIfMissed: false);
  await t.pump();
}

Future<void> fill(
  WidgetTester t, {
  String name = 'Sarah Johnson',
  String email = 'sarah@email.com',
  String pw = 'Abcdef1!xyz9',
  bool agree = true,
}) async {
  await t.enterText(nameField, name);
  await t.enterText(emailField, email);
  await t.enterText(passwordField, pw);
  if (agree) {
    await reveal(t, find.byKey(const Key('signup-agree')));
    await t.tap(find.byKey(const Key('signup-agree')));
  }
  await t.pump();
}

Future<void> tapCreate(WidgetTester t) async {
  await reveal(t, find.text('Create Account').last);
  await t.tap(find.text('Create Account').last);
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  group('SignupFailures.classify', () {
    test('the three known cases', () {
      expect(
        SignupFailures.classify(fb('email-already-in-use')),
        SignupFailure.emailInUse,
      );
      expect(
        SignupFailures.classify(fb('weak-password')),
        SignupFailure.weakPassword,
      );
      expect(
        SignupFailures.classify(fb('invalid-email')),
        SignupFailure.invalidEmail,
      );
    });

    test('anything else is "other"', () {
      expect(
        SignupFailures.classify(fb('internal-error')),
        SignupFailure.other,
      );
      expect(SignupFailures.classify(StateError('x')), SignupFailure.other);
    });
  });

  group('form', () {
    testWidgets('Create Account is off until the terms are agreed', (t) async {
      final f = Fakes();
      await open(t, f);
      await fill(t, agree: false);
      final button = find.widgetWithText(ElevatedButton, 'Create Account');
      expect(t.widget<ElevatedButton>(button).onPressed, isNull);
      await t.ensureVisible(find.byKey(const Key('signup-agree')));
      await t.tap(find.byKey(const Key('signup-agree')));
      await t.pump();
      expect(t.widget<ElevatedButton>(button).onPressed, isNotNull);
    });

    testWidgets('an empty form: three messages, nothing sent', (t) async {
      final f = Fakes();
      await open(t, f);
      await fill(t, name: '', email: '', pw: '');
      await tapCreate(t);
      expect(find.byKey(const Key('signup-name-error')), findsOneWidget);
      expect(find.byKey(const Key('signup-email-error')), findsOneWidget);
      expect(find.byKey(const Key('signup-password-error')), findsOneWidget);
      expect(f.signUps, isEmpty);
    });

    testWidgets('a name of only spaces is refused', (t) async {
      final f = Fakes();
      await open(t, f);
      await fill(t, name: '   ');
      await tapCreate(t);
      expect(find.byKey(const Key('signup-name-error')), findsOneWidget);
      expect(f.signUps, isEmpty);
    });

    testWidgets('a broken e-mail is refused', (t) async {
      final f = Fakes();
      await open(t, f);
      await fill(t, email: 'sarah@email');
      await tapCreate(t);
      expect(find.byKey(const Key('signup-email-error')), findsOneWidget);
      expect(f.signUps, isEmpty);
    });

    testWidgets('a 7-character password is refused, 8 is accepted', (t) async {
      final f = Fakes();
      await open(t, f);
      await fill(t, pw: 'Abcde1!');
      await tapCreate(t);
      expect(find.byKey(const Key('signup-password-error')), findsOneWidget);
      expect(f.signUps, isEmpty);

      await t.enterText(passwordField, 'Abcdef1!');
      await t.pump();
      await tapCreate(t);
      expect(f.signUps.length, 1);
    });

    testWidgets('a long password manager password is accepted', (t) async {
      final f = Fakes();
      await open(t, f);
      final long = 'Aa1!${'x' * 50}'; // 54 characters
      await fill(t, pw: long);
      await tapCreate(t);
      expect(f.signUps.single['password'], long);
    });

    testWidgets('the password field stops at 64 characters', (t) async {
      final f = Fakes();
      await open(t, f);
      await t.enterText(passwordField, 'a' * 80);
      await t.pump();
      expect(t.widget<TextField>(passwordField).controller!.text.length, 64);
    });

    testWidgets('typing removes that field\'s message', (t) async {
      final f = Fakes();
      await open(t, f);
      await fill(t, name: '', email: '', pw: '');
      await tapCreate(t);
      await t.enterText(nameField, 'S');
      await t.pump();
      expect(find.byKey(const Key('signup-name-error')), findsNothing);
      expect(find.byKey(const Key('signup-email-error')), findsOneWidget);
    });

    testWidgets('the keyboard Done on the password creates the account', (
      t,
    ) async {
      final f = Fakes();
      await open(t, f);
      await fill(t);
      await t.showKeyboard(passwordField);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(f.signUps.length, 1);
    });

    testWidgets('there are no Google / Apple buttons', (t) async {
      await open(t, Fakes());
      expect(find.text('Google'), findsNothing);
      expect(find.text('Apple'), findsNothing);
      expect(find.text('or continue with'), findsNothing);
    });
  });

  group('strength bar', () {
    testWidgets('shows the word for the typed password', (t) async {
      await open(t, Fakes());
      expect(find.text('Weak'), findsNothing);
      await t.enterText(passwordField, 'abc');
      await t.pump();
      expect(find.text('Weak'), findsOneWidget);
      await t.enterText(passwordField, 'Abcdefg1');
      await t.pump();
      expect(find.text('Good'), findsOneWidget);
      await t.enterText(passwordField, 'Correct-Horse-9-Battery');
      await t.pump();
      expect(find.text('Strong'), findsOneWidget);
    });
  });

  group('creating the account', () {
    testWidgets('success: name/e-mail trimmed, setup marked, goes to Verify', (
      t,
    ) async {
      final f = Fakes(uid: 'abc');
      await open(t, f);
      await fill(t, name: '  Sarah Johnson ', email: ' sarah@email.com ');
      await tapCreate(t);
      await t.pumpAndSettle();
      expect(f.signUps.single['name'], 'Sarah Johnson');
      expect(f.signUps.single['email'], 'sarah@email.com');
      expect(f.created, ['abc']);
      expect(find.text('VERIFY sarah@email.com true'), findsOneWidget);
      expect(find.text('LOGIN-SCREEN'), findsNothing);
    });

    testWidgets('success clears the screens behind it', (t) async {
      final f = Fakes();
      await open(t, f, asRoot: false);
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await fill(t);
      await tapCreate(t);
      await t.pumpAndSettle();
      expect(find.textContaining('VERIFY'), findsOneWidget);
      expect(find.text('open'), findsNothing);
    });

    testWidgets('an existing e-mail: a clear message, stays', (t) async {
      final f = Fakes(error: fb('email-already-in-use'));
      await open(t, f);
      await fill(t);
      await tapCreate(t);
      expect(find.textContaining('already exists'), findsOneWidget);
      expect(find.textContaining('raw english'), findsNothing);
      expect(f.created, isEmpty);
      expect(find.text('LOGIN-SCREEN'), findsNothing);
    });

    testWidgets('a weak password from Firebase', (t) async {
      final f = Fakes(error: fb('weak-password'));
      await open(t, f);
      await fill(t);
      await tapCreate(t);
      expect(find.textContaining('too weak'), findsOneWidget);
    });

    testWidgets('no internet: the app-wide message, no raw text', (t) async {
      final f = Fakes(
        error: fb('network-request-failed', type: AppExceptionType.network),
      );
      await open(t, f);
      await fill(t);
      await tapCreate(t);
      expect(find.byKey(const Key('signup-error')), findsOneWidget);
      expect(find.textContaining('raw english'), findsNothing);
    });

    testWidgets('an unexpected error shows no raw text', (t) async {
      final f = Fakes(error: StateError('internal boom'));
      await open(t, f);
      await fill(t);
      await tapCreate(t);
      expect(find.byKey(const Key('signup-error')), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
    });

    testWidgets('editing a field removes the error', (t) async {
      final f = Fakes(error: fb('email-already-in-use'));
      await open(t, f);
      await fill(t);
      await tapCreate(t);
      expect(find.byKey(const Key('signup-error')), findsOneWidget);
      await t.enterText(emailField, 'other@email.com');
      await t.pump();
      expect(find.byKey(const Key('signup-error')), findsNothing);
    });

    testWidgets('while creating: button says so, a 2nd tap is ignored', (
      t,
    ) async {
      var calls = 0;
      t.view.physicalSize = const Size(780, 1688);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SignupScreen(
            signUp: ({required email, required password, required name}) async {
              calls++;
              await Future<void>.delayed(const Duration(milliseconds: 300));
              return 'u';
            },
            onAccountCreated: (_) async {},
            loginBuilder: (_) => const Scaffold(body: Text('LOGIN-SCREEN')),
            verifyBuilder: (_, email, password, sent) =>
                const Scaffold(body: Text('VERIFY-SCREEN')),
          ),
        ),
      );
      await fill(t);
      await tapCreate(t);
      expect(find.text('Creating Account...'), findsOneWidget);
      await t.tap(find.text('Creating Account...'), warnIfMissed: false);
      await t.pump();
      expect(calls, 1);
      await t.pumpAndSettle();
      expect(find.text('VERIFY-SCREEN'), findsOneWidget);
    });
  });

  testWidgets('the language chip is at the top', (t) async {
    await open(t, Fakes());
    expect(find.byKey(const Key('language-chip')), findsOneWidget);
  });

  group('terms and links', () {
    testWidgets('the two document names open the right documents', (t) async {
      final f = Fakes();
      await open(t, f);
      await t.ensureVisible(find.byKey(const Key('signup-agree')));
      await t.pump();
      final text = find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('I agree'),
      );
      expect(text, findsOneWidget);
      expect(
        t.widget<RichText>(text).text.toPlainText(),
        'I agree to the Terms of Service and the Privacy Policy',
      );

      Future<void> tapWord(String word) async {
        final rich = t.widget<RichText>(text);
        final plain = rich.text.toPlainText();
        final start = plain.indexOf(word);
        final box = t.renderObject<RenderParagraph>(text);
        final boxes = box.getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: start + word.length),
        );
        final rect = boxes.first.toRect();
        await t.tapAt(box.localToGlobal(rect.center));
        await t.pump();
      }

      await tapWord('Terms of Service');
      await tapWord('Privacy Policy');
      expect(f.legal, ['terms', 'privacy']);
    });

    testWidgets('Log In opens the login screen', (t) async {
      await open(t, Fakes());
      await t.ensureVisible(find.byKey(const Key('signup-login')));
      await t.pump();
      await t.tap(find.byKey(const Key('signup-login')));
      await t.pumpAndSettle();
      expect(find.text('LOGIN-SCREEN'), findsOneWidget);
    });

    testWidgets('the back arrow shows only when there is somewhere to go', (
      t,
    ) async {
      await open(t, Fakes());
      expect(find.byKey(const Key('signup-back')), findsNothing);
    });

    testWidgets('the back arrow works when pushed', (t) async {
      await open(t, Fakes(), asRoot: false);
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('signup-back')));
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
      testWidgets('${e.key}: no overflow, messages shown', (t) async {
        final f = Fakes(error: fb('email-already-in-use'));
        await open(t, f, w: e.value.width, h: e.value.height);
        await fill(t, name: '', email: 'bad', pw: 'x');
        await tapCreate(t);
        expect(t.takeException(), isNull);
        await fill(t, agree: false);
        await tapCreate(t);
        expect(t.takeException(), isNull);
        expect(find.byKey(const Key('signup-error')), findsOneWidget);
      });
    }

    for (final scale in [1.3, 2.0, 3.0]) {
      testWidgets('text x$scale on a small phone', (t) async {
        final f = Fakes(error: fb('email-already-in-use'));
        await open(t, f, w: 320, h: 568, textScale: scale);
        await fill(t, name: '', email: 'bad', pw: 'x');
        await tapCreate(t);
        await t.enterText(passwordField, 'Correct-Horse-9-Battery');
        await t.pump();
        expect(t.takeException(), isNull);
      });
    }

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: translated, no overflow', (t) async {
        final f = Fakes(error: fb('email-already-in-use'));
        await open(t, f, w: 320, h: 568, textScale: 1.5, locale: Locale(code));
        expect(find.text('Create Account'), findsNothing);
        expect(find.text('Full Name'), findsNothing);
        await t.enterText(nameField, 'A');
        await t.enterText(emailField, 'a@b.co');
        await t.enterText(passwordField, 'Correct-Horse-9-Battery');
        await t.pump();
        expect(t.takeException(), isNull);
        await t.ensureVisible(find.byKey(const Key('signup-agree')));
        await t.pump();
        await t.tap(find.byKey(const Key('signup-agree')));
        await t.pump();
        await t.showKeyboard(passwordField);
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        expect(t.takeException(), isNull);
        expect(find.byKey(const Key('signup-error')), findsOneWidget);
      });
    }

    testWidgets('the agreement sentence keeps the language word order', (
      t,
    ) async {
      await open(t, Fakes(), locale: const Locale('hi'));
      final text = find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('सहमत'),
      );
      expect(text, findsOneWidget);
      final plain = t.widget<RichText>(text).text.toPlainText();
      expect(plain.contains('सेवा की शर्तें'), isTrue);
      expect(plain.contains('गोपनीयता नीति'), isTrue);
      expect(plain.endsWith('सहमत हूँ'), isTrue);
    });
  });
}
