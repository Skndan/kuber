import 'package:isar/isar.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

import 'category.schema.dart';
import 'transaction.schema.dart';

part 'account.schema.g.dart';

/// Created by Balaji Malathi on 5/1/2025 at 12:20.
@Collection()
class Account {

  Id id = Isar.autoIncrement;

  @Index()
  final user = IsarLink<User>();

  String? name;
  String? accountNumber;
  double? balance;

  AccountType? accountType;

  bool isSynced = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;

  @Backlink(to: 'account')
  final transactions = IsarLinks<Transaction>();

  @Enumerated(EnumType.name)
  CategoryType? type;

  // Convert to Map
    Map<String, dynamic> toMap() {
      return {
        'id': id,
        'userid': user.value?.id,
        'name': name,
        'account_number': accountNumber,
        'balance': balance,
        'account_type': accountType,
        'type': type,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt?.millisecondsSinceEpoch,
      };
    }

  // Convert to JSON (which is basically a Map)
  Map<String, dynamic> toJson() {
    return toMap(); // JSON is essentially a Map, so we can use toMap here
  }
}


@embedded
class AccountType {
  int? id;
  String? icon;
  String? name;
}
