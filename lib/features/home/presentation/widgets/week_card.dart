import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/home/domain/home_insights.dart';
import 'package:kuber/features/home/presentation/widgets/home_card.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:shadcn_chart/shadcn_chart.dart';

/// Spending over the last seven days, with the biggest day called out.
class WeekCard extends StatelessWidget {
  const WeekCard({super.key, required this.days});

  final List<DaySpend> days;

  @override
  Widget build(BuildContext context) {
    final total = days.fold(Money.zero, (sum, d) => sum + d.amount);
    final biggest = days.reduce((a, b) => b.amount > a.amount ? b : a);
    return HomeCard(
      title: 'Last 7 days',
      children: [
        HomeAmount(total.toWholeAmount),
        Text(
          '🔥 Biggest day: ${DateFormat.EEEE().format(biggest.day)}, '
          '${biggest.amount.toWholeAmount}',
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        WeekChart(days: days, biggest: biggest),
      ],
    );
  }
}

/// One bar per day, oldest first, with the biggest day in the accent color.
class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.days, required this.biggest});

  final List<DaySpend> days;
  final DaySpend biggest;

  @override
  Widget build(BuildContext context) {
    final dayName = DateFormat.EEEE();
    return Semantics(
      image: true,
      label: [
        for (final day in days)
          '${dayName.format(day.day)}, ${day.amount.toWholeAmount}',
      ].join('. '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 160,
          child: ShadcnChartView(
            loadingBuilder: (_) => const SizedBox.shrink(),
            data: CategoryBarChartData(
              bare: true,
              animate: !reduceMotion(context),
              showGrid: false,
              tickLength: 3,
              tooltip: const ChartTooltipOptions(
                valuePrefix: '₹',
                locale: 'en-IN',
              ),
              series: [
                ChartSeries(
                  key: 'spent',
                  label: 'Spent',
                  color: context.colors.onSurface.withValues(alpha: 0.24),
                ),
              ],
              data: [
                for (final day in days)
                  CategorySeriesPoint(
                    category: dayName.format(day.day),
                    values: {'spent': day.amount.rupees.round()},
                    color:
                        day == biggest ? context.colors.primaryContainer : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
