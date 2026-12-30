import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/view/account/account.viewmodel.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';
import 'package:kuber/view/category/category.viewmodel.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/home/widget/card.viewmodel.dart';
import 'package:kuber/view/profile/profile.viewmodel.dart';
import 'package:kuber/view/questionaire/question.viewmodel.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProbeModel extends BaseModel {
  int disposeCount = 0;
  int readyCount = 0;

  void markReady() {
    readyCount++;
    notifyListeners();
  }

  @override
  void dispose() {
    disposeCount++;
    super.dispose();
  }
}

class ProbePage extends StatefulWidget {
  const ProbePage({super.key, required this.create});

  final ProbeModel Function() create;

  @override
  State<ProbePage> createState() => ProbePageState();
}

class ProbePageState extends BaseState<ProbePage, ProbeModel> {
  @override
  ProbeModel createModel() => widget.create();

  @override
  void initState() {
    super.initState();
    model.markReady();
  }

  @override
  Widget build(BuildContext context) {
    return Text('ready:${model.readyCount}', textDirection: TextDirection.ltr);
  }
}

class ModelHost<M extends BaseModel> extends StatefulWidget {
  const ModelHost({super.key, required this.create});

  final M Function() create;

  @override
  State<ModelHost<M>> createState() => _ModelHostState<M>();
}

class _ModelHostState<M extends BaseModel> extends BaseState<ModelHost<M>, M> {
  @override
  M createModel() => widget.create();

  @override
  Widget build(BuildContext context) => const SizedBox();
}

mixin DisposeCounter on BaseModel {
  int disposeCount = 0;

  @override
  void dispose() {
    disposeCount++;
    super.dispose();
  }
}

class CountingQuestionViewModel extends QuestionViewModel with DisposeCounter {}

class CountingProfileViewModel extends ProfileViewModel with DisposeCounter {}

class CountingHomeViewModel extends HomeViewModel with DisposeCounter {}

class CountingCategoryViewModel extends CategoryViewModel with DisposeCounter {}

class CountingSplashViewModel extends SplashViewModel with DisposeCounter {}

class CountingAccountViewModel extends AccountViewModel with DisposeCounter {}

class CountingTransactionViewModel extends TransactionViewModel
    with DisposeCounter {}

class CountingBudgetViewModel extends BudgetViewModel with DisposeCounter {}

class CountingCardViewModel extends CardViewModel with DisposeCounter {}

Future<void> expectDisposedOnce<M extends DisposeCounter>(
  WidgetTester tester,
  M Function() create,
) async {
  late M model;
  await tester.pumpWidget(
    ModelHost<M>(
      create: () {
        model = create();
        return model;
      },
    ),
  );
  expect(model.disposeCount, 0);

  await tester.pumpWidget(const SizedBox());
  expect(model.disposeCount, 1);
  expect(model.dispose, throwsFlutterError);
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
  });

  testWidgets('creates and initializes the model once', (tester) async {
    var created = 0;
    late ProbeModel model;
    await tester.pumpWidget(
      ProbePage(
        create: () {
          created++;
          model = ProbeModel();
          return model;
        },
      ),
    );

    expect(created, 1);
    expect(model.readyCount, 1);
    expect(find.text('ready:1'), findsOneWidget);
  });

  testWidgets('rebuild does not create or dispose another model', (
    tester,
  ) async {
    var created = 0;
    late ProbeModel model;
    await tester.pumpWidget(
      ProbePage(
        create: () {
          created++;
          model = ProbeModel();
          return model;
        },
      ),
    );

    await tester.pumpWidget(
      ProbePage(create: () => throw StateError('must not recreate')),
    );

    expect(created, 1);
    expect(model.disposeCount, 0);
  });

  testWidgets('notifyListeners rebuilds the page', (tester) async {
    late ProbeModel model;
    await tester.pumpWidget(
      ProbePage(
        create: () {
          model = ProbeModel();
          return model;
        },
      ),
    );

    model.markReady();
    await tester.pump();

    expect(find.text('ready:2'), findsOneWidget);
  });

  testWidgets('unmount disposes the model exactly once', (tester) async {
    late ProbeModel model;
    await tester.pumpWidget(
      ProbePage(
        create: () {
          model = ProbeModel();
          return model;
        },
      ),
    );

    await tester.pumpWidget(const SizedBox());

    expect(model.disposeCount, 1);
    expect(model.dispose, throwsFlutterError);
  });

  testWidgets('QuestionViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingQuestionViewModel.new);
  });

  testWidgets('ProfileViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingProfileViewModel.new);
  });

  testWidgets('HomeViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingHomeViewModel.new);
  });

  testWidgets('CategoryViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingCategoryViewModel.new);
  });

  testWidgets('SplashViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingSplashViewModel.new);
  });

  testWidgets('AccountViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingAccountViewModel.new);
  });

  testWidgets('TransactionViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingTransactionViewModel.new);
  });

  testWidgets('BudgetViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingBudgetViewModel.new);
  });

  testWidgets('CardViewModel is disposed exactly once', (tester) async {
    await expectDisposedOnce(tester, CountingCardViewModel.new);
  });
}
