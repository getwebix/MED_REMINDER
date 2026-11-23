import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/account_deletion_policy.dart';
import 'package:med_remind_app/core/account_deletion_summary.dart';
import 'package:med_remind_app/features/settings/account_screen.dart';
import 'package:med_remind_app/features/settings/account_source.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';

class FakeAccount implements AccountSource {
  FakeAccount({
    this.name = 'Amina Khan',
    this.email = 'amina@example.com',
    this.emailVerified = true,
    this.methods = const {SignInMethod.password},
  });

  @override
  String name;
  @override
  String? email;
  @override
  bool emailVerified;
  @override
  Set<SignInMethod> methods;

  final saved = <String>[];
  final resets = <String>[];
  int signOuts = 0;
  int storeOpens = 0;
  int refreshes = 0;
  int deletionRequests = 0;
  int deletionCancels = 0;

  Object? saveError;
  Object? resetError;
  Object? signOutError;
  Object? storeError;
  Object? deletionError;
  Completer<void>? saveGate;
  DeletionSummary? summary;

  final status = ValueNotifier<DeletionStatus>(DeletionStatus.none);

  @override
  Future<void> saveName(String value) async {
    saved.add(value);
    if (saveGate != null) await saveGate!.future;
    if (saveError != null) throw saveError!;
    name = value;
  }

  @override
  Future<void> sendPasswordReset(String value) async {
    resets.add(value);
    if (resetError != null) throw resetError!;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    if (signOutError != null) throw signOutError!;
  }

  @override
  Future<void> openStore() async {
    storeOpens++;
    if (storeError != null) throw storeError!;
  }

  @override
  ValueListenable<DeletionStatus> get deletionStatus => status;

  @override
  void refreshDeletion() => refreshes++;

  @override
  Future<DeletionSummary?> loadDeletionSummary() async => summary;

  @override
  Future<void> requestDeletion() async {
    deletionRequests++;
    if (deletionError != null) throw deletionError!;
  }

  @override
  Future<void> cancelDeletion() async {
    deletionCancels++;
    if (deletionError != null) throw deletionError!;
  }
}

class Opened {
  int photos = 0;
}

Future<Opened> open(
  WidgetTester t,
  FakeAccount source, {
  String language = 'en',
  double w = 390,
  double h = 1800,
}) async {
  final opened = Opened();
  t.view.physicalSize = Size(w * 2, h * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AccountScreen(
        source: source,
        changePhoto: (_) async => opened.photos++,
        exportPage: () => const Scaffold(body: Text('export-page')),
        signedOutPage: () => const Scaffold(body: Text('signed-out-home')),
      ),
    ),
  );
  await t.pump();
  return opened;
}

Future<void> tapKey(WidgetTester t, String key) async {
  final finder = find.byKey(Key(key));
  await t.ensureVisible(finder);
  await t.pump();
  await t.tap(finder);
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
}

Future<void> typeName(WidgetTester t, String value) async {
  await t.enterText(find.byKey(const Key('account-name-field')), value);
  await t.pump();
}

