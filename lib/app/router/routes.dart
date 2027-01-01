abstract final class Routes {
  // Public
  static const root = '/';
  static const consent = '/consent';
  static const onboarding = '/onboarding';
  static const notificationProbe = '/debug/notification-probe';

  // Tabs
  static const home = '/home';
  static const transactions = '/transactions';
  static const accounts = '/accounts';
  static const budget = '/budget';

  // Pages
  static const transactionForm = '/transaction/form';
  static const transferForm = '/transaction/transfer';
  static const transactionDetail = '/transaction/detail';
  static const accountForm = '/account/form';
  static const budgetForm = '/budget/form';
  static const budgetDetail = '/budget/detail';
  static const category = '/category';
  static const categoryForm = '/category/form';
  static const charts = '/charts';

  // Profile
  static const profile = '/profile';
  static const profileUser = '/profile/user';
  static const profileSecurity = '/profile/security';
  static const profileSubscription = '/profile/subscription';
  static const profileNotifications = '/profile/notifications';
  static const profileHelp = '/profile/help';
  static const widgetSettings = '/profile/settings/widget';
  static const profileFeedback = '/profile/feedback';
  static const profileFaq = '/profile/faq';
  static const profileAbout = '/profile/about';

  static const tabs = [home, transactions, accounts, budget];

  static const public = {root, consent, onboarding, notificationProbe};
}
