import 'package:kuber/features/onboarding/domain/question_model.dart';

DashboardConfig configureDashboard({
  String? persona,
  Set<String> goals = const {},
  List<String>? category,
}) {
  final who = persona ?? '';
  final widgets = <String>{};
  final bottomNavs = <String>{'home'};
  final ctaMenus = <String>{};

  widgets.addAll([
    'dailySpend',
    'monthlySpend',
    'categoryBreakdown',
    'personaCard',
    'quickAdd',
  ]);

  if (goals.contains('Save goals')) {
    widgets.add('goalProgress');
    bottomNavs.add('goals');
  }
  if (goals.contains('Track spending') || who == 'Freelancer') {
    widgets.add('weeklyReport');
    bottomNavs.add('insights');
  }
  if (goals.contains('Cut expenses')) {
    widgets.add('smartTips');
  }
  if (goals.contains('Family track')) {
    widgets.add('sharedExpenses');
    bottomNavs.add('family');
  }
  if (goals.contains('Monthly budgeting') ||
      ['Student', 'Freelancer'].contains(who)) {
    widgets.add('milestoneTrack');
    bottomNavs.add('budgeting');
  }
  if (who != 'Business Owner') {
    widgets.add('categorySuggest');
  }
  if (['Business Owner', 'Freelancer'].contains(who)) {
    widgets.add('fileImports');
  }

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
      ctaMenus.add(item);
    }
  }

  return DashboardConfig(
    persona: who,
    category: category,
    dashboardWidgets: widgets.toList(),
    bottomNavMenus: navsSorted.toList(),
    overflowMenus: ctaMenus.toList(),
  );
}
