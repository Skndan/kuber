import 'package:kuber/features/transaction/presentation/transaction_detail_viewmodel.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/profile/presentation/feedback_viewmodel.dart';
import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:kuber/features/onboarding/presentation/analytics_consent_view.dart';
import 'package:kuber/features/onboarding/presentation/consent_viewmodel.dart';
import 'package:kuber/features/onboarding/presentation/onboarding_flow_view.dart';
import 'package:kuber/features/onboarding/presentation/onboarding_flow_viewmodel.dart';
import 'package:kuber/features/session/presentation/shell_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/features/account/presentation/account_form.dart';
import 'package:kuber/features/account/presentation/account_view.dart';
import 'package:kuber/features/budget/domain/budget_details.dart';
import 'package:kuber/features/budget/presentation/budget_detail_view.dart';
import 'package:kuber/features/budget/presentation/budget_form.dart';
import 'package:kuber/features/budget/presentation/budget_view.dart';
import 'package:kuber/features/category/presentation/category_view.dart';
import 'package:kuber/features/category/presentation/category_form.dart';
import 'package:kuber/features/charts/presentation/charts_view.dart';
import 'package:kuber/features/debug/data/notification_probe_service.dart';
import 'package:kuber/features/debug/presentation/notification_probe_view.dart';
import 'package:kuber/features/home/presentation/home_view.dart';
import 'package:kuber/features/profile/presentation/menu/about_view.dart';
import 'package:kuber/features/profile/presentation/menu/faq_view.dart';
import 'package:kuber/features/profile/presentation/menu/feedback_view.dart';
import 'package:kuber/features/profile/presentation/menu/help_view.dart';
import 'package:kuber/features/profile/presentation/menu/notifications_view.dart';
import 'package:kuber/features/profile/presentation/menu/security_view.dart';
import 'package:kuber/features/widget/presentation/widget_settings_view.dart';
import 'package:kuber/features/widget/presentation/widget_settings_viewmodel.dart';
import 'package:kuber/features/profile/presentation/menu/subscription_view.dart';
import 'package:kuber/features/profile/presentation/subscription_viewmodel.dart';
import 'package:kuber/features/profile/presentation/menu/user_view.dart';
import 'package:kuber/features/profile/presentation/profile_view.dart';
import 'package:kuber/features/session/presentation/root_view.dart';
import 'package:kuber/features/session/presentation/splash_view.dart';
import 'package:kuber/features/transaction/presentation/transaction_detail_view.dart';
import 'package:kuber/features/transaction/presentation/transaction_form.dart';
import 'package:kuber/features/transaction/presentation/transfer_form.dart';
import 'package:kuber/features/transaction/presentation/transaction_view.dart';

import 'package:kuber/app/router/view_model_route.dart';
import 'package:kuber/features/account/presentation/account_viewmodel.dart';
import 'package:kuber/features/budget/presentation/budget_viewmodel.dart';
import 'package:kuber/features/category/presentation/category_viewmodel.dart';
import 'package:kuber/features/home/presentation/home_viewmodel.dart';
import 'package:kuber/features/profile/domain/settings_repository.dart';
import 'package:kuber/features/profile/presentation/profile_viewmodel.dart';
import 'package:kuber/features/session/presentation/splash_viewmodel.dart';
import 'package:kuber/features/transaction/presentation/transaction_viewmodel.dart';
import 'package:provider/provider.dart';

String? sessionRedirect({required bool isLoggedIn, required String location}) {
  if (isLoggedIn) return location == Routes.root ? Routes.home : null;
  return Routes.public.contains(location) ? null : Routes.root;
}

