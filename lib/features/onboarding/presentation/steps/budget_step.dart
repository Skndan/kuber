import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';

class BudgetStep extends StatefulWidget {
  const BudgetStep({
    super.key,
    required this.amount,
    required this.onChanged,
  });

  final Money amount;
  final ValueChanged<Money> onChanged;

  @override
  State<BudgetStep> createState() => _BudgetStepState();
}

class _BudgetStepState extends State<BudgetStep> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.amount.toInput);
  }

  @override
  void didUpdateWidget(covariant BudgetStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.amount != widget.amount &&
        Money.tryParse(_controller.text) != widget.amount) {
      _controller.text = widget.amount.toInput;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          'Your plan suggests this. Does it look right?',
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 16),
        AnimatedFlipCounter(
          value: widget.amount.rupees,
          prefix: '₹',
          textStyle: context.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
        ),
        Slider(
          min: 0,
          max: 100000,
          value: widget.amount.rupees.clamp(0, 100000),
          onChanged: (value) {
            final amount = Money.rupees(value.round());
            _controller.text = amount.toInput;
            widget.onChanged(amount);
          },
        ),
        KeypadField(
          mode: KeypadMode.money,
          controller: _controller,
          formatters: [MoneyInputFormatter()],
          decoration: const InputDecoration(labelText: 'Monthly budget'),
          onChanged: (value) {
            final parsed = Money.tryParse(value);
            if (parsed != null) widget.onChanged(parsed);
          },
        ),
      ],
    );
  }
}
