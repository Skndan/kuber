import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/features/home/domain/get_budget_summary_use_case.dart';
import 'package:kuber/features/home/presentation/home_view.dart';
import 'package:kuber/features/home/presentation/home_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import '../../support/fake_auth.dart';
import '../../support/fixture.dart';

void main() {
  testWidgets('home loads the budget card without errors', (tester) async {
    tester.view.physicalSize = const Size(2400, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final f = (await tester.runAsync(Fixture.create))!;
    await tester.runAsync(f.addBudget);
    final model = HomeViewModel(
      auth: FakeAuthRepository(),
      accounts: f.accounts,
      budgets: f.budgets,
      transactions: f.transactions,
      users: f.users,
      session: f.session,
      getBudgetSummary: GetBudgetSummaryUseCase(
        activeBudgets: f.activeBudgets,
        transactions: f.transactions,
        session: f.session,
      ),
    );
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ToastificationWrapper(
        child: MaterialApp(
          home: ChangeNotifierProvider.value(
            value: model,
            child: HomeView(onTap: () {}),
          ),
        ),
      ),
    );
    for (var i = 0; i < 20 && !model.loadSummary.completed; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    // The summary can finish loading during the first frame.
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Your Budget'), findsOneWidget);
    expect(model.summary, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
