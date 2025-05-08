import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/themed_webview.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/home/widget/card.widget.dart';

import '../../product/db/supabase.dart';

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StreamBuilder(
                  stream: supabase.auth.onAuthStateChange,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return CircularProgressIndicator();
                    }

                    final session = snapshot.data?.session;

                    if (session == null) {
                      return const SizedBox.shrink();
                    }

                    final user = session.user;

                    if (user.isAnonymous) {
                      return Center(child: Container());
                    }

                    final name = user.userMetadata?['name'] ?? '';

                    return Text(
                      'Hi, $name👋',
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ).phv(16, 0).pt(16);
                  },
                ),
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
