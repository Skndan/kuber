import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/home/widget/card.widget.dart';

import '../../product/components/ui/empty_state.dart';

/// Created by Balaji Malathi on 4/18/2025 at 22:23.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return BaseView<HomeViewModel>(
      onModelReady: (HomeViewModel model) async {
        model.setContext(context);
        await model.init();
      },
      builder: (context, model, child) {
        return Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                CardWidget(funds: 1, spentToday: 1, dailyLimit: 1),
              ],
            ),
          ),
        );
      },
    );
  }
}
