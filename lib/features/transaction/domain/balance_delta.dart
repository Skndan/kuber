import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

/// How a transaction of [type] changes its account balance.
Money balanceDelta(CategoryType? type, Money amount) => switch (type) {
  null => Money.zero,
  CategoryType.credit => amount,
  _ => -amount,
};
