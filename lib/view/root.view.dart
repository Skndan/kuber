import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/core/notifier/bottom_provider.dart';
import 'package:kuber/product/components/ui/avatar.dart';
import 'package:kuber/product/components/ui/logo.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:kuber/view/account/view/account.view.dart';
import 'package:kuber/view/budget/view/budget.view.dart';
import 'package:kuber/view/category/category.view.dart';
import 'package:kuber/view/home/home.view.dart';
import 'package:kuber/view/splash.viewmodel.dart';
import 'package:kuber/view/transaction/transaction.view.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:05.
class RootView extends StatefulWidget {
  const RootView({super.key});

  @override
  State<RootView> createState() => _RootViewState();
}

class _RootViewState extends State<RootView> {
  @override
  Widget build(BuildContext context) {
    var bottom = context.watch<BottomProvider>();
    return BaseView<SplashViewModel>(
          onModelReady: (SplashViewModel model) {
            model.setContext(context);
            model.init();
            model.checkBioMetric();
          },
          builder: (context, model, child) => Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: StreamBuilder(
                stream: supabase.auth.onAuthStateChange,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator();
                  }

                  final session = snapshot.data?.session;

                  if (session == null) {
                    return Center(child: Container());
                  }

                  final user = session.user;

                  if (user.isAnonymous) {
                    return Center(child: Container());
                  }

                  final imageUrl = user.userMetadata?['picture'] ?? '';

                  return Center(child: Avatar(size: 36, imageUrl: imageUrl, fallbackText: '').pl(16));
                },
              ),
              title: Logo(height: 36),
              actions: [
                IconButton(
                  onPressed: () {
                    RouterService.instance.pushTo(Routes.profile);
                  },
                  icon: const Icon(SolarIconsBold.hamburgerMenu),
                ),
              ],
            ),
            body: [
              HomeView(onTap: () {
                bottom.toggle(1);
              }),
              TransactionView(),
              // CategoryView(),
              AccountView(),
              BudgetView(),
            ].elementAt(bottom.index),
            bottomNavigationBar: BottomNavigationBar(
              elevation: 4,
              enableFeedback: true,
              showUnselectedLabels: true,
              // Hide labels for unselected items
              showSelectedLabels: true,
              // Show labels for selected items
              selectedItemColor: Theme.of(context).colorScheme.primaryContainer,
              unselectedItemColor: Theme.of(context).colorScheme.secondaryContainer,
              items: [
                const BottomNavigationBarItem(
                  key: ValueKey("Home"),
                  icon: Icon(SolarIconsBold.home),
                  label: 'Home',
                ),
                const BottomNavigationBarItem(
                  key: ValueKey("Transactions"),
                  icon: Icon(SolarIconsBold.graph),
                  label: 'Transactions',
                ),
                const BottomNavigationBarItem(
                  key: ValueKey("Accounts"),
                  icon: Icon(SolarIconsBold.wallet),
                  label: 'Accounts',
                ),
                const BottomNavigationBarItem(
                  key: ValueKey("Budget"),
                  icon: Icon(SolarIconsBold.pieChart2),
                  label: 'Budget',
                ),
              ],
              currentIndex: bottom.index,
              onTap: (v) {
                bottom.toggle(v);
              },
            ),
          ),
    );
  }
}
