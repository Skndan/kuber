import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/core/notifier/bottom_provider.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/components/ui/avatar.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

/// Created by Balaji Malathi on 4/18/2025 at 22:23.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) {
    var theme = context.watch<ThemeNotifier>().currentThemeEnum;
    var bottom = context.watch<BottomProvider>();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Center(child: Avatar(image: '').pl(16)),
        title: SvgPicture.asset(
          theme == AppThemes.light
              ? "assets/svg/logo-lite.svg"
              : "assets/svg/logo-dark.svg",
          height: 40,
        ),
        centerTitle: true,
        actions: [
          // IconButton(
          //     onPressed: () {
          //       model.getExpenses();
          //       model.getBalance();
          //     },
          //     icon: const Icon(SolarIconsBold.refreshCircle)),
          // IconButton(
          //   onPressed: () {
          //     model.changeTheme();
          //   },
          //   icon: theme == AppThemes.dark
          //       ? const Icon(SolarIconsBold.moonStars)
          //       : const Icon(SolarIconsBold.sunfog),
          // ),
          IconButton(
            onPressed: () {
              RouterService.instance.pushTo(Routes.profile);
            },
            icon: const Icon(SolarIconsBold.hamburgerMenu),
          ),
        ],
      ),
      body: Column(
        children: [
          // Row(
          //   children: [
          //     Expanded(
          //       child: Text(
          //         "Hi, Balaji Malathi👋",
          //         style: context.textTheme.headlineLarge
          //             ?.copyWith(fontWeight: FontWeight.w600),
          //       ).pa(16),
          //     ),
          //   ],
          // ),
          expenseCard(),
        ],
      ),
    );
  }

  Widget expenseCard() {
    return Column(
      children: [
        Container(
          height: 105,
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Your Mileage",
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colors.onPrimaryContainer,
                    ),
                  ),
                  AnimatedFlipCounter(
                    prefix: "₹",
                    value: 1,
                    duration: const Duration(milliseconds: 1000),
                    negativeSignDuration: const Duration(milliseconds: 1000),
                    textStyle: context.textTheme.headlineLarge?.copyWith(
                      letterSpacing: -1,
                      fontWeight: FontWeight.w700,
                      color: context.colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ],
          ).phv(16, 14),
        ),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  color: context.colors.errorContainer,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Burned Today",
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colors.onErrorContainer,
                          ),
                        ),
                        AnimatedFlipCounter(
                          prefix: "₹",
                          value: 25,
                          duration: const Duration(milliseconds: 1000),
                          negativeSignDuration: const Duration(
                            milliseconds: 1000,
                          ),
                          textStyle: context.textTheme.headlineLarge?.copyWith(
                            letterSpacing: -1,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).phv(16, 14),
              ),
            ),
            Expanded(
              child: Container(
                height: 105,
                decoration: BoxDecoration(
                  color: context.colors.tertiaryContainer,
                  borderRadius: const BorderRadius.only(
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Daily Fuel",
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colors.onTertiaryContainer,
                          ),
                        ),
                        AnimatedFlipCounter(
                          prefix: "₹",
                          value: 2562,
                          duration: const Duration(milliseconds: 1000),
                          negativeSignDuration: const Duration(
                            milliseconds: 1000,
                          ),
                          textStyle: context.textTheme.headlineLarge?.copyWith(
                            letterSpacing: -1,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onTertiaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).phv(16, 14),
              ),
            ),
          ],
        ),
      ],
    ).phv(16, 16);
  }
}
