import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/charts/presentation/charts_view.dart';

import '../../support/fake_web_view.dart';

void main() {
  late FakeWebViewPlatform webView;

  setUp(() {
    InAppWebViewPlatform.instance = webView = FakeWebViewPlatform();
    // A cached load belongs to the previous test's fake clock and never ends.
    rootBundle.clear();
  });

  /// Chart HTML is large enough for the bundle to decode it in an isolate.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ChartsView()));
    await settle(tester);
  }

  testWidgets('the page opens with its data already in the HTML', (
    tester,
  ) async {
    await open(tester);

    expect(webView.pages, hasLength(1));
    expect(webView.pages.single, contains('<title>Area Chart</title>'));
    expect(
      webView.pages.single,
      contains('<head><script>window.__chartBridgeEarlyPayloads=[{'),
    );
    expect(webView.lastData['title'], 'Income');
  });

  testWidgets('picking a variant updates the open chart', (tester) async {
    await open(tester);
    await tester.tap(find.text('Expanded'));
    await settle(tester);

    expect(webView.pages, hasLength(1), reason: 'the WebView is reused');
    expect(webView.lastData['stack'], 'expanded');
    expect(webView.lastData['series'], hasLength(2));
  });

  testWidgets('shuffle sends new amounts', (tester) async {
    await open(tester);
    final before = webView.lastData['data'];
    await tester.tap(find.byTooltip('New sample data'));
    await settle(tester);

    expect(webView.pages, hasLength(1));
    expect(webView.lastData['data'], isNot(before));
  });

  testWidgets('a variant from another renderer loads its own page', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Interactive'));
    await settle(tester);

    expect(webView.pages, hasLength(2));
    expect(webView.lastData['timeRanges'], isNotEmpty);
  });

  testWidgets('each tab opens its own renderer', (tester) async {
    await open(tester);
    await tester.tap(find.text('Pie'));
    await settle(tester);

    expect(webView.pages.last, contains('<title>Pie Chart</title>'));
    expect(webView.lastData['segments'], hasLength(5));
  });
}
