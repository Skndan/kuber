import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
  });

  test('TransactionViewModel exposes initForm', () {
    final model = TransactionViewModel();
    expect(model.initForm.running, isFalse);
    model.dispose();
  });
}
