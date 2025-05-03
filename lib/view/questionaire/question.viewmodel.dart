import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/view/questionaire/question.model.dart';
import 'package:kuber/view/questionaire/yay.view.dart';
import 'package:toastification/toastification.dart';

import '../../product/db/schema/category.schema.dart';

/// Created by Balaji Malathi on 4/19/2025 at 18:21.
class QuestionViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization

  final List<OnboardingQuestion> questions = [
    OnboardingQuestion(
      index: 0,
      question: "What best describes you?",
      options: [
        OnboardingOption("Student", "🎓"),
        OnboardingOption("Salaried", "💼"),
        OnboardingOption("Freelancer", "✍️"),
        OnboardingOption("Business Owner", "🏢"),
        OnboardingOption("Homemaker", "🏠"),
        OnboardingOption("Retired", "🎂"),
      ],
    ),
    OnboardingQuestion(
      index: 1,
      question: "What are your main financial goals?",
      options: [
        OnboardingOption("Track spending", "📊"),
        OnboardingOption("Save goals", "🐷"),
        OnboardingOption("Monthly budgeting", "📅"),
        OnboardingOption("Cut expenses", "✂️"),
        OnboardingOption("Family track", "👨‍👩‍👧‍👦"),
      ],
      isMultiSelect: true,
    ),
    OnboardingQuestion(
      index: 2,
      question: "How often do you make UPI payments?",
      options: [
        OnboardingOption("Rarely", "💤"),
        OnboardingOption("Frequently", "⚡"),
        OnboardingOption("Sometimes", "🔁"),
      ],
    ),
    OnboardingQuestion(
      index: 3,
      question: "What spending categories do you usually care about?",
      options: [
        OnboardingOption("Food & Dining", "🍽️"),
        OnboardingOption("Groceries", "🛒"),
        OnboardingOption("Vegetables", "🥕"),

        OnboardingOption("Savings & MFs", "📈"),
        OnboardingOption("EMI & Loans", "🧾️"),
        OnboardingOption("Insurance", "📉"),

        OnboardingOption("Travel", "🚗️"),
        OnboardingOption("Bills & Utilities", "💡️"),
        OnboardingOption("Personal Care", "💅"),

        OnboardingOption("Entertainment", "🎬"),
        OnboardingOption("Healthcare", "🏥"),
        OnboardingOption("Learning", "🎓"),

        OnboardingOption("Pets", "🐶"),
        OnboardingOption("Sports", "🏀"),
        OnboardingOption("Others", "🧩"),
      ],
      isMultiSelect: true,
    ),
    OnboardingQuestion(
      index: 4,
      question: "Do you want to receive daily reminders to log expenses?",
      options: [OnboardingOption("No", "❌"), OnboardingOption("Yes", "✅")],
    ),
  ];

  int currentStep = 0, uid = 0;

  final Map<int, List<String>> selectedAnswers = {};

  //endregion

  @override
  void init() {
    uid = int.parse(localManager.getString(Pref.uid));
  }

  void toggleOption(int stepIndex, String option) {
    final question = questions[stepIndex];
    final selected = selectedAnswers[stepIndex] ?? [];

    if (question.isMultiSelect) {
      if (selected.contains(option)) {
        selected.remove(option);
      } else {
        selected.add(option);
      }
      selectedAnswers[stepIndex] = selected;
    } else {
      selectedAnswers[stepIndex] = [option];
    }

    notifyListeners();
  }

  DashboardConfig configureDashboard(Map<int, List<String>> answers) {
    print(answers);

    final persona = answers[0]!.first;
    final widgets = <String>{};
    final bottomNavs = <String>{"home"};
    final ctaMenus = <String>{};
    final category = answers[3];

    // Widgets - Always
    widgets.addAll([
      'dailySpend',
      'monthlySpend',
      'categoryBreakdown',
      'personaCard',
      'quickAdd',
    ]);

    // Conditional Widgets
    if (answers[4]!.first == 'Yes') {
      widgets.add('reminderCard');
      bottomNavs.add('notifications');
    }
    if (answers[1]!.contains('Save goals')) {
      widgets.add('goalProgress');
      bottomNavs.add('goals');
    }
    if (answers[1]!.contains('Track spending') ||
        answers[0]!.first == 'Freelancer') {
      widgets.add('weeklyReport');
      bottomNavs.add('insights');
    }
    if (answers[1]!.contains('Cut expenses')) {
      widgets.add('smartTips');
    }
    if (answers[1]!.contains('Family track')) {
      widgets.add('sharedExpenses');
      bottomNavs.add('family');
    }
    if (answers[1]!.contains('Monthly budgeting') ||
        ['Student', 'Freelancer'].contains(answers[0]!.first)) {
      widgets.add('milestoneTrack');
      bottomNavs.add('budgeting');
    }
    if (answers[2]!.first == 'Frequently') {
      widgets.add('upiTrends');
    }
    if (answers[0]!.first != 'Business Owner') {
      widgets.add('categorySuggest');
    }
    if (['Business Owner', 'Freelancer'].contains(answers[0]!.first)) {
      widgets.add('fileImports');
    }

    // Ensure only 5 nav items max (including 'home')
    final prioritizedOrder = [
      'home',
      'goals',
      'budgeting',
      'family',
      'insights',
      'notifications',
      'transactions',
    ];

    final navsSorted = <String>{'home'};
    for (final item in prioritizedOrder) {
      if (bottomNavs.contains(item) && navsSorted.length < 5) {
        navsSorted.add(item);
      } else if (bottomNavs.contains(item)) {
        ctaMenus.add(item); // overflow to CTA
      }
    }

    return DashboardConfig(
      persona: persona,
      category: category,
      dashboardWidgets: widgets.toList(),
      bottomNavMenus: navsSorted.toList(),
      overflowMenus: ctaMenus.toList(), // optional: for dashboard CTAs
    );
  }

  Future submit(DashboardConfig config) async {
    var user = await db.user.get(uid);

    if (user == null) {
      toastification.show(
        style: ToastificationStyle.simple,
        title: const Text("❌ Something wrong with your account"),
        autoCloseDuration: const Duration(seconds: 3),
      );
      return;
    }

    user.personaType = config.persona;
    user.dashboardWidgets = config.dashboardWidgets;
    user.bottomNavMenus = config.bottomNavMenus;
    user.overflowMenus = config.overflowMenus;

    localManager.setBool(Pref.isLoggedIn, true);

    // Save and proceed
    await db.isar.writeTxn(() async {
      await db.user.put(user);
    });

    var categories = getInitialCategories(config.category ?? []);
    var categories2 = getPersonaBasedCategories(config.persona);

    categories.addAll(categories2);

    await db.isar.writeTxn(() async {
      for (var category in categories) {
        category.user.value = user;
        await db.category.put(category);
        await category.user.save();
      }
    });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => YayView(persona: config.persona)),
    );
  }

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

  List<Category> getPersonaBasedCategories(String persona) {
    final Map<String, List<Category>> categoryMap = {
      "Student": [
        Category()
          ..name = "Stationery"
          ..icon = "✏️"
          ..type = CategoryType.debit
          ..color = 4289921622,
        Category()
          ..name = "Tuition Fees"
          ..icon = "🎓"
          ..type = CategoryType.debit
          ..color = 4287406187,
        Category()
          ..name = "Pocket Money"
          ..icon = "💰"
          ..type = CategoryType.credit
          ..color = 4294957806,
        Category()
          ..name = "Scholarship"
          ..icon = "📜"
          ..type = CategoryType.credit
          ..color = 4289958650,
      ],
      "Salaried": [
        Category()
          ..name = "Salary"
          ..icon = "💼"
          ..type = CategoryType.credit
          ..color = 4289686120,
        Category()
          ..name = "PF Contribution"
          ..icon = "🏦"
          ..type = CategoryType.savings
          ..color = 4289440684,
        Category()
          ..name = "Tax Deduction"
          ..icon = "🧾"
          ..type = CategoryType.debit
          ..color = 4288585375,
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
          ..name = "Business Expense"
          ..icon = "🏢"
          ..type = CategoryType.debit
          ..color = 4292072403,
        Category()
          ..name = "Investments"
          ..icon = "💸"
          ..type = CategoryType.savings
          ..color = 4289686120,
        Category()
          ..name = "Employee Salary"
          ..icon = "👥"
          ..type = CategoryType.debit
          ..color = 4288335153,
      ],
      "Homemaker": [
        Category()
          ..name = "Household Needs"
          ..icon = "🧼"
          ..type = CategoryType.debit
          ..color = 4289792383,
        Category()
          ..name = "Kids Education"
          ..icon = "📚"
          ..type = CategoryType.debit
          ..color = 4287406187,
        Category()
          ..name = "Gifts"
          ..icon = "🎁"
          ..type = CategoryType.debit
          ..color = 4293114367,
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
          ..name = "Charity"
          ..icon = "🤝"
          ..type = CategoryType.debit
          ..color = 4289440684,
        Category()
          ..name = "Fixed Deposit"
          ..icon = "🏦"
          ..type = CategoryType.savings
          ..color = 4289921622,
      ],
    };

    return categoryMap[persona] ?? [];
  }
}
