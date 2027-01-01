import 'package:kuber/features/transaction/presentation/transaction_detail_viewmodel.dart';
import 'package:kuber/product/components/ui/toast.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/components/ui/spacing.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/presentation/transfer_form.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';
import 'package:kuber/core/money/money.dart';

/// Created by Balaji Malathi on 4/26/2025 at 13:02.
class TransactionDetail extends StatelessWidget {
  final Transaction transaction;

  const TransactionDetail({super.key, required this.transaction});

  Future<void> _delete(BuildContext context) async {
    final command = context.read<TransactionDetailViewModel>().delete;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete transaction?'),
            content: const Text(
              'Your account balance and budgets will be updated.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    await command.execute(transaction.id);
    if (!context.mounted) return;
    if (command.completed) {
      showToast('Transaction deleted');
      context.pop();
    } else if (command.error) {
      showToast('Failed to delete transaction');
    }
  }

  @override
  Widget build(BuildContext context) {
    Transaction tx = transaction;
    Category? category = transaction.category;
    Account? account = transaction.account;
    final transfer = tx.kind == TransactionKind.transfer;
    final tint = Color(category?.color ?? 0xFF9E9E9E).withValues(alpha: 0.2);
    final title = transfer ? transferLabel(tx) : (category?.name ?? 'Transaction');
    final icon = transfer ? '🔁' : (category?.icon ?? '•');

    return Scaffold(
      appBar: AppBar(
        title: Text(''),
        backgroundColor: tint,
        actions: [
          IconButton(
            onPressed: () {
              if (transfer) {
                context.pushReplacement(Routes.transferForm, extra: transaction);
              } else {
                context.pushReplacement(
                  Routes.transactionForm,
                  extra: transaction,
                );
              }
            },
            icon: Icon(SolarIconsBold.pen),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => _delete(context),
            icon: Icon(SolarIconsBold.trashBin2),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tint, Colors.transparent],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Column(
                children: [
                  Hero(
                    tag: tx.id.toString(),
                    child: Container(
                      height: 100,
                      width: 100,
                      margin: EdgeInsets.only(top: 16),
                      decoration: BoxDecoration(
                        color: tint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: context.paddingHighAll,
                      child: Center(
                        child: Text(
                          icon,
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    title,
                    style: TextStyle(
                      color: context.colors.onSurface,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ).pt(16),
                ],
              ),

              if (!transfer &&
                  tx.kind == TransactionKind.expense &&
                  (category?.type == CategoryType.debit ||
                      category?.type == CategoryType.debt))
                TextButton(
                  onPressed: () => _recordRefund(context, tx),
                  child: const Text('Record refund'),
                ),
              Text(
                tx.amount.toAmount,
                style: context.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ).phv(0, 24),

              Container(
                padding: context.paddingNormalVertical,
                decoration: BoxDecoration(
                  color: context.colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _row(
                      context,
                      "Account",
                      account == null
                          ? 'No Account'
                          : "${account.accountType?.icon} ${account.name}",
                      "",
                    ),
                    _row(
                      context,
                      "Date",
                      tx.createdAt.readable(),
                      tx.createdAt.toString(),
                    ),
                  ].divide(Divider()),
                ),
              ).pb(16),
              Container(
                padding: context.paddingNormalVertical,
                decoration: BoxDecoration(
                  color: context.colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _row(
                      context,
                      "Merchant",
                      tx.merchant ?? 'No Merchant',
                      tx.merchant,
                    ),
                    _row(
                      context,
                      "Description",
                      tx.description ?? 'No Description',
                      tx.description,
                    ),
                    _row(
                      context,
                      "Payment Type",
                      "${transactionIcon(tx.paymentMode)} ${tx.paymentMode ?? 'No Payment Mode'}",
                      tx.paymentMode,
                    ),
                  ].divide(Divider()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _recordRefund(BuildContext context, Transaction tx) async {
    final controller = TextEditingController();
    final amount = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: SizedBox(
              height: 420,
              child: KeypadHost(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Record refund',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      KeypadField(
                        mode: KeypadMode.money,
                        controller: controller,
                        autofocus: true,
                        formatters: [MoneyInputFormatter()],
                        decoration: const InputDecoration(labelText: 'Amount'),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel'),
                            ),
                          ),
                          Expanded(
                            child: ElevatedButton(
                              onPressed:
                                  () => Navigator.pop(ctx, controller.text),
                              child: const Text('Save'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );
    controller.dispose();
    if (amount == null || amount.trim().isEmpty || !context.mounted) return;
    try {
      await context.read<CreateTransactionsUseCase>()([
        TransactionDraft(
          kind: TransactionKind.refund,
          accountId: tx.account!.id,
          categoryId: tx.category!.id,
          amount: Money.parse(amount),
          createdAt: DateTime.now(),
        ),
      ]);
      if (context.mounted) {
        showToast('Refund recorded');
        context.pop();
      }
    } catch (_) {
      if (context.mounted) showToast('❌ Failed to record refund');
    }
  }

  String transactionIcon(String? tx) {
    String paymentIcon = '';
    switch (tx) {
      case null:
        paymentIcon = '';
        break;
      case 'Cash':
        paymentIcon = '💰';
        break;
      case 'UPI':
        paymentIcon = '📱';
        break;
      case 'Card':
        paymentIcon = '💳';
        break;
      case 'Bank Transfer':
        paymentIcon = '🏦';
        break;
    }

    return paymentIcon;
  }

  Widget _row(
    BuildContext context,
    String label,
    String value,
    String? value2,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colors.onSecondaryContainer,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: context.textTheme.bodyLarge?.copyWith(
              color:
                  value2 == null
                      ? context.colors.onSurfaceVariant
                      : context.colors.onSurface,
              fontWeight: FontWeight.w500,
              fontSize: value2 == null ? 15 : null,
              fontStyle: value2 == null ? FontStyle.italic : null,
            ),
          ),
        ),
      ].divide(Spacing.horizontal(16)),
    ).phv(16, 8);
  }
}
