import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/features/home/presentation/home_viewmodel.dart';
import 'package:kuber/features/home/presentation/widgets/card_widget.dart';
import 'package:kuber/features/home/presentation/widgets/missed_days_note.dart';
import 'package:kuber/features/home/presentation/widgets/plan_card.dart';
import 'package:kuber/features/home/presentation/widgets/recent_transaction.dart';
import 'package:kuber/features/home/presentation/widgets/setup_checklist.dart';
import 'package:kuber/features/home/presentation/widgets/spend_breakdown.dart';

/// Created by Balaji Malathi on 4/18/2025 at 22:23.
class HomeView extends StatefulWidget {
  final VoidCallback onTap;

  const HomeView({super.key, required this.onTap});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends BaseState<HomeView, HomeViewModel> {
  Future<void> _onChecklist(String label) async {
    switch (label) {
      case 'Build my plan':
        await model.startPlanQuiz();
        if (mounted) context.go(Routes.onboarding);
      case 'Add an account':
        if (mounted) context.push(Routes.accountForm);
      case 'Set a budget':
        if (mounted) context.push(Routes.budgetForm);
      case 'Log an expense':
        if (mounted) context.push(Routes.transactionForm);
      case 'Turn on a reminder':
        if (mounted) context.push(Routes.profileSettings);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (model.displayName != null && model.displayName!.isNotEmpty)
              Text(
                'Hi, ${model.displayName}👋',
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ).phv(16, 0).pt(16),
            if (model.plan case final plan?)
              PlanCard(plan: plan, loggedOnFocus: model.loggedOnFocus),
            if (model.showChecklist)
              SetupChecklist(
                items: [
                  for (final label in model.missingChecklist)
                    (label: label, onTap: () => _onChecklist(label)),
                ],
                onDismiss: model.dismissChecklist,
              ),
            if (model.showMissedDays)
              MissedDaysNote(
                since: model.missedSince,
                onLog: () => context.push(Routes.transactionForm),
                onSpentNothing: model.markSpentNothing,
                onDismiss: model.hideMissedDays,
              ),
            CardWidget(),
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
                            minimumSize: WidgetStateProperty.all(Size(64, 40)),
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
                    RecentTransaction(transactions: model.recentTransactions),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'This month',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SpendBreakdown(rows: model.breakdown),
              ].divide(Spacing.vertical(24)),
            ).pb(16),
          ],
        ),
      ),
    );
  }
}
