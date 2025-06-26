import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/product/components/ui/callout.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/view/home/home.viewmodel.dart';
import 'package:kuber/view/home/widget/account.card.dart';
import 'package:kuber/view/home/widget/budget.card.dart';
import 'package:kuber/view/home/widget/card.widget.dart';
import 'package:kuber/view/home/widget/recent.widget.dart';

import '../../product/db/supabase.dart';
import '../splash.view.dart';

/// Created by Balaji Malathi on 4/18/2025 at 22:23.
class HomeView extends StatefulWidget {
  final VoidCallback onTap;

  const HomeView({super.key, required this.onTap});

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
          // floatingActionButton: FloatingActionButton(
          //   onPressed: () async {
          //     Navigator.push(context, MaterialPageRoute(builder: (context) => SplashView()));
          //     // final deviceInfo =
          //     //     await DeviceInfoService.instance.getDeviceInfo();
          //     // print(deviceInfo);
          //   },
          // ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StreamBuilder(
                  stream: supabase.auth.onAuthStateChange,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox.shrink();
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
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BudgetCallout(
                      child: CalloutBox(
                        icon: "🎯",
                        title: "Set Your Limits",
                        subtitle:
                            "Plan your monthly spend by setting category-wise budgets.",
                        type: CalloutType.warning,
                        onTap: () {
                          RouterService.instance.pushTo(Routes.budgetForm);
                        },
                      ),
                    ).pltrb(16, 0, 16, 8),
                    AccountCallout(
                      child: CalloutBox(
                        icon: "🏦",
                        title: "Add an Account",
                        subtitle:
                            "Start fresh by adding your wallets, banks, or cash.",
                        type: CalloutType.warning,
                        onTap: () {
                          RouterService.instance.pushTo(Routes.accountForm);
                        },
                      ).pb(8),
                    ).pltrb(16, 0, 16, 0),
                  ],
                ),
                CardWidget(),
                // StackedBar(
                //   colors: [
                //     Colors.blue,
                //     Colors.amber,
                //     Colors.deepOrange,
                //     Colors.indigo,
                //     Colors.green.shade900,
                //     Colors.blueGrey,
                //   ],
                //   values: [10, 20, 20, 15, 5, 30],
                // ),
                Column(
                  children: [
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "Recent Expenses",
                              style: context.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.5,
                              ),
                            ),
                            TextButton(
                              onPressed: widget.onTap,
                              style: ButtonStyle(
                                elevation: WidgetStateProperty.all(0),
                                minimumSize: WidgetStateProperty.all(
                                  Size(64, 40),
                                ),
                              ),
                              child: Text(
                                "View All",
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ).phv(16, 0),
                        RecentTransaction(),
                      ],
                    ),
                    Center(
                      child: Image.asset(
                        context.isDarkMode
                            ? "assets/image/dark-bar.png"
                            : "assets/image/light-bar.png",
                        width: context.width - 32,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Center(
                      child: Image.asset(
                        context.isDarkMode
                            ? "assets/image/dark-pie.png"
                            : "assets/image/light-pie.png",
                        width: context.width - 32,
                        fit: BoxFit.contain,
                      ).pb(16),
                    ),
                  ].divide(Spacing.vertical(24)),
                ),
                // SizedBox(
                //   height: context.height * 0.42,
                //   child: ThemedWebView(url: 'assets/html/bar-multiple.html'),
                // ),
                // SizedBox(
                //   height: context.height * 0.515,
                //   child: ThemedWebView(url: 'assets/html/pie-legend.html'),
                // ),
              ], //.addToEnd(Spacing.vertical(24)),
            ),
          ),
        );
      },
    );
  }
}
