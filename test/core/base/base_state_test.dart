import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../support/probe_model.dart';

void main() {
  Widget host(ProbeModel model) => ChangeNotifierProvider<ProbeModel>.value(
    value: model,
    child: const ProbePage(),
  );

  testWidgets('notifyListeners rebuilds the page', (tester) async {
    final model = ProbeModel();
    addTearDown(model.dispose);
    await tester.pumpWidget(host(model));
    expect(find.text('count:0'), findsOneWidget);

    model.bump();
    await tester.pump();
    expect(find.text('count:1'), findsOneWidget);
  });

  testWidgets('unmount stops listening and leaves disposal to the owner', (
    tester,
  ) async {
    final model = ProbeModel();
    addTearDown(model.dispose);
    await tester.pumpWidget(host(model));

    await tester.pumpWidget(const SizedBox());
    model.bump();
    expect(model.disposeCount, 0);
    expect(tester.takeException(), isNull);
  });
}
