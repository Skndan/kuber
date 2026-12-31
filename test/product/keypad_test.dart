import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/theme/material_theme.dart';

Widget _app(Widget child) {
  return MaterialApp(
    theme: MaterialTheme().light(),
    home: Scaffold(body: KeypadHost(child: child)),
  );
}

void main() {
  testWidgets('tapping a number field opens the keypad and hides the system keyboard', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        KeypadField(
          mode: KeypadMode.money,
          controller: controller,
          formatters: [MoneyInputFormatter()],
        ),
      ),
    );

    expect(find.byType(Keypad), findsNothing);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byType(Keypad), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).keyboardType,
      TextInputType.none,
    );
  });

  testWidgets('money keys type, limit decimals, delete and clear', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        KeypadField(
          mode: KeypadMode.money,
          controller: controller,
          formatters: [MoneyInputFormatter()],
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('.'));
    await tester.tap(find.text('5'));
    await tester.tap(find.text('0'));
    await tester.tap(find.text('9'));
    await tester.pump();
    expect(controller.text, '12.50');

    await tester.tap(find.bySemanticsLabel('Delete'));
    await tester.pump();
    expect(controller.text, '12.5');

    await tester.longPress(find.bySemanticsLabel('Delete'));
    await tester.pump();
    expect(controller.text, isEmpty);
  });

  testWidgets('signed money can start with a minus', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        KeypadField(
          mode: KeypadMode.signedMoney,
          controller: controller,
          formatters: [MoneyInputFormatter(allowNegative: true)],
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('-'));
    await tester.tap(find.text('4'));
    await tester.tap(find.text('0'));
    await tester.pump();
    expect(controller.text, '-40');
  });

  testWidgets('digits mode has no decimal key', (tester) async {
    await tester.pumpWidget(
      _app(const KeypadField(mode: KeypadMode.digits)),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('.'), findsNothing);
    expect(find.text('-'), findsNothing);
  });

  testWidgets('Done and Back close the keypad', (tester) async {
    await tester.pumpWidget(
      _app(const KeypadField(mode: KeypadMode.money)),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byType(Keypad), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(Keypad), findsNothing);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    final popped = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(popped, isTrue);
    expect(find.byType(Keypad), findsNothing);
  });
}
