import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

class CountUpAmount extends StatelessWidget {
  const CountUpAmount({super.key, required this.monthly, required this.yearly});

  final Money monthly;
  final Money yearly;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CountLine(amount: monthly, style: style),
        _CountLine(amount: yearly, style: style),
      ],
    );
  }
}

class _CountLine extends StatelessWidget {
  const _CountLine({required this.amount, this.style});

  final Money amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) {
      return Text(amount.toWholeAmount, style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: amount.rupees),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Text(Money.rupees(value.round()).toWholeAmount, style: style);
      },
    );
  }
}
