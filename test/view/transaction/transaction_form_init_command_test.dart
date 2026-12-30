import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/view/transaction/transaction.viewmodel.dart';

import '../../support/fixture.dart';

void main() {
  test('TransactionViewModel exposes initForm', () async {
    final f = await Fixture.create();
    final model = TransactionViewModel(applyToBudgets: f.applyToBudgets);
    expect(model.initForm.running, isFalse);
    model.dispose();
  });
}
