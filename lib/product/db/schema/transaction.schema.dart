import 'package:isar/isar.dart';

import 'account.schema.dart';
import 'category.schema.dart';
import 'user.schema.dart';

part 'transaction.schema.g.dart';

/// Created by Balaji Malathi on 5/1/2025 at 12:21.
@Collection()
class Transaction {

  Id id = Isar.autoIncrement;

  @Index()
  final user = IsarLink<User>();

  double amount = 0;
  String? description;

  @Index()
  final account = IsarLink<Account>();

  @Index()
  final category = IsarLink<Category>();

  List<String> tagIds = [];
  String? paymentMode;
  String? bank;
  String? merchant;
  String? location;
  String source = 'manual';
  String transactionType = 'debit';
  bool isAiCategorized = false;

  bool isSynced = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userid': user.value!.id,
      'amount': amount,
      'bank': bank,
      'description': description,
      'is_ai_categorized': isAiCategorized,
      'location': location,
      'merchant': merchant,
      'payment_mode': paymentMode,
      'source': source,
      'tag_ids': tagIds.join(','),
      'categoryid': category.value?.id,
      'accountid': account.value!.id,
      'transaction_type': transactionType,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt?.millisecondsSinceEpoch,
    };
  }

  // Convert to JSON (which is basically a Map)
  Map<String, dynamic> toJson() {
    return toMap();
  }
}
