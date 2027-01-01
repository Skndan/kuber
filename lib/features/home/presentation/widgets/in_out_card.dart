import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/home/presentation/widgets/home_card.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:shadcn_chart/shadcn_chart.dart';

/// This month's income against its spending, then the months before it.
class InOutCard extends StatelessWidget {
  const InOutCard({super.key, required this.months});

  /// Oldest first, ending with this month.
  final List<MonthFlow> months;

  @override
  Widget build(BuildContext context) {
    final (start: _, :income, :spent) = months.last;
    final left = income - spent;
    final out = (
      background: context.colors.errorContainer,
      foreground: context.colors.onErrorContainer,
    );
    return HomeCard(
      title: 'In and out this month',
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _side(context, '⬇️ In', income, context.lime)),
            const SizedBox(width: 8),
            Expanded(child: _side(context, '⬆️ Out', spent, out)),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          income == Money.zero
              ? 'No income added yet this month'
              : left < Money.zero
              ? '⚠️ ${(-left).toWholeAmount} more out than in'
              : '💚 ${left.toWholeAmount} left after spending',
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: 20),
        Text('Last 6 months', style: context.textTheme.titleMedium),
        const SizedBox(height: 8),
        MonthsChart(months: months),
      ],
    );
  }

  Widget _side(
    BuildContext context,
    String label,
    Money amount,
    CardColors card,
  ) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: card.background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.titleMedium?.copyWith(
            color: card.foreground,
          ),
        ),
        HomeAmount(amount.toWholeAmount, color: card.foreground),
      ],
    ),
  );
}

/// An income bar beside a spending bar for each month, oldest first.
class MonthsChart extends StatelessWidget {
  const MonthsChart({super.key, required this.months});

  final List<MonthFlow> months;

  @override
  Widget build(BuildContext context) {
    final monthName = DateFormat.MMMM();
    return Semantics(
      image: true,
      label: [
        for (final month in months)
          '${monthName.format(month.start)}, '
              '${month.income.toWholeAmount} in, '
              '${month.spent.toWholeAmount} out',
      ].join('. '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 200,
          child: ShadcnChartView(
            loadingBuilder: (_) => const SizedBox.shrink(),
            data: CategoryBarChartData(
              bare: true,
              animate: !reduceMotion(context),
              tickLength: 3,
              showLegend: true,
              tooltip: const ChartTooltipOptions(
                valuePrefix: '₹',
                locale: 'en-IN',
              ),
              // The tile colors are too pale for thin bars on this card.
              series: [
                ChartSeries(
                  key: 'income',
                  label: 'In',
                  color: context.colors.tertiary,
                ),
                ChartSeries(
                  key: 'spent',
                  label: 'Out',
                  color: context.colors.error,
                ),
              ],
              data: [
                for (final month in months)
                  CategorySeriesPoint(
                    category: monthName.format(month.start),
                    values: {
                      'income': month.income.rupees.round(),
                      'spent': month.spent.rupees.round(),
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
