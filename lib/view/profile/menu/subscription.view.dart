import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/button_tab.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/product/components/ui/subscription.cta.dart';
import 'package:lottie/lottie.dart';

import '../../../product/data/subscription.dart';

/// Created by Balaji Malathi on 5/8/2025 at 17:29.
class SubscriptionView extends StatefulWidget {
  const SubscriptionView({super.key});

  @override
  State<SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState extends State<SubscriptionView>
    with SingleTickerProviderStateMixin {
  late TabController _controller;

  @override
  void initState() {
    _controller = TabController(vsync: this, length: 2);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Subscription')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "✨ Your Plan: Free",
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
                Theme.of(context).colorScheme.secondaryContainer,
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
            tabs: [Tab(text: "✨ Free"), Tab(text: "🌟 Premium")],
          ).pltrb(16, 0, 16, 16),
          Expanded(
            child: TabBarView(
              controller: _controller,
              children: [
                SubscriptionCard(subscription: subscriptionList[0]),
                SubscriptionCard(subscription: subscriptionList[1]),
              ],
            ),
          ),
          SubscriptionCta(),
        ],
      ),
    );
  }
}

class SubscriptionCard extends StatelessWidget {
  final Subscription subscription;

  const SubscriptionCard({super.key, required this.subscription});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                    Row(children: [Text('✅').pr(8), Text(b)]),
              ),
              ...subscription.limitations.map(
                (l) =>
                    Row(children: [Text('⬜').pr(8), Text(l)]),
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