String textOf(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!;

bool saveEnabled(WidgetTester t) =>
    t.widget<InkWell>(find.byKey(const Key('account-save'))).onTap != null;

void main() {
  group('what it shows', () {
    testWidgets('the account name and the sign-in email', (t) async {
      final src = FakeAccount();
      await open(t, src);
      expect(textOf(t, 'account-name-title'), 'Amina Khan');
      expect(textOf(t, 'account-email-title'), 'amina@example.com');
      expect(textOf(t, 'account-email-field'), 'amina@example.com');
      expect(src.refreshes, 1);
      final field = t.widget<TextField>(
        find.byKey(const Key('account-name-field')),
      );
      expect(field.controller!.text, 'Amina Khan');
    });

    testWidgets('a verified email says Verified', (t) async {
      await open(t, FakeAccount());
      expect(textOf(t, 'account-email-state'), 'Verified');
    });

    testWidgets('an unverified email says Not verified', (t) async {
      await open(t, FakeAccount(emailVerified: false));
      expect(textOf(t, 'account-email-state'), 'Not verified');
    });

    testWidgets('no email: says so and claims no verification', (t) async {
      await open(t, FakeAccount(email: null, methods: {SignInMethod.google}));
      expect(textOf(t, 'account-email-title'), 'No email on file');
      expect(find.byKey(const Key('account-email-state')), findsNothing);
    });

    testWidgets('nothing made up', (t) async {
      await open(t, FakeAccount());
      for (final text in [
        'Caregiver sync',
        'Updated 3 months ago',
        'Apple',
        'Google',
        'LINKED',
        'Link',
        '(no email',
      ]) {
        expect(find.textContaining(text), findsNothing, reason: text);
      }
    });
  });

  group('sign-in methods are the real ones', () {
    testWidgets('password only: Change password and the password method', (
      t,
    ) async {
      await open(t, FakeAccount(methods: {SignInMethod.password}));
      expect(find.byKey(const Key('account-change-password')), findsOneWidget);
      expect(find.byKey(const Key('account-method-password')), findsOneWidget);
      expect(find.byKey(const Key('account-method-google')), findsNothing);
      expect(find.byKey(const Key('account-method-apple')), findsNothing);
    });

    testWidgets('Google only: no password to change', (t) async {
      await open(t, FakeAccount(methods: {SignInMethod.google}));
      expect(find.byKey(const Key('account-change-password')), findsNothing);
      expect(find.byKey(const Key('account-method-google')), findsOneWidget);
    });

    testWidgets('Apple and password together', (t) async {
      await open(
        t,
        FakeAccount(methods: {SignInMethod.password, SignInMethod.apple}),
      );
      expect(find.byKey(const Key('account-method-apple')), findsOneWidget);
      expect(find.byKey(const Key('account-change-password')), findsOneWidget);
    });

    testWidgets('no known method: no Security section', (t) async {
      await open(t, FakeAccount(methods: const {}));
      expect(find.text('SECURITY'), findsNothing);
    });
  });

  group('saving the name', () {
    testWidgets('nothing to save: disabled', (t) async {
      await open(t, FakeAccount());
      expect(saveEnabled(t), isFalse);
    });

    testWidgets('a new name enables it, saves it trimmed and says so', (
      t,
    ) async {
      final src = FakeAccount();
      await open(t, src);
      await typeName(t, '  Amina K.  ');
      expect(saveEnabled(t), isTrue);
      await tapKey(t, 'account-save');
      expect(src.saved, ['Amina K.']);
      expect(find.text('Changes saved'), findsOneWidget);
      expect(textOf(t, 'account-name-title'), 'Amina K.');
      expect(saveEnabled(t), isFalse);
    });

    testWidgets('going back to the old name disables it again', (t) async {
      await open(t, FakeAccount());
      await typeName(t, 'Other');
      await typeName(t, 'Amina Khan');
      expect(saveEnabled(t), isFalse);
    });

    testWidgets('an empty name is refused with a message', (t) async {
      final src = FakeAccount();
      await open(t, src);
      await typeName(t, '   ');
      await tapKey(t, 'account-save');
      expect(find.byKey(const Key('account-name-error')), findsOneWidget);
      expect(src.saved, isEmpty);
    });

    testWidgets('the error goes away when typing again', (t) async {
      await open(t, FakeAccount());
      await typeName(t, '   ');
      await tapKey(t, 'account-save');
      await typeName(t, 'A');
      expect(find.byKey(const Key('account-name-error')), findsNothing);
    });

    testWidgets('a failure: a localized message, never the raw error', (
      t,
    ) async {
      final src = FakeAccount()..saveError = Exception('raw boom');
      await open(t, src, language: 'es');
      await typeName(t, 'Nuevo');
      await tapKey(t, 'account-save');
      expect(
        find.text('No se pudo guardar. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(find.textContaining('boom'), findsNothing);
      expect(textOf(t, 'account-name-title'), 'Amina Khan');
    });

    testWidgets('a second tap while saving saves once', (t) async {
      final gate = Completer<void>();
      final src = FakeAccount()..saveGate = gate;
      await open(t, src);
      await typeName(t, 'Nuevo');
      await tapKey(t, 'account-save');
      await t.tap(find.byKey(const Key('account-save')));
      await t.pump();
      expect(src.saved, hasLength(1));
      gate.complete();
      await t.pumpAndSettle();
    });
  });

  group('change password', () {
    testWidgets('Cancel sends nothing', (t) async {
      final src = FakeAccount();
      await open(t, src);
      await tapKey(t, 'account-change-password');
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('account-reset-cancel')));
      await t.pumpAndSettle();
      expect(src.resets, isEmpty);
    });

    testWidgets('Send link sends to the account email', (t) async {
      final src = FakeAccount();
      await open(t, src);
      await tapKey(t, 'account-change-password');
      await t.pumpAndSettle();
      expect(find.textContaining('amina@example.com'), findsWidgets);
      await t.tap(find.byKey(const Key('account-reset-send')));
      await t.pumpAndSettle();
      expect(src.resets, ['amina@example.com']);
      expect(
        find.text('Password reset link sent to amina@example.com'),
        findsOneWidget,
      );
    });

    testWidgets('a failure: localized message', (t) async {
      final src = FakeAccount()..resetError = Exception('raw smtp');
      await open(t, src, language: 'fr');
      await tapKey(t, 'account-change-password');
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('account-reset-send')));
      await t.pumpAndSettle();
      expect(
        find.text("Impossible d'envoyer l'e-mail. Réessayez."),
        findsOneWidget,
      );
      expect(find.textContaining('smtp'), findsNothing);
    });
  });

  group('log out', () {
    testWidgets('Cancel keeps the person signed in', (t) async {
      final src = FakeAccount();
      await open(t, src);
      await tapKey(t, 'account-signout');
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('account-signout-cancel')));
      await t.pumpAndSettle();
      expect(src.signOuts, 0);
    });

    testWidgets('Confirm signs out and goes to the start', (t) async {
      final src = FakeAccount();
      await open(t, src);
      await tapKey(t, 'account-signout');
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('account-signout-confirm')));
      await t.pumpAndSettle();
      expect(src.signOuts, 1);
      expect(find.text('signed-out-home'), findsOneWidget);
    });

    testWidgets('a failure: localized message and stays', (t) async {
      final src = FakeAccount()..signOutError = Exception('raw');
      await open(t, src);
      await tapKey(t, 'account-signout');
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('account-signout-confirm')));
      await t.pumpAndSettle();
      expect(
        find.text('Could not sign out. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('signed-out-home'), findsNothing);
    });
  });

  group('account deletion', () {
    testWidgets('the sheet lists what is deleted; Keep requests nothing', (
      t,
    ) async {
      final src = FakeAccount()
        ..summary = const DeletionSummary(
          owned: [OwnedProfileInfo(name: 'Mom', otherMembers: 2)],
          memberOf: 1,
        );
      await open(t, src);
      await tapKey(t, 'account-delete');
      await t.pumpAndSettle();
      expect(find.textContaining('Mom'), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('delete-sheet-keep')));
      await t.tap(find.byKey(const Key('delete-sheet-keep')));
      await t.pumpAndSettle();
      expect(src.deletionRequests, 0);
    });

    testWidgets('Confirm schedules the deletion and says so', (t) async {
      final src = FakeAccount();
      await open(t, src);
      await tapKey(t, 'account-delete');
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('delete-sheet-confirm')));
      await t.tap(find.byKey(const Key('delete-sheet-confirm')));
      await t.pumpAndSettle();
      expect(src.deletionRequests, 1);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('a failure: localized message, no raw error', (t) async {
      final src = FakeAccount()..deletionError = Exception('raw firestore');
      await open(t, src);
      await tapKey(t, 'account-delete');
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('delete-sheet-confirm')));
      await t.tap(find.byKey(const Key('delete-sheet-confirm')));
      await t.pumpAndSettle();
      expect(find.textContaining('firestore'), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('the sheet links to export and to the store', (t) async {
      final src = FakeAccount();
      await open(t, src);
      await tapKey(t, 'account-delete');
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('delete-sheet-store')));
      await t.tap(find.byKey(const Key('delete-sheet-store')));
      await t.pump();
      expect(src.storeOpens, 1);
      await t.ensureVisible(find.byKey(const Key('delete-sheet-export')));
      await t.tap(find.byKey(const Key('delete-sheet-export')));
      await t.pumpAndSettle();
      expect(find.text('export-page'), findsOneWidget);
    });

    testWidgets('the store cannot be opened: the person is told', (t) async {
      final src = FakeAccount()..storeError = Exception('no browser');
      await open(t, src);
      await tapKey(t, 'account-delete');
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('delete-sheet-store')));
      await t.tap(find.byKey(const Key('delete-sheet-store')));
      await t.pumpAndSettle();
      expect(
        find.text('Could not open the store. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('scheduled: shows the days left and a way to cancel', (
      t,
    ) async {
      final src = FakeAccount();
      src.status.value = const DeletionStatus(
        phase: DeletionPhase.scheduled,
        daysLeft: 5,
      );
      await open(t, src);
      expect(find.byKey(const Key('account-delete')), findsNothing);
      expect(textOf(t, 'account-deletion-body'), contains('5'));
      await tapKey(t, 'account-deletion-cancel');
      expect(src.deletionCancels, 1);
    });

    testWidgets('due: says it will run, and can still be cancelled', (t) async {
      final src = FakeAccount();
      src.status.value = const DeletionStatus(phase: DeletionPhase.due);
      await open(t, src);
      expect(find.byKey(const Key('account-deletion-cancel')), findsOneWidget);
    });

    testWidgets('the status follows a change while open', (t) async {
      final src = FakeAccount();
      await open(t, src);
      expect(find.byKey(const Key('account-delete')), findsOneWidget);
      src.status.value = const DeletionStatus(
        phase: DeletionPhase.scheduled,
        daysLeft: 7,
      );
      await t.pump();
      expect(find.byKey(const Key('account-delete')), findsNothing);
    });
  });

  testWidgets('the photo can be changed from the picture and the link', (
    t,
  ) async {
    final opened = await open(t, FakeAccount());
    await t.tap(find.byKey(const Key('account-photo')));
    await t.pump();
    expect(opened.photos, 1);
    await t.tap(find.text('Change photo'));
    await t.pump();
    expect(opened.photos, 2);
  });

  group('5 languages, all sizes', () {
    const english = [
      'Account',
      'Profile info',
      'PROFILE INFO',
      'Full name',
      'Email address',
      'Verified',
      'Change photo',
      'Change password',
      'Save changes',
      'Account deletion',
      'Export data',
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
          final src = FakeAccount(
            name: 'A very long account name that goes on and on',
            email: 'a.very.long.email.address.for.testing@example-company.com',
            methods: {
              SignInMethod.password,
              SignInMethod.google,
              SignInMethod.apple,
            },
          );
          await open(t, src, language: code, w: size.width, h: size.height);
          expect(t.takeException(), isNull);
          await t.drag(
            find.byType(SingleChildScrollView),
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
