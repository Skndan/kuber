import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/steps/accounts_step.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

class FirstExpenseStep extends StatefulWidget {
  const FirstExpenseStep({
    super.key,
    required this.categories,
    required this.accounts,
    required this.expense,
    required this.onChanged,
  });

  final List<Category> categories;
  final List<StarterAccount> accounts;
  final FirstExpense? expense;
  final ValueChanged<FirstExpense> onChanged;

  @override
  State<FirstExpenseStep> createState() => _FirstExpenseStepState();
}

class _FirstExpenseStepState extends State<FirstExpenseStep> {
  late final TextEditingController _amount;
  late String? _category;
  late StarterAccount? _account;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(text: widget.expense?.amount.toInput ?? '');
    _category = widget.expense?.category ?? widget.categories.firstOrNull?.name;
    _account = widget.expense?.account ?? widget.accounts.firstOrNull;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _commit() {
    final amount = Money.tryParse(_amount.text);
    final category = _category;
    final account = _account;
    if (amount == null || category == null || account == null) return;
    widget.onChanged((
      amount: amount,
      category: category,
      account: account,
      at: DateTime.now(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          'What did you last spend on?',
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 16),
        KeypadField(
          mode: KeypadMode.money,
          controller: _amount,
          formatters: [MoneyInputFormatter()],
          decoration: const InputDecoration(labelText: 'Amount'),
          onChanged: (_) => _commit(),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in widget.categories)
              ChoiceChip(
                avatar: Text(category.icon.isEmpty ? '•' : category.icon),
                label: Text(category.name),
                selected: category.name == _category,
                onSelected: (_) {
                  setState(() => _category = category.name);
                  _commit();
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final account in widget.accounts)
              ChoiceChip(
                avatar: Text(starterAccountEmoji[account]!),
                label: Text(starterAccountLabels[account]!),
                selected: account == _account,
                onSelected: (_) {
                  setState(() => _account = account);
                  _commit();
                },
              ),
          ],
        ),
        if (widget.expense != null) ...[
          const SizedBox(height: 16),
          const Text("That's one payment you won't lose track of."),
        ],
      ],
    );
  }
}
