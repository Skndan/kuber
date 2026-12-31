import 'package:flutter/material.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

class FirstExpenseStep extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final selectedCategory = expense?.category ?? categories.firstOrNull?.name;
    final selectedAccount = expense?.account ?? accounts.firstOrNull;
    return ListView(
      children: [
        Text(
          'What did you last spend on?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: expense?.amount.toInput ?? '',
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Amount'),
          onChanged: (value) {
            final amount = Money.tryParse(value);
            if (amount == null ||
                selectedCategory == null ||
                selectedAccount == null) {
              return;
            }
            onChanged((
              amount: amount,
              category: selectedCategory,
              account: selectedAccount,
              at: DateTime.now(),
            ));
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final category in categories)
              ChoiceChip(
                label: Text(category.name),
                selected: category.name == selectedCategory,
                onSelected: (_) {
                  if (expense == null || selectedAccount == null) return;
                  onChanged((
                    amount: expense!.amount,
                    category: category.name,
                    account: selectedAccount,
                    at: DateTime.now(),
                  ));
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final account in accounts)
              ChoiceChip(
                label: Text(account.name),
                selected: account == selectedAccount,
                onSelected: (_) {
                  if (expense == null || selectedCategory == null) return;
                  onChanged((
                    amount: expense!.amount,
                    category: selectedCategory,
                    account: account,
                    at: DateTime.now(),
                  ));
                },
              ),
          ],
        ),
        if (expense != null) ...[
          const SizedBox(height: 16),
          const Text("That's one payment you won't lose track of."),
        ],
      ],
    );
  }
}
