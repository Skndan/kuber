import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/view_model_route.dart';

import '../../support/probe_model.dart';

void main() {
  late List<ProbeModel> created;
  late GoRouter router;

  setUp(() {
    created = [];
    router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('root')),
        viewModelRoute<ProbeModel>(
          path: '/probe',
          create: (_) {
            final model = ProbeModel();
            created.add(model);
            return model;
          },
          builder: (_, _) => const ProbePage(),
        ),
      ],
    );
  });

  tearDown(() => router.dispose());

  Future<void> open(WidgetTester tester) async {
    router.push('/probe');
    await tester.pumpAndSettle();
  }

  testWidgets('creates the model once across rebuilds', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await open(tester);

    created.single.bump();
    router.refresh();
    await tester.pumpAndSettle();

    expect(created, hasLength(1));
    expect(find.text('count:1'), findsOneWidget);
  });

  testWidgets('disposes the model once when popped', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await open(tester);
    expect(created.single.disposeCount, 0);

    router.pop();
    await tester.pumpAndSettle();
    expect(created.single.disposeCount, 1);
  });

  testWidgets('two pushes of the same route get separate models', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await open(tester);
    await open(tester);

    expect(created, hasLength(2));
    expect(identical(created[0], created[1]), isFalse);
  });
}
