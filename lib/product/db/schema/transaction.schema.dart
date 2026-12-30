import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

import 'account.schema.dart';
import 'category.schema.dart';

class Transaction {
  String id = newId();
  String userId = '';
  Account? account;
  Category? category;
  Money amount = Money.zero;
  String? description;
  List<String> tagIds = [];
  String? paymentMode;
  String? bank;
  String? merchant;
  String? location;
  String source = 'manual';
  String transactionType = 'debit';
  bool isAiCategorized = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
