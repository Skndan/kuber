abstract final class Routes {
  // Public
  static const root = '/';
  static const consent = '/consent';
  static const onboarding = '/onboarding';
  static const question = '/question';
  static const questionCategories = '/question/categories';
  static const questionDone = '/question/done';
  static const notificationProbe = '/debug/notification-probe';

  // Tabs
  static const home = '/home';
  static const transactions = '/transactions';
  static const accounts = '/accounts';
  static const budget = '/budget';

  // Pages
  static const transactionForm = '/transaction/form';
  static const transactionDetail = '/transaction/detail';
  static const accountForm = '/account/form';
  static const budgetForm = '/budget/form';
  static const budgetDetail = '/budget/detail';
  static const category = '/category';
  static const categoryForm = '/category/form';

  // Profile
  static const profile = '/profile';
  static const profileUser = '/profile/user';
  static const profileSecurity = '/profile/security';
  static const profileSettings = '/profile/settings';
  static const profileFeedback = '/profile/feedback';
  static const profileFaq = '/profile/faq';
  static const profileAbout = '/profile/about';
  static const profileLogout = '/profile/logout';

  static const tabs = [home, transactions, accounts, budget];

  static const public = {
    root,
    consent,
    onboarding,
    question,
    questionCategories,
    questionDone,
    notificationProbe,
  };
}
