import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/app_exception.dart';
import 'package:med_remind_app/features/auth/reset_password_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeSender {
  FakeSender({this.error});
  final Object? error;
  final sent = <String>[];

  Future<void> call(String email) async {
    sent.add(email);
    if (error != null) throw error!;
  }
}

Future<void> open(
  WidgetTester t,
  FakeSender sender, {
  Locale? locale,
  double width = 390,
  double height = 844,
  double textScale = 1.0,
}) async {
  t.view.physicalSize = Size(width * 2, height * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(sendReset: sender.call),
        ),
      ),
    ),
  );
  await t.pump();
}

Future<void> typeEmail(WidgetTester t, String text) async {
  await t.enterText(find.byType(TextField), text);
  await t.pump();
}

Future<void> tapSend(WidgetTester t) async {
  await t.ensureVisible(find.text('Send Reset Link'));
  await t.pump();
  await t.tap(find.text('Send Reset Link'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  group('email check', () {
    test('accepts normal addresses and trims spaces', () {
      expect(ResetPasswordScreen.isValidEmail('a@b.co'), isTrue);
      expect(
        ResetPasswordScreen.isValidEmail('  first.last@mail.example.com '),
        isTrue,
      );
    });

    test('rejects empty, spaces and broken addresses', () {
      for (final bad in [
        '',
        '   ',
        'abc',
        'a@b',
        '@b.com',
        'a@.com',
        'a b@c.com',
      ]) {
        expect(ResetPasswordScreen.isValidEmail(bad), isFalse, reason: bad);
      }
    });
  });

  testWidgets('an empty form shows the error and sends nothing', (t) async {
    final s = FakeSender();
    await open(t, s);
    await tapSend(t);
    expect(find.byKey(const Key('reset-email-error')), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(s.sent, isEmpty);
  });

  testWidgets('a broken address shows the error and sends nothing', (t) async {
    final s = FakeSender();
    await open(t, s);
    await typeEmail(t, 'not-an-email');
    await tapSend(t);
    expect(find.byKey(const Key('reset-email-error')), findsOneWidget);
    expect(s.sent, isEmpty);
  });

  testWidgets('a valid address is sent trimmed and shows the banner', (
    t,
  ) async {
    final s = FakeSender();
    await open(t, s);
    await typeEmail(t, '  me@example.com ');
    await tapSend(t);
    expect(s.sent, ['me@example.com']);
    expect(find.byKey(const Key('reset-sent-banner')), findsOneWidget);
    expect(find.byKey(const Key('reset-email-error')), findsNothing);
  });

  testWidgets('editing the address hides the success banner again', (t) async {
    final s = FakeSender();
    await open(t, s);
    await typeEmail(t, 'me@example.com');
    await tapSend(t);
    expect(find.byKey(const Key('reset-sent-banner')), findsOneWidget);
    await typeEmail(t, 'me@example.co');
    expect(find.byKey(const Key('reset-sent-banner')), findsNothing);
  });

  testWidgets('the keyboard Done key sends too', (t) async {
    final s = FakeSender();
    await open(t, s);
    await typeEmail(t, 'me@example.com');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(s.sent, ['me@example.com']);
  });

  testWidgets('an unknown address looks the same as a known one', (t) async {
    final s = FakeSender(
      error: const AppException(
        type: AppExceptionType.validation,
        message: 'There is no user record',
        code: 'user-not-found',
      ),
    );
    await open(t, s);
    await typeEmail(t, 'nobody@example.com');
    await tapSend(t);
    expect(find.byKey(const Key('reset-sent-banner')), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('no internet shows a clear message, not a raw error', (t) async {
    final s = FakeSender(
      error: const AppException(
        type: AppExceptionType.network,
        message: 'raw developer text [firebase_auth/network-request-failed]',
        code: 'network-request-failed',
      ),
    );
    await open(t, s);
    await typeEmail(t, 'me@example.com');
    await tapSend(t);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.textContaining('firebase_auth'), findsNothing);
    expect(find.textContaining('raw developer'), findsNothing);
    expect(find.byKey(const Key('reset-sent-banner')), findsNothing);
  });

  testWidgets('an unexpected error also shows a plain message', (t) async {
    final s = FakeSender(error: StateError('boom internal detail'));
    await open(t, s);
    await typeEmail(t, 'me@example.com');
    await tapSend(t);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.textContaining('boom'), findsNothing);
  });

  testWidgets('while sending, the button is off and shows Sending...', (
    t,
  ) async {
    final gate = Future<void>.delayed(const Duration(milliseconds: 300));
    final sent = <String>[];
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ResetPasswordScreen(
          sendReset: (e) {
            sent.add(e);
            return gate;
          },
        ),
      ),
    );
    await t.enterText(find.byType(TextField), 'me@example.com');
    await t.tap(find.text('Send Reset Link'));
    await t.pump();
    expect(find.text('Sending...'), findsOneWidget);
    // A second tap while sending sends nothing more.
    await t.tap(find.text('Sending...'));
    await t.pump();
    expect(sent.length, 1);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Send Reset Link'), findsOneWidget);
  });

  testWidgets('both back controls close the screen', (t) async {
    final s = FakeSender();
    var popped = 0;
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ResetPasswordScreen(sendReset: s.call),
                  ),
                );
                popped++;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    for (final key in ['reset-back', 'reset-back-to-login']) {
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(Key(key)));
      await t.pumpAndSettle();
    }
    expect(popped, 2);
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
      testWidgets('${e.key}: no overflow, banner shown', (t) async {
        final s = FakeSender();
        await open(t, s, width: e.value.width, height: e.value.height);
        await typeEmail(t, 'me@example.com');
        await tapSend(t);
        expect(t.takeException(), isNull);
        expect(find.byKey(const Key('reset-sent-banner')), findsOneWidget);
      });
    }

    for (final scale in [1.3, 2.0, 3.0]) {
      testWidgets('text x$scale on a small phone', (t) async {
        final s = FakeSender();
        await open(t, s, width: 320, height: 568, textScale: scale);
        await typeEmail(t, 'bad');
        await tapSend(t);
        await typeEmail(t, 'me@example.com');
        await tapSend(t);
        expect(t.takeException(), isNull);
      });
    }

    for (final code in ['es', 'fr', 'ar', 'hi']) {
      testWidgets('$code: translated, no overflow', (t) async {
        final s = FakeSender();
        await open(
          t,
          s,
          locale: Locale(code),
          width: 320,
          height: 568,
          textScale: 1.5,
        );
        expect(
          find.text('Reset Password'),
          findsNothing,
          reason: 'the title is translated',
        );
        await typeEmail(t, 'me@example.com');
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        expect(t.takeException(), isNull);
        expect(find.byKey(const Key('reset-sent-banner')), findsOneWidget);
      });
    }

    testWidgets('Arabic: the back arrow is on the right', (t) async {
      final s = FakeSender();
      await open(t, s, locale: const Locale('ar'));
      final back = t.getCenter(find.byKey(const Key('reset-back')));
      expect(back.dx, greaterThan(195));
    });
  });
}
