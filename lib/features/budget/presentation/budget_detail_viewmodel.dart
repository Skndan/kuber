import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';

class BudgetDetailViewModel extends BaseModel {
  BudgetDetailViewModel({required BudgetRepository budgets}) {
    updateSpent = bindCommand(
      Command1(
        (input) => guard(() async {
          final spent = Money.parse(input.spent);
          await budgets.setSpent(input.userBudgetId, spent);
          return spent;
        }),
      ),
    );
  }

  late final Command1<Money, ({String userBudgetId, String spent})> updateSpent;
}
