import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/home/presentation/widgets/in_out_card.dart';
import 'package:kuber/product/theme/material_theme.dart';

import '../../support/fake_web_view.dart';

List<MonthFlow> _months(List<(int, int)> flows) => [
  for (final (i, (income, spent)) in flows.indexed)
    (
      start: DateTime(2026, 8 + i),
      income: Money.rupees(income),
      spent: Money.rupees(spent),
    ),
];

void main() {
  late FakeWebViewPlatform webView;

  setUp(() {
    InAppWebViewPlatform.instance = webView = FakeWebViewPlatform();
    rootBundle.clear();
  });

  Future<void> open(WidgetTester tester, List<MonthFlow> months) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: MaterialTheme().light(),
        home: Scaffold(body: InOutCard(months: months)),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  testWidgets('charts income and spending for each month', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(
      tester,
      _months([(0, 0), (40, 30), (40, 45), (40, 20), (40, 35), (1200, 500)]),
    );

    final points = webView.lastData['data'] as List;
    expect([for (final p in points) p['income']], [0, 40, 40, 40, 40, 1200]);
    expect([for (final p in points) p['spent']], [0, 30, 45, 20, 35, 500]);
    expect(points.last['category'], 'January');
    expect(find.text('💚 ₹700 left after spending'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('January, ₹1,200 in, ₹500 out')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('a month with no income yet is not shown as overspent', (
    tester,
  ) async {
    await open(
      tester,
      _months([(0, 0), (0, 0), (0, 0), (0, 0), (40, 35), (0, 5)]),
    );
    expect(find.text('No income added yet this month'), findsOneWidget);
    expect(find.textContaining('more out than in'), findsNothing);
  });
}
