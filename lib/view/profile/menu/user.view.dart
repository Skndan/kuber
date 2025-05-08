import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_view.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/avatar.dart';
import 'package:kuber/product/components/ui/button_tab.dart';
import 'package:kuber/product/components/ui/logo.dart';
import 'package:kuber/product/components/ui/page.scaffold.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/data/subscription.dart';
import 'package:kuber/view/profile/profile.viewmodel.dart';

/// Created by Balaji Malathi on 5/7/2025 at 22:02.
class UserView extends StatefulWidget {
  const UserView({super.key});

  @override
  State<UserView> createState() => _UserViewState();
}

class _UserViewState extends State<UserView>
    with SingleTickerProviderStateMixin {
  late TabController _controller;

  @override
  void initState() {
    _controller = TabController(vsync: this, length: 2);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<ProfileViewModel>(
      onModelReady: (ProfileViewModel model) {
        model.setContext(context);
        model.init();
      },
      builder:
          (context, model, child) => Scaffold(
            body: PageScaffold(
              title: "Profile",
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    userDetails(model),
                    statRow(model),
                    subscriptionDetails(model),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget userDetails(ProfileViewModel model) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Avatar(
              imageUrl: 'https://example.com/avatar.jpg',
              fallbackText: 'AB',
              size: 80,
            ).pa(16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Pro',
                style: context.textTheme.bodySmall?.copyWith(
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ).pb(16),
        Text(
          "SwiftSquirrel",
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          "Member since May 7, 2025",
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.onSurface.withOpacity(0.5),
          ),
        ),
        OutlinedButton(
          onPressed: () {},
          style: ButtonStyle(
            minimumSize: WidgetStatePropertyAll(Size(120, 40)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GoogleLogo(height: 20).pr(8),
              Text("Sign in with Google"),
            ],
          ),
        ).pt(16),
      ],
    );
  }

  Widget statRow(ProfileViewModel model) {
    return Row(
      children: [
        statCard(model, icon: '🎂', title: 'Account Age', value: '0 days'),
        statCard(model, icon: '📱', title: 'Devices', value: '1 device'),
        statCard(model, icon: '🥸', title: 'Status', value: 'Anonymous'),
      ].divide(Spacing.horizontal(16)),
    ).phv(16, 16);
  }

  Widget subscriptionDetails(ProfileViewModel model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "👑 Your Plan: Free",
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ).pb(8),
            Text(
              "Upgrade to unlock premium features and sync across devices",
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ).phv(16, 16),
        ButtonsTabBar(
          controller: _controller,
          radius: 12,
          contentCenter: true,
          width: (context.width / 2) - 16,
          physics: const ClampingScrollPhysics(),
          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          unselectedBackgroundColor:
              Theme.of(context).colorScheme.onPrimaryFixed,
          unselectedLabelStyle: TextStyle(
            fontSize: 14,
            fontFamily: "Gabarito",
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          labelStyle: TextStyle(
            fontFamily: "Gabarito",
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
          tabs: [Tab(text: "🌟 Free"), Tab(text: "👑 Premium")],
        ).phv(16, 0),
        SizedBox(
          height: context.height * 0.5,
          child: TabBarView(
            controller: _controller,
            children: [
              SubscriptionCard(subscription: subscriptionList[0]),
              SubscriptionCard(subscription: subscriptionList[1]),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
          child: ElevatedButton(
            onPressed: () {
              // handle subscription
            },
            child: Text("Subscribe"),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 40),
            ),
          ),
        ),
      ],
    );
  }

  Widget statCard(
    ProfileViewModel model, {
    required String title,
    required String value,
    required String icon,
  }) {
    return Expanded(
      child: Container(
        padding: context.paddingNormalAll,
        decoration: BoxDecoration(
          color: context.colors.secondaryContainer.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              padding: context.paddingNormalAll,
              decoration: BoxDecoration(
                color: context.colors.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Text(icon, style: context.textTheme.titleLarge),
            ).pb(24),
            Text(
              value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ).pb(4),
            Text(
              title,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget pricingCard(Subscription subscriptionList) {
    return Container(child: Text("data"));
  }
}

class SubscriptionCard extends StatelessWidget {
  final Subscription subscription;

  const SubscriptionCard({Key? key, required this.subscription})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subscription.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            subscription.description,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              ...subscription.benefits.map(
                (b) =>
                    Container(child: Row(children: [Text('✅').pr(8), Text(b)])),
              ),
              ...subscription.limitations.map(
                (l) =>
                    Container(child: Row(children: [Text('⬜').pr(8), Text(l)])),
              ),
            ].divide(Spacing.vertical(8)),
          ),
          Text(
            '₹${subscription.price}/lifetime',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ).pt(16),
        ],
      ),
    );
  }
}
