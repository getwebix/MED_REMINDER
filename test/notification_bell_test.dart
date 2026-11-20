import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/features/home/notifications_inbox_screen.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/widgets/notification_bell.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Host extends StatefulWidget {
  const Host({
    super.key,
    required this.initial,
    required this.unseen,
    this.every = const Duration(minutes: 10),
  });
  final String? initial;
  final Future<int> Function(String) unseen;
  final Duration every;

  static final hostKey = GlobalKey<HostState>();

  @override
  State<Host> createState() => HostState();
}

class HostState extends State<Host> {
  late String? id = widget.initial;

  void switchTo(String? next) => setState(() => id = next);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          color: Colors.black,
          child: NotificationBell(
            profileId: id,
            unseenNotifications: widget.unseen,
            checkEvery: widget.every,
          ),
        ),
      ),
    );
  }
}

Future<void> show(
  WidgetTester t, {
  String? id = 'p',
  required Future<int> Function(String) unseen,
  Duration every = const Duration(minutes: 10),
}) async {
  await t.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Host(key: Host.hostKey, initial: id, unseen: unseen, every: every),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

const dot = Key('notification-bell-dot');
const bell = Key('notification-bell');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('nothing new: no dot', (t) async {
    await show(t, unseen: (_) async => 0);
    expect(find.byKey(dot), findsNothing);
    expect(find.byKey(bell), findsOneWidget);
  });

  testWidgets('something new: a dot', (t) async {
    await show(t, unseen: (_) async => 3);
    expect(find.byKey(dot), findsOneWidget);
  });

  testWidgets('a failed check shows no dot and no crash', (t) async {
    await show(t, unseen: (_) async => throw StateError('offline'));
    expect(find.byKey(dot), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('a failed later check keeps the dot', (t) async {
    var calls = 0;
    await show(
      t,
      every: const Duration(seconds: 1),
      unseen: (_) async {
        calls++;
        if (calls > 1) throw StateError('offline');
        return 1;
      },
    );
    expect(find.byKey(dot), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(find.byKey(dot), findsOneWidget);
  });

  testWidgets('no profile: no check, no dot, the bell does nothing', (t) async {
    var calls = 0;
    await show(
      t,
      id: '',
      unseen: (_) async {
        calls++;
        return 5;
      },
    );
    expect(calls, 0);
    expect(find.byKey(dot), findsNothing);
    await t.tap(find.byKey(bell));
    await t.pump();
    expect(find.byType(NotificationsInboxScreen), findsNothing);
  });

  testWidgets('another profile is checked again', (t) async {
    final asked = <String>[];
    await show(
      t,
      unseen: (id) async {
        asked.add(id);
        return id == 'a' ? 2 : 0;
      },
      id: 'a',
    );
    expect(find.byKey(dot), findsOneWidget);
    Host.hostKey.currentState!.switchTo('b');
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(asked, ['a', 'b']);
    expect(find.byKey(dot), findsNothing);
  });

  testWidgets('it is checked again every so often', (t) async {
    var n = 0;
    await show(t, every: const Duration(seconds: 1), unseen: (_) async => n);
    expect(find.byKey(dot), findsNothing);
    n = 1;
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(milliseconds: 50));
    expect(find.byKey(dot), findsOneWidget);
  });

  testWidgets('it opens the list, and the dot goes after the list', (t) async {
    var n = 2;
    await show(t, unseen: (_) async => n);
    expect(find.byKey(dot), findsOneWidget);
    await t.tap(find.byKey(bell));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(NotificationsInboxScreen), findsOneWidget);
    n = 0; // what looking at the list does
    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(dot), findsNothing);
  });

  testWidgets('a screen reader hears the bell and the count', (t) async {
    final h = t.ensureSemantics();
    await show(t, unseen: (_) async => 2);
    expect(find.bySemanticsLabel('Notifications (2)'), findsOneWidget);
    h.dispose();
  });

  testWidgets('leaving the screen stops the timer', (t) async {
    await show(t, every: const Duration(seconds: 1), unseen: (_) async => 0);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
    expect(t.takeException(), isNull);
  });
}
