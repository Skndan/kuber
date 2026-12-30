import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

class UserBudget {
  String id = newId();
  Money planned = Money.zero;

  /// Calculated from transactions when budgets are loaded. Never stored.
  Money spent = Money.zero;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
