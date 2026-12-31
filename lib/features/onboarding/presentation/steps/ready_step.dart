import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/components/motion/coin_burst.dart';

class ReadyStep extends StatelessWidget {
  const ReadyStep({
    super.key,
    required this.budget,
    required this.expense,
    required this.onOpen,
  });

  final Money? budget;
  final Money? expense;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Day 1 of your plan is done',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 80, child: CoinBurst()),
        if (budget != null) Text('Monthly budget ${budget!.toWholeAmount}'),
        if (expense != null) Text('First expense ${expense!.toWholeAmount}'),
        const Spacer(),
        FilledButton(onPressed: onOpen, child: const Text('Open Kuber')),
      ],
    );
  }
}
