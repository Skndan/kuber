import 'package:flutter/material.dart';
import 'package:kuber/view/account/view/account.form.dart';
import 'package:kuber/view/budget/view/budget.detail.view.dart';
import 'package:kuber/view/budget/view/budget.form.dart';
import 'package:kuber/view/budget/view/budget.view.dart';
import 'package:kuber/view/debug/notification_probe_service.dart';
import 'package:kuber/view/debug/notification_probe_view.dart';
import 'package:kuber/view/onboarding/onboarding.view.dart';
import 'package:kuber/view/profile/profile.view.dart';
import 'package:kuber/view/questionaire/question.view.dart';
import 'package:kuber/view/splash.view.dart';
import 'package:kuber/view/transaction/transaction.detail.dart';

import '../../view/root.view.dart';
import 'route_constant.dart';

/// Navigation Route which generate the routes
/// All the routes have to be declared in this file.
///
/// [Navigator] can also be used in the framework to enable the flexibility,
/// when you don't want to use the [RouterGenerator]
///
/// [RouterGenerator.instance] should be called followed by the [Router] to
/// navigate
///
class RouterGenerator {
  static final RouterGenerator _instance = RouterGenerator._init();

  static RouterGenerator get instance => _instance;

  RouterGenerator._init();

  Route<dynamic> generateRoute(RouteSettings settings) {
    Map args = {};
    if (settings.arguments != null) {
      args = settings.arguments as Map<dynamic, dynamic>;
    }
    switch (settings.name) {
      case Routes.root:
        return navigate(const SplashView(), settings);
      case Routes.home:
        return navigate(const RootView(), settings);
      case Routes.profile:
        return navigate(const ProfileView(), settings);
      case Routes.transactionDetail:
        return navigate(
          TransactionDetail(transaction: args["transaction"]),
          settings,
        );
      case Routes.budgetDetail:
        return navigate(BudgetDetail(budget: args["budget"]), settings);
      case Routes.budgetView:
        return navigate(BudgetView(), settings);
      case Routes.budgetForm:
        return navigate(BudgetForm(), settings);

      case Routes.accountForm:
        return navigate(AccountForm(), settings);


      case Routes.onboarding:
        return navigate(OnboardingScreen(), settings);

      case Routes.question:
        return navigate(QuestionView(), settings);
      case Routes.notificationProbe when NotificationProbeService.isAvailable:
        return navigate(const NotificationProbeView(), settings);
      default:
        return MaterialPageRoute(
          builder: (context) => const NotFoundNavigationWidget(),
        );
    }
  }

  // Function is used to create the navigation
  ///  * [Widget] is the scaffold
  ///  * [RouteSettings] is the Settings where it contains the route name and arguments
  ///
  MaterialPageRoute navigate(Widget widget, RouteSettings route) {
    return MaterialPageRoute(settings: route, builder: (context) => widget);
  }
}

/// [NotFoundNavigationWidget] is the widget which will be used to show when the
/// route is not defined in the NavigationRoute
///
class NotFoundNavigationWidget extends StatelessWidget {
  const NotFoundNavigationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("Error Route"));
  }
}
