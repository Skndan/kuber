import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/onboarding/presentation/widgets/wave_panel.dart';
import 'package:kuber/product/theme/material_theme.dart';

Future<void> _pump(
  WidgetTester tester, {
  required int stop,
  required ValueChanged<int> onChanged,
  VoidCallback? onChangeEnd,
  bool reduce = true,
  double height = 420,
}) async {
  tester.view.physicalSize = Size(360, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: MaterialTheme().light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(360, height),
          disableAnimations: reduce,
        ),
        child: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return WavePanel(
                stops: 6,
                stop: stop,
                onChanged: (value) {
                  onChanged(value);
                  setState(() => stop = value);
                },
                onChangeEnd: onChangeEnd ?? () {},
                semanticsValue: 'Stop $stop',
                top: const Text('Top half'),
                bottom: const Text('Bottom half'),
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows both halves and the handle', (tester) async {
    await _pump(tester, stop: 2, onChanged: (_) {});
    expect(find.text('Top half'), findsOneWidget);
    expect(find.text('Bottom half'), findsOneWidget);
    expect(find.byKey(WavePanel.handleKey), findsOneWidget);
  });

  testWidgets('dragging the handle up raises the stop', (tester) async {
    var stop = 1;
    await _pump(
      tester,
      stop: stop,
      onChanged: (value) => stop = value,
      reduce: false,
    );
    await tester.drag(find.byKey(WavePanel.handleKey), const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(stop, greaterThan(1));
  });

  testWidgets('dragging the handle down lowers the stop', (tester) async {
    var stop = 4;
    await _pump(
      tester,
      stop: stop,
      onChanged: (value) => stop = value,
      reduce: false,
    );
    await tester.drag(find.byKey(WavePanel.handleKey), const Offset(0, 180));
    await tester.pumpAndSettle();
    expect(stop, lessThan(4));
  });

  testWidgets('ending a drag reports the change', (tester) async {
    var ended = 0;
    await _pump(
      tester,
      stop: 2,
      onChanged: (_) {},
      onChangeEnd: () => ended++,
      reduce: false,
    );
    await tester.drag(find.byKey(WavePanel.handleKey), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(ended, 1);
  });

  testWidgets('the handle is a slider that can increase and decrease', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var stop = 2;
    await _pump(tester, stop: stop, onChanged: (value) => stop = value);
    final node = tester.getSemantics(find.byKey(WavePanel.handleKey));
    expect(node.flagsCollection.isSlider, isTrue);
    expect(node.value, 'Stop 2');

    node.owner!.performAction(node.id, SemanticsAction.increase);
    await tester.pump();
    expect(stop, 3);

    node.owner!.performAction(node.id, SemanticsAction.decrease);
    await tester.pump();
    expect(stop, 2);
    semantics.dispose();
  });

  testWidgets('the handle does not jump back while a drag settles', (
    tester,
  ) async {
    var stop = 1;
    await _pump(
      tester,
      stop: stop,
      onChanged: (value) => stop = value,
      reduce: false,
    );
    final startY = tester.getCenter(find.byKey(WavePanel.handleKey)).dy;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(WavePanel.handleKey)),
    );
    await gesture.moveBy(const Offset(0, -kDragSlopDefault));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -120));
    await tester.pump();
    final draggedY = tester.getCenter(find.byKey(WavePanel.handleKey)).dy;
    expect(draggedY, lessThan(startY - 40));

    await gesture.up();
    await tester.pump();
    final releasedY = tester.getCenter(find.byKey(WavePanel.handleKey)).dy;
    // A jump back toward the start is the jitter.
    expect(releasedY, lessThan(startY - 20));
    expect((releasedY - draggedY).abs(), lessThan(40));

    await tester.pumpAndSettle();
    final settledY = tester.getCenter(find.byKey(WavePanel.handleKey)).dy;
    expect(settledY, lessThan(startY - 20));
    expect(stop, greaterThan(1));
  });

  testWidgets('reduced motion still shows the chosen stop', (tester) async {
    await _pump(tester, stop: 5, onChanged: (_) {});
    expect(find.text('Top half'), findsOneWidget);
    expect(find.text('Bottom half'), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
  });
}
