import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/budget.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/view/account/view/account.form.dart';
import 'package:kuber/view/account/view/account.view.dart';
import 'package:kuber/view/budget/budget.service.dart';
import 'package:kuber/view/budget/view/budget.detail.view.dart';
import 'package:kuber/view/budget/view/budget.form.dart';
import 'package:kuber/view/budget/view/budget.view.dart';
import 'package:kuber/view/category/category.view.dart';
import 'package:kuber/view/category/category.widget.dart';
import 'package:kuber/view/debug/notification_probe_service.dart';
import 'package:kuber/view/debug/notification_probe_view.dart';
import 'package:kuber/view/home/home.view.dart';
import 'package:kuber/view/onboarding/onboarding.view.dart';
import 'package:kuber/view/profile/menu/about.view.dart';
import 'package:kuber/view/profile/menu/faq.view.dart';
import 'package:kuber/view/profile/menu/feedback.view.dart';
import 'package:kuber/view/profile/menu/logout.view.dart';
import 'package:kuber/view/profile/menu/security.view.dart';
import 'package:kuber/view/profile/menu/settings.view.dart';
import 'package:kuber/view/profile/menu/user.view.dart';
import 'package:kuber/view/profile/profile.view.dart';
import 'package:kuber/view/questionaire/category.collection.view.dart';
import 'package:kuber/view/questionaire/question.view.dart';
import 'package:kuber/view/questionaire/yay.view.dart';
import 'package:kuber/view/root.view.dart';
import 'package:kuber/view/splash.view.dart';
import 'package:kuber/view/transaction/transaction.detail.dart';
import 'package:kuber/view/transaction/transaction.form.dart';
import 'package:kuber/view/transaction/transaction.view.dart';

typedef CategoryCollectionArgs = ({List<Category> categories, String persona});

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
          (_, state, child) =>
              RootView(location: state.matchedLocation, child: child),
      routes: [
        tabRoute(
          Routes.home,
          (context, _) =>
              HomeView(onTap: () => context.go(Routes.transactions)),
        ),
        tabRoute(Routes.transactions, (_, _) => const TransactionView()),
        tabRoute(Routes.accounts, (_, _) => const AccountView()),
        tabRoute(Routes.budget, (_, _) => const BudgetView()),
      ],
    ),
    GoRoute(path: Routes.root, builder: (_, _) => const SplashView()),
    GoRoute(
      path: Routes.onboarding,
      builder: (_, _) => const OnboardingScreen(),
    ),
    GoRoute(path: Routes.question, builder: (_, _) => const QuestionView()),
    GoRoute(
      path: Routes.questionCategories,
      redirect: requireExtra<CategoryCollectionArgs>(Routes.question),
      builder: (_, state) {
        final args = state.extra as CategoryCollectionArgs;
        return CategoryCollectionView(
          categories: args.categories,
          persona: args.persona,
        );
      },
    ),
    GoRoute(
      path: Routes.questionDone,
      builder: (_, state) => YayView(persona: extraOf<String>(state) ?? ''),
    ),
    if (NotificationProbeService.isAvailable)
      GoRoute(
        path: Routes.notificationProbe,
        builder: (_, _) => const NotificationProbeView(),
      ),
    _page(
      Routes.transactionForm,
      (_, state) => TransactionForm(transaction: extraOf<Transaction>(state)),
      fullscreenDialog: true,
    ),
    _page(
      Routes.transactionDetail,
      (_, state) => TransactionDetail(transaction: state.extra as Transaction),
      redirect: requireExtra<Transaction>(Routes.home),
    ),
    _page(
      Routes.accountForm,
      (_, state) => AccountForm(account: extraOf<Account>(state)),
      fullscreenDialog: true,
    ),
    _page(
      Routes.budgetForm,
      (_, state) => BudgetForm(budget: extraOf<Budget>(state)),
    ),
    _page(
      Routes.budgetDetail,
      (_, state) => BudgetDetail(budget: state.extra as BudgetDetails),
      redirect: requireExtra<BudgetDetails>(Routes.home),
    ),
    _page(Routes.category, (_, _) => const CategoryView()),
    _page(
      Routes.categoryForm,
      (_, state) =>
          CategoryFormWidget(initialValue: extraOf<Category>(state)?.toJson()),
      fullscreenDialog: true,
    ),
    _page(Routes.profile, (_, _) => const ProfileView()),
    _page(Routes.profileUser, (_, _) => const UserView()),
    _page(Routes.profileSecurity, (_, _) => const SecurityView()),
    _page(Routes.profileSettings, (_, _) => const SettingsView()),
    _page(
      Routes.profileFeedback,
      (_, _) => const FeedbackView(),
      fullscreenDialog: true,
    ),
    _page(Routes.profileFaq, (_, _) => const FaqsView()),
    _page(
      Routes.profileAbout,
      (_, _) => const AboutView(),
      fullscreenDialog: true,
    ),
    _page(
      Routes.profileLogout,
      (_, _) => const LogoutView(),
      fullscreenDialog: true,
    ),
  ],
);

ShellRoute tabShellRoute({
  required ShellRouteBuilder builder,
  required List<RouteBase> routes,
}) => ShellRoute(builder: builder, routes: routes);

GoRoute tabRoute(String path, GoRouterWidgetBuilder builder) => GoRoute(
  path: path,
  pageBuilder:
      (context, state) => NoTransitionPage<Object?>(
        key: state.pageKey,
        child: builder(context, state),
      ),
);

GoRoute _page(
  String path,
  GoRouterWidgetBuilder builder, {
  bool fullscreenDialog = false,
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: path,
  redirect: redirect,
  pageBuilder:
      (context, state) => MaterialPage<Object?>(
        key: state.pageKey,
        fullscreenDialog: fullscreenDialog,
        child: builder(context, state),
      ),
);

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
