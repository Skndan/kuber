import 'package:flutter/material.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';

class AccountsStep extends StatelessWidget {
  const AccountsStep({
    super.key,
    required this.accounts,
    required this.onToggle,
    required this.onAmount,
  });

  final Map<StarterAccount, Money> accounts;
  final ValueChanged<StarterAccount> onToggle;
  final void Function(StarterAccount account, Money amount) onAmount;

  static const _labels = {
    StarterAccount.cash: 'Cash',
    StarterAccount.bank: 'Bank account',
    StarterAccount.wallet: 'UPI wallet',
    StarterAccount.card: 'Credit card',
  };

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          'Where do you keep your money?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        for (final type in StarterAccount.values) ...[
          CheckboxListTile(
            value: accounts.containsKey(type),
            title: Text(_labels[type]!),
            onChanged: (_) => onToggle(type),
          ),
          if (accounts.containsKey(type))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextFormField(
                initialValue:
                    accounts[type] == Money.zero ? '' : accounts[type]!.toInput,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText:
                      type == StarterAccount.card
                          ? 'Amount due'
                          : 'Balance now',
                ),
                onChanged: (value) {
                  final parsed = Money.tryParse(value) ?? Money.zero;
                  onAmount(type, parsed);
                },
              ),
            ),
        ],
      ],
    );
  }
}
