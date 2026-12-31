import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

class Account {
  String id = newId();
  String? name;
  String? accountNumber;
  Money balance = Money.zero;
  AccountType? accountType;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}

class AccountType {
  int? id;
  String? icon;
  String? name;
}
