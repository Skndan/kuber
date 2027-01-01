import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/app/refresh_on_resume.dart';
import 'package:kuber/features/account/data/drift_account_repository.dart';
import 'package:kuber/features/budget/presentation/budget_viewmodel.dart';
import 'package:kuber/features/session/data/drift_user_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

import '../support/fixture.dart';

void main() {
  test('streams show rows another connection wrote, once refreshed', () async {
    final dir = await Directory.systemTemp.createTemp('kuber_db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/kuber.sqlite');
    final app = AppDatabase.file(file);
    addTearDown(app.close);
    final userId = await DriftUserRepository(app).save(User());

    final seen = <int>[];
    final subscription = DriftAccountRepository(
      app,
    ).watchAll(userId).listen((rows) => seen.add(rows.length));
    addTearDown(subscription.cancel);
    await pumpEventQueue(times: 200);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final widgetSide = AppDatabase.file(file);
    await DriftAccountRepository(
      widgetSide,
    ).save(Account()..name = 'Cash', userId: userId);
    await widgetSide.close();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(seen.last, 0, reason: 'the open app is not told about the write');

    app.refreshStreams();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(seen.last, 1);
  });

  testWidgets('refreshes on resume and when the widget saves', (tester) async {
    var refreshes = 0;
    var hides = 0;
    await tester.pumpWidget(
      RefreshOnResume(
        onRefresh: () => refreshes++,
        onHide: () => hides++,
        child: const SizedBox(),
      ),
    );

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(refreshes, 1);
    expect(hides, 1);

    await tester.runAsync(() async {
      notifyAppOfWidgetSave();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    expect(refreshes, 2);

    await tester.pumpWidget(const SizedBox());
    expect(IsolateNameServer.lookupPortByName(widgetSavePort), isNull);
  });

  test('the budget tab follows new transactions', () async {
    final f = await Fixture.create();
    final food = await f.addCategory(name: 'Food');
    final cash = await f.addAccount();
    await f.addBudget(tracked: [food]);
    final model = BudgetViewModel(
      activeBudgets: f.activeBudgets,
      categories: f.categories,
      session: f.session,
      saveBudget: f.saveBudget,
      saveCategories: f.saveCategories,
      transactions: f.transactions,
    );
    addTearDown(model.dispose);
    await model.loadBudgets.execute(null);
    await pumpEventQueue();
    expect(model.budgetList.single.userBudget.spent, rs(0));

    await f.createTransactions([
      TransactionDraft(
        accountId: cash.id,
        categoryId: food.id,
        amount: rs(15),
        createdAt: DateTime.now(),
      ),
    ]);
    await pumpEventQueue(times: 100);
    expect(model.budgetList.single.userBudget.spent, rs(15));
  });
}
