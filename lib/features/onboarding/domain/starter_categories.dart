import 'package:kuber/product/db/schema/category.schema.dart';

List<Category> getInitialCategories(List<String> selectedCategories) {
  final Map<String, List<Category>> categoryMap = {
    "Food & Dining": [
      Category()
        ..name = "Dining Out"
        ..icon = "🍽️"
        ..type = CategoryType.debit
        ..color = 4294198070,
      Category()
        ..name = "Coffee & Snacks"
        ..icon = "☕"
        ..type = CategoryType.debit
        ..color = 4289686120,
      Category()
        ..name = "Takeaways"
        ..icon = "🍕"
        ..type = CategoryType.debit
        ..color = 4294924067,
    ],
    "Groceries": [
      Category()
        ..name = "Groceries"
        ..icon = "🛒"
        ..type = CategoryType.debit
        ..color = 4289987364,
      Category()
        ..name = "Fruits"
        ..icon = "🍎"
        ..type = CategoryType.debit
        ..color = 4291741111,
      Category()
        ..name = "Dairy"
        ..icon = "🥛"
        ..type = CategoryType.debit
        ..color = 4289921622,
    ],
    "Vegetables": [
      Category()
        ..name = "Vegetables"
        ..icon = "🥕"
        ..type = CategoryType.debit
        ..color = 4294961979,
      Category()
        ..name = "Organic Greens"
        ..icon = "🌿"
        ..type = CategoryType.debit
        ..color = 4289440684,
    ],
    "Savings & MFs": [
      Category()
        ..name = "Mutual Funds"
        ..icon = "📈"
        ..type = CategoryType.savings
        ..color = 4289440684,
      Category()
        ..name = "Savings"
        ..icon = "🏦"
        ..type = CategoryType.savings
        ..color = 4289958650,
    ],
    "EMI & Loans": [
      Category()
        ..name = "Home Loan EMI"
        ..icon = "🏠"
        ..type = CategoryType.debit
        ..color = 4288335153,
      Category()
        ..name = "Personal Loan"
        ..icon = "🧾️"
        ..type = CategoryType.debit
        ..color = 4287406187,
    ],
    "Insurance": [
      Category()
        ..name = "Health Insurance"
        ..icon = "🏥"
        ..type = CategoryType.savings
        ..color = 4294198070,
      Category()
        ..name = "Vehicle Insurance"
        ..icon = "🚗️"
        ..type = CategoryType.savings
        ..color = 4289904175,
    ],
    "Travel": [
      Category()
        ..name = "Fuel"
        ..icon = "⛽"
        ..type = CategoryType.debit
        ..color = 4294959142,
      Category()
        ..name = "Public Transport"
        ..icon = "🚌"
        ..type = CategoryType.debit
        ..color = 4289440684,
      Category()
        ..name = "Flights"
        ..icon = "✈️"
        ..type = CategoryType.debit
        ..color = 4289921622,
    ],
    "Bills & Utilities": [
      Category()
        ..name = "Electricity"
        ..icon = "💡"
        ..type = CategoryType.debit
        ..color = 4294963446,
      Category()
        ..name = "Internet"
        ..icon = "📱"
        ..type = CategoryType.debit
        ..color = 4289958650,
      Category()
        ..name = "Water Bill"
        ..icon = "💧"
        ..type = CategoryType.debit
        ..color = 4289792383,
    ],
    "Personal Care": [
      Category()
        ..name = "Salon"
        ..icon = "💅"
        ..type = CategoryType.debit
        ..color = 4291290866,
      Category()
        ..name = "Skin Care"
        ..icon = "🧴"
        ..type = CategoryType.debit
        ..color = 4289686120,
    ],
    "Entertainment": [
      Category()
        ..name = "Movies"
        ..icon = "🎬"
        ..type = CategoryType.debit
        ..color = 4289921622,
      Category()
        ..name = "Gaming"
        ..icon = "🎮"
        ..type = CategoryType.debit
        ..color = 4288335153,
      Category()
        ..name = "Parties"
        ..icon = "🎉"
        ..type = CategoryType.debit
        ..color = 4294936741,
    ],
    "Healthcare": [
      Category()
        ..name = "Doctor Visits"
        ..icon = "🏥"
        ..type = CategoryType.debit
        ..color = 4294198070,
      Category()
        ..name = "Medicine"
        ..icon = "💊"
        ..type = CategoryType.debit
        ..color = 4289914049,
      Category()
        ..name = "Yoga & Fitness"
        ..icon = "🧘"
        ..type = CategoryType.debit
        ..color = 4289987364,
    ],
    "Learning": [
      Category()
        ..name = "Online Courses"
        ..icon = "🎓"
        ..type = CategoryType.debit
        ..color = 4287406187,
      Category()
        ..name = "Books"
        ..icon = "📚"
        ..type = CategoryType.debit
        ..color = 4288585375,
    ],
    "Pets": [
      Category()
        ..name = "Pet Food"
        ..icon = "🐶"
        ..type = CategoryType.debit
        ..color = 4289440684,
      Category()
        ..name = "Vet Visits"
        ..icon = "🏥"
        ..type = CategoryType.debit
        ..color = 4294198070,
    ],
    "Sports": [
      Category()
        ..name = "Sports Gear"
        ..icon = "🏀"
        ..type = CategoryType.debit
        ..color = 4294959142,
      Category()
        ..name = "Gym Membership"
        ..icon = "🏋️"
        ..type = CategoryType.debit
        ..color = 4289987364,
    ],
    "Others": [
      Category()
        ..name = "Clothing"
        ..icon = "👗"
        ..type = CategoryType.debit
        ..color = 4289686120,
      Category()
        ..name = "Gifts"
        ..icon = "🎁"
        ..type = CategoryType.debit
        ..color = 4293114367,
      Category()
        ..name = "Miscellaneous"
        ..icon = "🧩"
        ..type = CategoryType.debit
        ..color = 4292072403,
    ],
  };

  return selectedCategories
      .where((key) => categoryMap.containsKey(key))
      .expand((key) => categoryMap[key]!)
      .toList();
}

