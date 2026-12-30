import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

class Budget {
  String id = newId();
  String title = '';
  Money planned = Money.zero;
  String period = 'monthly';
  int alert = 50;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
