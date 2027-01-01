import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/home/presentation/widgets/period_toggle.dart';

void main() {
  Future<List<String>> tapWith(
    WidgetTester tester,
    List<String> options,
  ) async {
    final picked = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: PeriodToggle(
          options: options,
          current: 'monthly',
          onChanged: picked.add,
        ),
      ),
    );
    await tester.tap(find.text('Monthly'), warnIfMissed: false);
    return picked;
  }

  testWidgets('one budget leaves nothing to switch to', (tester) async {
    expect(await tapWith(tester, ['monthly']), isEmpty);
  });

  testWidgets('a tap moves to the next budget', (tester) async {
    expect(await tapWith(tester, ['monthly', 'weekly']), ['weekly']);
  });
}