GoRouter createRouter({required bool Function() isLoggedIn}) => GoRouter(
  initialLocation: Routes.root,
  redirect:
      (_, state) => sessionRedirect(
        isLoggedIn: isLoggedIn(),
        location: state.matchedLocation,
      ),
  errorBuilder: (_, _) => const NotFoundView(),
  routes: [
    tabShellRoute(
      builder:
          (_, state, child) => ChangeNotifierProvider<ShellViewModel>(
            create: _shellViewModel,
            child: RootView(location: state.matchedLocation, child: child),
          ),
      routes: [
        viewModelRoute<HomeViewModel>(
          path: Routes.home,
          create: _homeViewModel,
          isTab: true,
          builder:
              (context, _) =>
                  HomeView(onTap: () => context.go(Routes.transactions)),
        ),
        viewModelRoute<TransactionViewModel>(
          path: Routes.transactions,
          create: _transactionViewModel,
          isTab: true,
          builder: (_, _) => const TransactionView(),
        ),
        viewModelRoute<AccountViewModel>(
          path: Routes.accounts,
          create: _accountViewModel,
          isTab: true,
          builder: (_, _) => const AccountView(),
        ),
        viewModelRoute<BudgetViewModel>(
          path: Routes.budget,
          create: _budgetViewModel,
          isTab: true,
          builder: (_, _) => const BudgetView(),
        ),
      ],
    ),
    viewModelRoute<SplashViewModel>(
      path: Routes.root,
      create: _splashViewModel,
      builder: (_, _) => const SplashView(),
    ),
    viewModelRoute<ConsentViewModel>(
      path: Routes.consent,
      create: _consentViewModel,
      builder: (_, _) => const AnalyticsConsentView(),
    ),
    viewModelRoute<OnboardingFlowViewModel>(
      path: Routes.onboarding,
      create: _onboardingFlowViewModel,
      builder: (_, _) => const OnboardingFlowView(),
    ),
    if (NotificationProbeService.isAvailable)
      pageRoute(
        Routes.notificationProbe,
        (_, _) => const NotificationProbeView(),
      ),
    viewModelRoute<TransactionViewModel>(
      path: Routes.transactionForm,
      create: _transactionViewModel,
      fullscreenDialog: true,
      builder:
          (_, state) => TransactionForm(
            transaction: extraOf<Transaction>(state),
            income: state.extra == TransactionKind.income,
          ),
    ),
    viewModelRoute<TransactionViewModel>(
      path: Routes.transferForm,
      create: _transactionViewModel,
      fullscreenDialog: true,
      builder:
          (_, state) => TransferForm(transaction: extraOf<Transaction>(state)),
    ),
    viewModelRoute<TransactionDetailViewModel>(
      path: Routes.transactionDetail,
      create: _transactionDetailViewModel,
      redirect: requireExtra<Transaction>(Routes.home),
      builder:
          (_, state) =>
              TransactionDetail(transaction: state.extra as Transaction),
    ),
    viewModelRoute<AccountViewModel>(
      path: Routes.accountForm,
      create: _accountViewModel,
      fullscreenDialog: true,
      builder: (_, state) => AccountForm(account: extraOf<Account>(state)),
    ),
    viewModelRoute<BudgetViewModel>(
      path: Routes.budgetForm,
      create: _budgetViewModel,
      builder: (_, state) => BudgetForm(budget: extraOf<Budget>(state)),
    ),
    pageRoute(
      Routes.budgetDetail,
      (_, state) => BudgetDetail(budget: state.extra as BudgetDetails),
      redirect: requireExtra<BudgetDetails>(Routes.home),
    ),
    viewModelRoute<CategoryViewModel>(
      path: Routes.category,
      create: _categoryViewModel,
      builder: (_, _) => const CategoryView(),
    ),
    viewModelRoute<CategoryViewModel>(
      path: Routes.categoryForm,
      create: _categoryViewModel,
      fullscreenDialog: true,
      builder:
          (_, state) => CategoryFormWidget(existing: extraOf<Category>(state)),
    ),
    pageRoute(Routes.charts, (_, _) => const ChartsView()),
    viewModelRoute<SettingsViewModel>(
      path: Routes.profile,
      create: _settingsViewModel,
      builder: (_, _) => const ProfileView(),
    ),
    viewModelRoute<ProfileViewModel>(
      path: Routes.profileUser,
      create: _profileViewModel,
      builder: (_, _) => const UserView(),
    ),
    viewModelRoute<SettingsViewModel>(
      path: Routes.profileSecurity,
      create: _settingsViewModel,
      builder: (_, _) => const SecurityView(),
    ),
    viewModelRoute<SubscriptionViewModel>(
      path: Routes.profileSubscription,
      create: _subscriptionViewModel,
      builder: (_, _) => const SubscriptionView(),
    ),
    viewModelRoute<ProfileViewModel>(
      path: Routes.profileNotifications,
      create: _profileViewModel,
      builder:
          (_, _) => ChangeNotifierProvider<SettingsViewModel>(
            create: _settingsViewModel,
            child: const NotificationsView(),
          ),
    ),
    viewModelRoute<WidgetSettingsViewModel>(
      path: Routes.widgetSettings,
      create: _widgetSettingsViewModel,
      builder: (_, _) => const WidgetSettingsView(),
    ),
    viewModelRoute<FeedbackViewModel>(
      path: Routes.profileFeedback,
      create: _feedbackViewModel,
      fullscreenDialog: true,
      builder: (_, _) => const FeedbackView(),
    ),
    pageRoute(Routes.profileHelp, (_, _) => const HelpView()),
    pageRoute(Routes.profileFaq, (_, _) => const FaqsView()),
    pageRoute(
      Routes.profileAbout,
      (_, _) => const AboutView(),
      fullscreenDialog: true,
    ),
  ],
);

