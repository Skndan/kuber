import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/budget/domain/budget_repository.dart';

class BudgetDetailViewModel extends BaseModel {
  BudgetDetailViewModel({required BudgetRepository budgets}) {
    updateSpent = bindCommand(
      Command1(
        (input) => guard(() async {
          final spent = double.parse(input.spent);
          await budgets.setSpent(input.userBudgetId, spent);
          return spent;
        }),
      ),
    );
  }

  late final Command1<double, ({int userBudgetId, String spent})> updateSpent;
}
