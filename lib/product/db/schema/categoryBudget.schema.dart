import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';

class CategoryBudget {
  String id = newId();
  String categoryId = '';
  Money planned = Money.zero;

  /// Calculated from transactions when budgets are loaded. Never stored.
  Money spent = Money.zero;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
