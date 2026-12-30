import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/features/transaction/domain/delete_transaction_use_case.dart';

class TransactionDetailViewModel extends BaseModel {
  TransactionDetailViewModel({
    required DeleteTransactionUseCase deleteTransaction,
  }) {
    delete = bindCommand(Command1((id) => guard(() => deleteTransaction(id))));
  }

  late final Command1<void, String> delete;
}