// ViewModel factories
FeedbackViewModel _feedbackViewModel(BuildContext context) =>
    FeedbackViewModel(feedback: context.read());

SettingsViewModel _settingsViewModel(BuildContext context) => SettingsViewModel(
  settings: context.read(),
  lock: context.read(),
  scheduleReminder: context.read(),
  deleteLocalData: context.read(),
  applyMonthCycle: context.read(),
);

ProfileViewModel _profileViewModel(BuildContext context) => ProfileViewModel(
  users: context.read(),
  session: context.read(),
  settings: context.read(),
  scheduleReminder: context.read(),
  checkBudgetAlerts: context.read(),
);

WidgetSettingsViewModel _widgetSettingsViewModel(BuildContext context) =>
    WidgetSettingsViewModel(
      shortcuts: context.read(),
      accounts: context.read(),
      categories: context.read(),
      transactions: context.read(),
      session: context.read(),
      sync: context.read(),
      publisher: context.read(),
      requestNotifications:
          context.read<ScheduleReminderUseCase>().requestPermission,
    );

SubscriptionViewModel _subscriptionViewModel(BuildContext context) =>
    SubscriptionViewModel(purchases: context.read());

CategoryViewModel _categoryViewModel(BuildContext context) => CategoryViewModel(
  categories: context.read(),
  session: context.read(),
  saveCategory: context.read(),
);

BudgetViewModel _budgetViewModel(BuildContext context) => BudgetViewModel(
  activeBudgets: context.read(),
  categories: context.read(),
  session: context.read(),
  transactions: context.read(),
  saveBudget: context.read(),
  saveCategories: context.read(),
  monthStartDay: () => context.read<SettingsRepository>().monthStartDay,
);

AccountViewModel _accountViewModel(BuildContext context) =>
    AccountViewModel(accounts: context.read(), session: context.read());

TransactionViewModel _transactionViewModel(BuildContext context) =>
    TransactionViewModel(
      transactions: context.read(),
      accounts: context.read(),
      categories: context.read(),
      session: context.read(),
      createTransactions: context.read(),
      updateTransaction: context.read(),
    );

TransactionDetailViewModel _transactionDetailViewModel(BuildContext context) =>
    TransactionDetailViewModel(deleteTransaction: context.read());

HomeViewModel _homeViewModel(BuildContext context) => HomeViewModel(
  accounts: context.read(),
  budgets: context.read(),
  transactions: context.read(),
  users: context.read(),
  session: context.read(),
  getBudgetSummary: context.read(),
  activeBudgets: context.read(),
  plans: context.read(),
  drafts: context.read(),
  settings: context.read(),
);

ConsentViewModel _consentViewModel(BuildContext context) =>
    ConsentViewModel(consent: context.read());

OnboardingFlowViewModel _onboardingFlowViewModel(BuildContext context) =>
    OnboardingFlowViewModel(
      drafts: context.read(),
      complete: context.read(),
      scheduleReminder: context.read(),
      session: context.read(),
    );

ShellViewModel _shellViewModel(BuildContext context) => ShellViewModel(
  unlockApp: context.read(),
  users: context.read(),
  session: context.read(),
);

SplashViewModel _splashViewModel(BuildContext context) =>
    SplashViewModel(startSession: context.read());

ShellRoute tabShellRoute({
  required ShellRouteBuilder builder,
  required List<RouteBase> routes,
}) => ShellRoute(builder: builder, routes: routes);

T? extraOf<T>(GoRouterState state) {
  final extra = state.extra;
  return extra is T ? extra : null;
}

GoRouterRedirect requireExtra<T>(String fallback) =>
    (_, state) => state.extra is T ? null : fallback;

class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text("Error Route")));
  }
}

/// Opens [route] from outside the app's pages, such as a notification.
/// Pushing a tab while a page covers the tabs throws, so tabs are switched to.
void openRoute(GoRouter router, String route) =>
    Routes.tabs.contains(route) ? router.go(route) : router.push(route);
