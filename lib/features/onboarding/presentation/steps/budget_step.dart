import 'package:flutter/material.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';

class BudgetStep extends StatelessWidget {
  const BudgetStep({
    super.key,
    required this.amount,
    required this.onChanged,
  });

  final Money amount;
  final ValueChanged<Money> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          'Your plan suggests this. Does it look right?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        AnimatedFlipCounter(
          value: amount.rupees,
          prefix: '₹',
          textStyle: Theme.of(context).textTheme.displaySmall,
        ),
        Slider(
          min: 0,
          max: 100000,
          value: amount.rupees.clamp(0, 100000),
          onChanged: (value) => onChanged(Money.rupees(value.round())),
        ),
        TextFormField(
          initialValue: amount.toInput,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Monthly budget'),
          onChanged: (value) {
            final parsed = Money.tryParse(value);
            if (parsed != null) onChanged(parsed);
          },
        ),
      ],
    );
  }
}
