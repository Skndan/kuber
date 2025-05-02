/// Created by Balaji Malathi on 4/19/2025 at 17:08.
///
class OnboardingQuestion {
  final int index;
  final String question;
  final List<OnboardingOption> options;
  final bool isMultiSelect;

  OnboardingQuestion({
    required this.index,
    required this.question,
    required this.options,
    this.isMultiSelect = false,
  });
}

class OnboardingOption {
  final String label;
  final String icon;

  OnboardingOption(this.label, this.icon);
}

class DashboardConfig {
  final String persona;
  final List<String> dashboardWidgets;
  final List<String> bottomNavMenus;
  final List<String>? overflowMenus;
  final List<String>? category;

  DashboardConfig({
    required this.persona,
    required this.dashboardWidgets,
    required this.bottomNavMenus,
    this.overflowMenus,
    this.category,
  });
}
