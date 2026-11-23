import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/settings/help_support_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/models/faq_item.dart';

class Calls {
  final emails = <Uri>[];
}

Future<Calls> open(
  WidgetTester t, {
  String language = 'en',
  double w = 390,
  double h = 2200,
  Future<List<FaqItem>> Function(String)? loadFaq,
  Future<bool> Function(Uri)? openEmail,
}) async {
  final calls = Calls();
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HelpSupportScreen(
        loadFaq: loadFaq ?? (_) async => const [],
        cachedFaq: (_) => null,
        openEmail:
            openEmail ??
            (uri) async {
              calls.emails.add(uri);
              return true;
            },
        requestPage: () => const Scaffold(body: Text('request-page')),
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
  return calls;
}

void main() {
  group('what it shows', () {
    testWidgets('the bundled FAQ when the server has none', (t) async {
      await open(t);
      expect(find.text('How do I change a dose time?'), findsOneWidget);
      expect(find.text("Why didn't I get a reminder?"), findsOneWidget);
      expect(find.text('How do I get a copy of my data?'), findsOneWidget);
      expect(find.text('How do I add a family member?'), findsOneWidget);
    });

    testWidgets('nothing that cannot be true', (t) async {
      await open(t);
      for (final text in [
        'Live Team',
        'Online',
        'HIPAA',
        'Encrypted',
        'Compliant',
        'Average response',
        'under 2 hours',
        'Was this page helpful',
        'Thanks for your feedback',
        'escalated notification',
      ]) {
        expect(find.textContaining(text), findsNothing, reason: text);
      }
      expect(find.text('We reply by email'), findsOneWidget);
    });

    testWidgets('the data FAQ points to Data Export', (t) async {
      await open(t);
      await t.tap(find.text('How do I get a copy of my data?'));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Data Export'), findsOneWidget);
    });

    testWidgets('the server FAQ replaces the bundled one', (t) async {
      await open(
        t,
        loadFaq: (_) async => const [
          FaqItem(
            id: 'a',
            question: 'Server question?',
            answer: 'Server answer',
          ),
        ],
      );
      expect(find.text('Server question?'), findsOneWidget);
      expect(find.text('How do I change a dose time?'), findsNothing);
    });

    testWidgets('while waiting for the server: a skeleton, not a spinner', (
      t,
    ) async {
      final gate = Completer<List<FaqItem>>();
      await open(t, loadFaq: (_) => gate.future);
      expect(find.byKey(const Key('skeleton-list')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      gate.complete(const []);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('How do I change a dose time?'), findsOneWidget);
    });

    testWidgets('the version line is the real one', (t) async {
      await open(t);
      expect(find.byKey(const Key('help-version')), findsOneWidget);
      expect(find.textContaining('MedRemind v1.0.0'), findsOneWidget);
    });
  });

  group('search and answers', () {
    testWidgets('searching narrows the list; clearing brings it back', (
      t,
    ) async {
      await open(t);
      await t.enterText(find.byKey(const Key('help-search')), 'family');
      await t.pump();
      expect(find.text('How do I add a family member?'), findsOneWidget);
      expect(find.text('How do I change a dose time?'), findsNothing);
      await t.tap(find.byKey(const Key('help-search-clear')));
      await t.pump();
      expect(find.text('How do I change a dose time?'), findsOneWidget);
    });

    testWidgets('no match says so', (t) async {
      await open(t);
      await t.enterText(find.byKey(const Key('help-search')), 'zzzzzz');
      await t.pump();
      expect(find.text('No matching articles.'), findsOneWidget);
    });

    testWidgets('a question opens and closes its answer', (t) async {
      await open(t);
      final answer = find.textContaining('battery optimization');
      expect(answer, findsNothing);
      await t.tap(find.text("Why didn't I get a reminder?"));
      await t.pump(const Duration(milliseconds: 300));
      expect(answer, findsOneWidget);
      await t.tap(find.text("Why didn't I get a reminder?"));
      await t.pump(const Duration(milliseconds: 300));
      expect(answer, findsNothing);
    });
  });

  group('contacting support', () {
    testWidgets('Email opens a message to support with the app version', (
      t,
    ) async {
      final calls = await open(t);
      await t.tap(find.byKey(const Key('help-email')));
      await t.pump();
      final uri = calls.emails.single;
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'support@medremind.app');
      expect(uri.queryParameters['subject'], contains('1.0.0'));
      expect(uri.queryParameters['body'], contains('MedRemind v1.0.0'));
    });

    testWidgets('no email app: the address is shown', (t) async {
      await open(t, openEmail: (_) async => false);
      await t.tap(find.byKey(const Key('help-email')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('support@medremind.app'), findsWidgets);
    });

    testWidgets('Submit a request opens the request page', (t) async {
      await open(t);
      await t.tap(find.byKey(const Key('help-submit-request')));
      await t.pumpAndSettle();
      expect(find.text('request-page'), findsOneWidget);
    });
  });

  group('5 languages, all sizes', () {
    const english = [
      'Help & Support',
      'Search FAQ...',
      'Email Support',
      'Submit a Request',
      'Still Need Help?',
      'STILL NEED HELP?',
      'We reply by email',
      'How do I change a dose time?',
    ];
    for (final code in ['en', 'es', 'fr', 'ar', 'hi']) {
      for (final size in const [
        Size(320, 568),
        Size(390, 844),
        Size(768, 1024),
      ]) {
        testWidgets('$code ${size.width.toInt()}x${size.height.toInt()}', (
          t,
        ) async {
          await open(t, language: code, w: size.width, h: size.height);
          expect(t.takeException(), isNull);
          await t.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -3000),
          );
          await t.pump();
          expect(t.takeException(), isNull);
          if (code != 'en') {
            for (final word in english) {
              expect(find.text(word), findsNothing, reason: word);
            }
          }
        });
      }
    }
  });
}
