import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/product/components/ui/keypad.dart';

const starterAccountLabels = {
  StarterAccount.cash: 'Cash',
  StarterAccount.bank: 'Bank account',
  StarterAccount.wallet: 'UPI wallet',
  StarterAccount.card: 'Credit card',
};

const starterAccountEmoji = {
  StarterAccount.cash: '💵',
  StarterAccount.bank: '🏦',
  StarterAccount.wallet: '👛',
  StarterAccount.card: '💳',
};

class AccountsStep extends StatefulWidget {
  const AccountsStep({
    super.key,
    required this.accounts,
    required this.onToggle,
    required this.onAmount,
  });

  final Map<StarterAccount, Money> accounts;
  final ValueChanged<StarterAccount> onToggle;
  final void Function(StarterAccount account, Money amount) onAmount;

  @override
  State<AccountsStep> createState() => _AccountsStepState();
}

class _AccountsStepState extends State<AccountsStep> {
  final _controllers = <StarterAccount, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  @override
  void didUpdateWidget(covariant AccountsStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllers();
  }

  void _syncControllers() {
    for (final type in StarterAccount.values) {
      final amount = widget.accounts[type];
      if (amount == null) {
        _controllers.remove(type)?.dispose();
        continue;
      }
      final text = amount == Money.zero ? '' : amount.toInput;
      final controller = _controllers.putIfAbsent(
        type,
        () => TextEditingController(text: text),
      );
      if (controller.text != text &&
          Money.tryParse(controller.text) != amount) {
        controller.text = text;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          'Where do you keep your money?',
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 16),
        for (final type in StarterAccount.values) ...[
          _AccountTile(
            type: type,
            selected: widget.accounts.containsKey(type),
            onTap: () => widget.onToggle(type),
          ),
          if (widget.accounts.containsKey(type))
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
              child: KeypadField(
                mode: KeypadMode.signedMoney,
                controller: _controllers[type],
                formatters: [MoneyInputFormatter(allowNegative: true)],
                decoration: InputDecoration(
                  labelText:
                      type == StarterAccount.card
                          ? 'Amount due'
                          : 'Balance now',
                ),
                onChanged: (value) {
                  widget.onAmount(
                    type,
                    Money.tryParse(value) ?? Money.zero,
                  );
                },
              ),
            )
          else
            const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final StarterAccount type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    starterAccountEmoji[type]!,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    starterAccountLabels[type]!,
                    style: context.textTheme.titleMedium?.copyWith(
                      color:
                          selected
                              ? colors.onPrimaryContainer
                              : colors.onSurface,
                    ),
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color:
                      selected
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
