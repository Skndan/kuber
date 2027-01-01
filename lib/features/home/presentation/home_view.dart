import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/home/presentation/home_viewmodel.dart';
import 'package:kuber/features/home/presentation/widgets/home_card.dart';
import 'package:kuber/features/home/presentation/widgets/in_out_card.dart';
import 'package:kuber/features/home/presentation/widgets/limits_card.dart';
import 'package:kuber/features/home/presentation/widgets/money_card.dart';
import 'package:kuber/features/home/presentation/widgets/paid_card.dart';
import 'package:kuber/features/home/presentation/widgets/quick_add.dart';
import 'package:kuber/features/home/presentation/widgets/week_card.dart';
import 'package:kuber/features/onboarding/presentation/saving_for_copy.dart';
import 'package:kuber/features/onboarding/presentation/widgets/goal_bar.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';
import 'package:kuber/features/home/presentation/widgets/card_widget.dart';
import 'package:kuber/features/home/presentation/widgets/missed_days_note.dart';
import 'package:kuber/features/home/presentation/widgets/recent_transaction.dart';
import 'package:kuber/features/home/presentation/widgets/setup_checklist.dart';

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
        if (mounted) context.push(Routes.profileNotifications);
    }
  }

  @override
  Widget build(BuildContext context) {
    final month = model.monthRows;
    final week = model.week;
    final months = model.months;
    final setAside = totalSetAside(month);
    final target = model.plan?.savingTarget;
    final merchants = spendByMerchant(month);
    final modes = spendByPaymentMode(month);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (model.displayName != null && model.displayName!.isNotEmpty)
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'Hi, ${model.displayName}',
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Lottie.network(
                    'https://fonts.gstatic.com/s/e/notoemoji/latest/1f44b/lottie.json',
                    width: 28,
                    height: 28,
                    animate: !reduceMotion(context),
                    errorBuilder:
                        (context, error, stackTrace) =>
                            const Text('👋', style: TextStyle(fontSize: 22)),
                  ),
                ],
              ).pltrb(16, 0, 16, 8),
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
            QuickAdd(
              onExpense: () => context.push(Routes.transactionForm),
              onIncome:
                  () => context.push(
                    Routes.transactionForm,
                    extra: TransactionKind.income,
                  ),
              onTransfer: () => context.push(Routes.transferForm),
            ).pltrb(16, 16, 16, 12),
            Column(
              children: [
                // Most often needed first: today, then this week, then the month.
                if (model.limits.isNotEmpty)
                  LimitsCard(
                    limits: model.limits,
                    onTap: () => context.go(Routes.budget),
                  ).phv(16, 0),
                // With nothing logged, the poster already asks for an expense.
                if (model.transactionList.isNotEmpty)
                  Column(
                    key: const ValueKey('recent'),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Recent transactions",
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
                      RecentTransaction(transactions: model.recentTransactions),
                    ],
                  ),
                if (model.accountList.isNotEmpty)
                  MoneyCard(
                    accounts: model.accountList,
                    spent: totalSpend(month),
                    onTap: () => context.go(Routes.accounts),
                  ).phv(16, 0),
                if (week.any((day) => day.amount > Money.zero))
                  WeekCard(days: week).phv(16, 0),
                // if (model.transactionsLoaded)
                //   // Keeps its place when a section above it loads later, so
                //   // the opening does not play twice.
                //   KeyedSubtree(
                //     key: const ValueKey('month'),
                //     child: MonthPoster(
                //       rows: spendByCategory(month),
                //       watchedArea: model.plan?.focusArea,
                //       watched: model.watchedCategories,
                //       againstLastMonth: model.againstLastMonth,
                //       onLog: () => context.push(Routes.transactionForm),
                //     ).phv(16, 0),
                //   ),
                // Without income this would only repeat the month's spending.
                if (months.any((m) => m.income > Money.zero))
                  InOutCard(months: months).phv(16, 0),
                if (merchants.isNotEmpty || modes.isNotEmpty)
                  PaidCard(merchants: merchants, modes: modes).phv(16, 0),
                if (target != null && month.isNotEmpty)
                  GoalBar(
                    goal: savingForLabel(model.plan?.savingFor),
                    emoji: savingForEmoji(model.plan?.savingFor),
                    freed: setAside,
                    target: target,
                  ).phv(16, 0)
                else if (setAside > Money.zero)
                  HomeCard(
                    title: 'Set aside this month',
                    children: [HomeAmount(setAside.toWholeAmount)],
                  ).phv(16, 0),
              ].divide(Spacing.vertical(12)),
            ).phv(0, 16),
          ],
        ),
      ),
    );
  }
}
