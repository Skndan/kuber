import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/enums/enums.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/ui/themed_webview.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/home/widget/card.widget.dart';
import 'package:kuber/view/questionaire/yay.view.dart';
import 'package:provider/provider.dart';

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
          // floatingActionButton: FloatingActionButton(onPressed: (){
          //   Navigator.push(context, MaterialPageRoute(builder: (context) => YayView(persona: 'Student',)));
          // }),
          body: SingleChildScrollView(
            child: Column(
              children: [
                CardWidget(funds: 1, spentToday: 1, dailyLimit: 1),
                SizedBox(
                  height: context.height * 0.515,
                  child: ThemedWebView(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
