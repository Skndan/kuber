/// Named events and the only properties each one may carry.
abstract final class AnalyticsEvent {
  static const onboardingStarted = 'onboarding_started';
  static const onboardingStep = 'onboarding_step';
  static const onboardingCompleted = 'onboarding_completed';
  static const firstExpense = 'first_expense';
  static const expenseAdded = 'expense_added';
  static const budgetCreated = 'budget_created';
  static const reminderOpened = 'reminder_opened';
  static const supportScreenViewed = 'support_screen_viewed';
  static const supportPurchased = 'support_purchased';

  static const names = {
    onboardingStarted,
    onboardingStep,
    onboardingCompleted,
    firstExpense,
    expenseAdded,
    budgetCreated,
    reminderOpened,
    supportScreenViewed,
    supportPurchased,
  };

  static const allowedKeys = {
    onboardingStarted: <String>{},
    onboardingStep: {'step', 'action'},
    onboardingCompleted: {'had_first_expense', 'had_budget', 'had_reminder'},
    firstExpense: {'source'},
    expenseAdded: {'source'},
    budgetCreated: {'period', 'source'},
    reminderOpened: {'action'},
    supportScreenViewed: <String>{},
    supportPurchased: {'package_id'},
  };

  static const expenseSources = {'form', 'widget', 'onboarding', 'reminder'};
  static const budgetSources = {'form', 'onboarding'};
  static const budgetPeriods = {'daily', 'weekly', 'monthly', 'yearly'};
  static const stepActions = {'continue', 'skip', 'back'};
  static const reminderActions = {'body', 'log_now'};

  static const forbiddenKeys = {
    'amount',
    'merchant',
    'account',
    'accountName',
    'account_name',
    'message',
    'description',
    'note',
    'name',
    'body',
    'text',
    'price',
    'priceString',
    'price_string',
  };
}
