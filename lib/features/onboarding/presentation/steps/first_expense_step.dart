import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/features/onboarding/presentation/steps/accounts_step.dart';
import 'package:kuber/features/onboarding/presentation/widgets/pop_in.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/features/onboarding/presentation/widgets/step_intro.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

/// Log one real payment and see it come off the budget above.
class FirstExpenseStep extends StatefulWidget {
  const FirstExpenseStep({
    super.key,
    required this.categories,
    required this.accounts,
    required this.expense,
    required this.onChanged,
  });

  final List<Category> categories;
  final List<DraftAccount> accounts;
  final FirstExpense? expense;

  /// Gets null when the amount is cleared.
  final ValueChanged<FirstExpense?> onChanged;

  @override
  State<FirstExpenseStep> createState() => _FirstExpenseStepState();
}

class _FirstExpenseStepState extends State<FirstExpenseStep> {
  final _focus = FocusNode();
  final _receiptKey = GlobalKey();
  late final TextEditingController _amount;
  late String? _category;
  late String? _account;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_showReceipt);
    _amount = TextEditingController(text: widget.expense?.amount.toInput ?? '');
    _category = widget.expense?.category ?? widget.categories.firstOrNull?.name;
    final ids = [for (final account in widget.accounts) account.id];
    final paidFrom = widget.expense?.account;
    _account = ids.contains(paidFrom) ? paidFrom : ids.firstOrNull;
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_showReceipt)
      ..dispose();
    _amount.dispose();
    super.dispose();
  }

  void _commit() {
    final amount = Money.tryParse(_amount.text) ?? Money.zero;
    final category = _category;
    final account = _account;
    if (category == null || account == null) return;
    widget.onChanged(
      amount > Money.zero
          ? (
            amount: amount,
            category: category,
            account: account,
            at: DateTime.now(),
          )
          : null,
    );
  }

  /// Brings the receipt into view, unless the user is still typing.
  void _showReceipt() {
    if (_focus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final receipt = _receiptKey.currentContext;
      if (!mounted || receipt == null) return;
      Scrollable.ensureVisible(
        receipt,
        duration:
            reduceMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(
      text,
      style: context.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final expense = widget.expense;
    // Not a lazy list, so the receipt exists before it is scrolled to.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const StepIntro(
            title: 'Add your first expense',
            body:
                'Think of something you paid for. Even a ₹10 chai counts. '
                'It comes off the account you pick.',
          ),
          const SizedBox(height: 16),
          KeypadField(
            mode: KeypadMode.money,
            controller: _amount,
            focusNode: _focus,
            formatters: [MoneyInputFormatter()],
            style: context.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₹',
            ),
            onChanged: (_) => _commit(),
          ),
          _label(context, 'What was it for?'),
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
                    _showReceipt();
                  },
                ),
            ],
          ),
          _label(context, 'Paid from'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final account in widget.accounts)
                ChoiceChip(
                  avatar: Text(starterAccountEmoji[account.type]!),
                  label: Text(accountLabel(account, widget.accounts)),
                  selected: account.id == _account,
                  onSelected: (_) {
                    setState(() => _account = account.id);
                    _commit();
                    _showReceipt();
                  },
                ),
            ],
          ),
          if (expense != null) ...[
            const SizedBox(height: 20),
            KeyedSubtree(key: _receiptKey, child: _receipt(context, expense)),
          ],
        ],
      ),
    );
  }

  Widget _receipt(BuildContext context, FirstExpense expense) {
    final card = context.lime;
    final icon =
        widget.categories
            .where((category) => category.name == expense.category)
            .firstOrNull
            ?.icon ??
        '';
    final account =
        widget.accounts
            .where((account) => account.id == expense.account)
            .firstOrNull;

    return PopIn(
      trigger: (expense.category, expense.account),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: card.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                '${icon.isEmpty ? '🧾' : icon} ${expense.category}',
                expense.amount.toWholeAmount,
                if (account != null) accountLabel(account, widget.accounts),
              ].join(' · '),
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: card.foreground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "That's one payment you won't lose track of.",
              style: context.textTheme.bodyLarge?.copyWith(
                color: card.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
