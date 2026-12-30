import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/view/budget/budget.viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
  });

  test('BudgetViewModel exposes loadBudgets', () {
    final model = BudgetViewModel();
    expect(model.loadBudgets.running, isFalse);
    model.dispose();
  });
}
