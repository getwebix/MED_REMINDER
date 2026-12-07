import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/l10n/app_localizations.dart';
import 'package:med_remind_app/widgets/app_toggle_switch.dart';
import 'package:med_remind_app/widgets/custom_text_field.dart';
import 'package:med_remind_app/widgets/skeleton.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );

  testWidgets('the switch has a 48px touch area and a name', (tester) async {
    final handle = tester.ensureSemantics();
    var value = false;
    await pump(
      tester,
      AppToggleSwitch(
        value: value,
        onChanged: (v) => value = v,
        label: 'Dose reminders',
      ),
    );

    final box = tester.getRect(find.byType(AppToggleSwitch));
    expect(box.size, const Size(48, 48));
    // A touch above the pill still counts.
    await tester.tapAt(box.topCenter + const Offset(0, 3));
    expect(value, isTrue);
    expect(find.bySemanticsLabel('Dose reminders'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the password eye says what it does', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      CustomTextField(
        controller: controller,
        hint: 'Password',
        icon: Icons.lock,
        isPassword: true,
      ),
    );

    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('the bordered field grows with large text', (tester) async {
    final controller = TextEditingController(text: 'x');
    addTearDown(controller.dispose);
    await pump(
      tester,
      CustomTextField(
        controller: controller,
        hint: 'Name',
        icon: Icons.person,
        variant: FieldVariant.bordered,
      ),
      textScale: 3,
    );

    expect(tester.getSize(find.byType(TextField)).height, greaterThan(53));
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading rows are announced in the app language', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      const SkeletonList(count: 1),
      locale: const Locale('es'),
    );

    expect(find.bySemanticsLabel(RegExp('Cargando')), findsOneWidget);
    handle.dispose();
  });
}
