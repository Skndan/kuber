import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

import 'account.schema.dart';
import 'category.schema.dart';
import 'transaction_kind.dart';

class Transaction {
  String id = newId();
  String userId = '';
  Account? account;
  Account? toAccount;
  Category? category;
  Money amount = Money.zero;
  String? description;
  List<String> tagIds = [];
  String? paymentMode;
  String? bank;
  String? merchant;
  String? location;
  String source = 'manual';
  TransactionKind kind = TransactionKind.expense;
  bool isAiCategorized = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
