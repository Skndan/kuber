import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/presentation/widgets/week_card.dart';
import 'package:kuber/product/theme/material_theme.dart';

import '../../support/fake_web_view.dart';

void main() {
  testWidgets('draws seven days and colors only the biggest', (tester) async {
    final webView = FakeWebViewPlatform();
    InAppWebViewPlatform.instance = webView;
    rootBundle.clear();
    final semantics = tester.ensureSemantics();
    const spent = [120, 0, 640, 80, 1250, 300, 90];

    await tester.pumpWidget(
      MaterialApp(
        theme: MaterialTheme().light(),
        home: Scaffold(
          body: WeekCard(
            days: [
              for (final (i, rupees) in spent.indexed)
                // 21 December 2026 is a Monday.
                (day: DateTime(2026, 12, 21 + i), amount: Money.rupees(rupees)),
            ],
          ),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }

    final points = webView.lastData['data'] as List;
    expect([for (final p in points) p['spent']], spent);
    expect(points.first['category'], 'Monday');
    expect(
      [for (final p in points) if (p['fill'] != null) p['category']],
      ['Friday'],
    );
    expect(
      find.bySemanticsLabel(RegExp('Monday, ₹120. Tuesday, ₹0. .*Friday, ₹1,250')),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
