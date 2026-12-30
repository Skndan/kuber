import 'package:kuber/features/onboarding/domain/question_model.dart';

DashboardConfig configureDashboard(Map<int, List<String>> answers) {
  final persona = answers[0]!.first;
  final widgets = <String>{};
  final bottomNavs = <String>{"home"};
  final ctaMenus = <String>{};
  final category = answers[2];

  // Widgets - Always
  widgets.addAll([
    'dailySpend',
    'monthlySpend',
    'categoryBreakdown',
    'personaCard',
    'quickAdd',
  ]);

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
