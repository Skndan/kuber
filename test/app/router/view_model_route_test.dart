import 'package:kuber/core/base/base_state.dart';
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
        viewModelRoute<ProbeModel>(
          path: '/load',
          create: (_) => ProbeModel(),
          builder: (_, _) => const _LoadingPage(),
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

  testWidgets('a page can start a command in initState', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/load');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('loaded'), findsOneWidget);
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

class _LoadingPage extends StatefulWidget {
  const _LoadingPage();

  @override
  State<_LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends BaseState<_LoadingPage, ProbeModel> {
  @override
  void initState() {
    super.initState();
    model.load.execute();
  }

  @override
  Widget build(BuildContext context) =>
      Text(model.load.completed ? 'loaded' : 'loading');
}
