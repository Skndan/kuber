import 'package:kuber/product/db/schema/category.schema.dart';

/// How a transaction of [type] changes its account balance.
double balanceDelta(CategoryType? type, double amount) => switch (type) {
  null => 0,
  CategoryType.credit => amount,
  _ => -amount,
};
