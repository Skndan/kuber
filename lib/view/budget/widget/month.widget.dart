import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Created by Balaji Malathi on 4/28/2025 at 12:06.
class BudgetMonthNavigator extends StatefulWidget {
  final ValueChanged<DateTime> onMonthChanged;

  const BudgetMonthNavigator({
    super.key,
    required this.onMonthChanged,
  });

  @override
  State<BudgetMonthNavigator> createState() => _BudgetMonthNavigatorState();
}

class _BudgetMonthNavigatorState extends State<BudgetMonthNavigator> {
  late DateTime _currentMonth;
  final _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      1,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _changeMonth(int delta) {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + delta,
        1,
      );
      widget.onMonthChanged(_currentMonth);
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
            borderRadius: BorderRadius.circular(16)
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _changeMonth(-1),
              ),
              Text(
                DateFormat('MMMM yyyy').format(_currentMonth),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: _currentMonth == DateTime(
                  DateTime.now().year,
                  DateTime.now().month,
                  1,
                ) ? null : () => _changeMonth(1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
