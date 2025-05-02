import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/navigation/route_constant.dart';
import 'package:kuber/view/questionaire/question.model.dart';
import 'package:toastification/toastification.dart';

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
        OnboardingOption("Savings & MFs", "💰"),
        OnboardingOption("EMI & Loans", "🧾️"),
        OnboardingOption("Travel", "🚗️"),
        OnboardingOption("Bills & Utilities", "💡️"),
        OnboardingOption("Personal Care", "💅"),
        OnboardingOption("Entertainment", "🎬"),
        OnboardingOption("Healthcare", "🏥"),
        OnboardingOption("Learning", "🎓"),
        OnboardingOption("Pets", "🐶"),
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
    final persona = _getPersona(answers[0]!.first);
    final widgets = <String>{};
    final bottomNavs = <String>{"home"};
    final ctaMenus = <String>{};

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
      dashboardWidgets: widgets.toList(),
      bottomNavMenus: navsSorted.toList(),
      overflowMenus: ctaMenus.toList(), // optional: for dashboard CTAs
    );
  }

  String _getPersona(String role) {
    switch (role) {
      case 'Student':
        return "Smart Student";
      case 'Salaried':
        return "Working Professional";
      case 'Freelancer':
        return "Agile Earner";
      case 'Business Owner':
        return "Growth Hustler";
      case 'Homemaker':
        return "Home CFO";
      case 'Retired':
        return "Relaxed Spender";
      default:
        return "Mindful User";
    }
  }

  Future submit(DashboardConfig config) async {

    var user = await db.user.get(uid);

    if(user == null) {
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

    // Save and proceed
    await db.isar.writeTxn(() async {
      await db.user.put(user);
    });

    routerService.pushAndClear(Routes.home);
  }
}
