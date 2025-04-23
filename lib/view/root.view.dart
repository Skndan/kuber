import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/core/notifier/bottom_provider.dart';
import 'package:kuber/product/components/ui/avatar.dart';
import 'package:kuber/product/components/ui/logo.dart';
import 'package:kuber/view/category/category.view.dart';
import 'package:kuber/view/home/home.view.dart';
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
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Center(child: Avatar(image: '').pl(16)),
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
        HomeView(),
        CategoryView(),
        const Center(
          child: Text(
            'In progress',
            style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold),
          ),
        ),
      ].elementAt(bottom.index),
      bottomNavigationBar: BottomNavigationBar(
        elevation: 4,
        enableFeedback: true,
        showUnselectedLabels: false, // Hide labels for unselected items
        showSelectedLabels: true, // Show labels for selected items
        items: [
          const BottomNavigationBarItem(
            icon: Icon(SolarIconsBold.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(SolarIconsBold.folder),
            label: 'Category',
          ),
          const BottomNavigationBarItem(
            icon: Icon(SolarIconsBold.wallet),
            label: 'Accounts',
          ),
        ],
        currentIndex: bottom.index,
        onTap: (v) {
          bottom.toggle(v);
        },
      ),
    );
  }
}
