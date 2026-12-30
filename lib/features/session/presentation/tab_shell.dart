import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:solar_icons/solar_icons.dart';

/// Bottom navigation chrome shared by the four main tabs.
class TabShell extends StatelessWidget {
  const TabShell({
    super.key,
    required this.location,
    required this.child,
    this.appBar,
  });

  final String location;
  final Widget child;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    final index = Routes.tabs.indexOf(location);
    return Scaffold(
      appBar: appBar,
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        elevation: 4,
        enableFeedback: true,
        showUnselectedLabels: true,
        showSelectedLabels: true,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(
          context,
        ).colorScheme.primary.withValues(alpha: 0.7),
        items: const [
          BottomNavigationBarItem(
            key: ValueKey("Home"),
            icon: Icon(SolarIconsBold.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            key: ValueKey("Transactions"),
            icon: Icon(SolarIconsBold.graph),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            key: ValueKey("Accounts"),
            icon: Icon(SolarIconsBold.wallet),
            label: 'Accounts',
          ),
          BottomNavigationBarItem(
            key: ValueKey("Budget"),
            icon: Icon(SolarIconsBold.pieChart2),
            label: 'Budget',
          ),
        ],
        currentIndex: index < 0 ? 0 : index,
        onTap: (v) => context.go(Routes.tabs[v]),
      ),
    );
  }
}
