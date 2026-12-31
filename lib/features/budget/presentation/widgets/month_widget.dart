import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/budget/domain/budget_period.dart';

/// Created by Balaji Malathi on 4/28/2025 at 12:06.
class BudgetMonthNavigator extends StatefulWidget {
  final ValueChanged<DateTime> onMonthChanged;
  final int monthStartDay;

  const BudgetMonthNavigator({
    super.key,
    required this.onMonthChanged,
    required this.monthStartDay,
  });

  @override
  State<BudgetMonthNavigator> createState() => _BudgetMonthNavigatorState();
}

class _BudgetMonthNavigatorState extends State<BudgetMonthNavigator> {
  late BudgetPeriod _range;
  final _pageController = PageController();

  BudgetPeriod get _currentRange =>
      budgetPeriodRange(
        'monthly',
        DateTime.now(),
        monthStartDay: widget.monthStartDay,
      )!;

  @override
  void initState() {
    super.initState();
    _range = _currentRange;
  }

  @override
  void didUpdateWidget(BudgetMonthNavigator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.monthStartDay != widget.monthStartDay) {
      _range = _currentRange;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _changeMonth(int delta) {
    setState(() {
      final nextStart = DateTime(
        _range.start.year,
        _range.start.month + delta,
        _range.start.day,
      );
      _range =
          budgetPeriodRange(
            'monthly',
            nextStart,
            monthStartDay: widget.monthStartDay,
          )!;
      widget.onMonthChanged(_range.start);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Month Navigation Header
        Container(
          // padding: context.paddingNormalVertical,
          margin: context.paddingHighAll,
          decoration: BoxDecoration(
            color: context.colors.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _changeMonth(-1),
              ),
              Text(
                '${DateFormat('d MMM').format(_range.start)} – '
                '${DateFormat('d MMM yyyy').format(_range.end)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed:
                    _range.start == _currentRange.start
                        ? null
                        : () => _changeMonth(1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
