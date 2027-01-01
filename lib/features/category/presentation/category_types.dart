import 'package:kuber/product/db/schema/category.schema.dart';

/// Created by Balaji Malathi on 4/23/2025 at 15:07.
class CatType {
  int id;
  String name;
  String icon;
  CategoryType value;

  CatType({
    required this.id,
    required this.name,
    required this.value,
    required this.icon,
  });
}

List<CatType> typeList = [
  CatType(id: 1, name: "Income", value: CategoryType.credit, icon: "💰"),
  CatType(id: 2, name: "Expense", value: CategoryType.debit, icon: "💸"),
  CatType(id: 3, name: "Savings", value: CategoryType.savings, icon: "🏦"),
  CatType(
    id: 4,
    name: "Investment",
    value: CategoryType.investment,
    icon: "📈",
  ),
  CatType(id: 5, name: "Debt", value: CategoryType.debt, icon: "🧾"),
];