/// Names of the spending categories that the quiz answer [area] covers.
Set<String> spendCategoriesIn(String area) => {
  for (final category in getInitialCategories([area]))
    if (category.type == CategoryType.debit ||
        category.type == CategoryType.debt)
      category.name,
};

const defaultAreas = [
  'Food & Dining',
  'Groceries',
  'Travel',
  'Bills & Utilities',
  'Others',
];

/// Starter categories for [areas], plus persona extras. Duplicate names drop.
List<Category> starterCategoriesFor(Set<String> areas, String? persona) {
  final selected = areas.isEmpty ? defaultAreas : areas.toList();
  final seen = <String>{};
  return [
    for (final category in [
      ...getInitialCategories(selected),
      ...getPersonaBasedCategories(persona ?? ''),
    ])
      if (seen.add(category.name)) category,
  ];
}

List<Category> getPersonaBasedCategories(String persona) {
  final Map<String, List<Category>> categoryMap = {
    "Student": [
      Category()
        ..name = "Stationery"
        ..icon = "✏️"
        ..type = CategoryType.debit
        ..color = 4289921622,
      Category()
        ..name = "Pocket Money"
        ..icon = "💰"
        ..type = CategoryType.credit
        ..color = 4294957806,
    ],
    "Salaried": [
      Category()
        ..name = "Salary"
        ..icon = "💼"
        ..type = CategoryType.credit
        ..color = 4289686120,
    ],
    "Freelancer": [
      Category()
        ..name = "Client Payment"
        ..icon = "✍️"
        ..type = CategoryType.credit
        ..color = 4291290866,
      Category()
        ..name = "Tool Subscriptions"
        ..icon = "🛠️"
        ..type = CategoryType.debit
        ..color = 4294924067,
      Category()
        ..name = "Self-Tax"
        ..icon = "📄"
        ..type = CategoryType.debit
        ..color = 4287406187,
    ],
    "Business Owner": [
      Category()
        ..name = "Revenue"
        ..icon = "📈"
        ..type = CategoryType.credit
        ..color = 4289987364,
      Category()
        ..name = "Investments"
        ..icon = "💸"
        ..type = CategoryType.savings
        ..color = 4289686120,
    ],
    "Homemaker": [
      Category()
        ..name = "Emergency Fund"
        ..icon = "🚨"
        ..type = CategoryType.savings
        ..color = 4294198070,
    ],
    "Retired": [
      Category()
        ..name = "Pension"
        ..icon = "🎂"
        ..type = CategoryType.credit
        ..color = 4289958650,
      Category()
        ..name = "Medical Bills"
        ..icon = "🏥"
        ..type = CategoryType.debit
        ..color = 4294198070,
      Category()
        ..name = "Fixed Deposit"
        ..icon = "🏦"
        ..type = CategoryType.savings
        ..color = 4289921622,
    ],
  };

  return categoryMap[persona] ?? [];
}
