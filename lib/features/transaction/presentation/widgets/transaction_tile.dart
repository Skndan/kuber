import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/features/transaction/presentation/transfer_form.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

import 'package:kuber/product/components/ui/amount.widget.dart';

/// Created by Balaji Malathi on 4/25/2025 at 22:34.
class TransactionTile extends StatelessWidget {
  final Transaction transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    String title = "", subtitle = "";

    List<String> buffer = [];

    String descriptionIcon = "📃";
    String paymentIcon = "💰";

    Transaction tx = transaction;
    Category? cd = transaction.category;
    final transfer = tx.kind == TransactionKind.transfer;

    title = transfer ? transferLabel(tx) : (tx.merchant ?? cd?.name ?? '');

    buffer.add(transaction.createdAt.timeAgo());
    buffer.add(tx.description == null ? '' : descriptionIcon);

    Color textColor = Theme.of(context).colorScheme.onSurface;

    if (transfer) {
      textColor = context.colors.onSurface;
    } else {
      switch (cd?.type) {
        case CategoryType.debit:
          textColor = Colors.red;
          break;
        case null:
          textColor = Colors.red;
          break;
        case CategoryType.credit:
          textColor = Colors.green;
          break;
        case CategoryType.savings:
          textColor = Colors.amber;
          break;
        case CategoryType.investment:
          textColor = Colors.amber;
          break;
        case CategoryType.debt:
          textColor = Colors.red;
          break;
      }
      if (tx.kind == TransactionKind.refund) textColor = Colors.green;
    }

    switch (tx.paymentMode) {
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

    buffer.add(paymentIcon);

    subtitle = buffer
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .join(' • ');

    return ListTile(
      leading: Hero(
        tag: tx.id.toString(),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Color(cd?.color ?? 0xFF9E9E9E).withValues(alpha: 0.2),
          ),
          child: Text(
            transfer ? '🔁' : (cd?.icon ?? '•'),
            style: context.textTheme.titleLarge,
          ),
        ),
      ),
      title: Text(title, style: context.textTheme.titleMedium),
      subtitle: Text(subtitle, style: context.textTheme.titleSmall),
      trailing: AmountWidget(
        amountString: tx.amount.toAmount,
        textColor: textColor,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: () {
        context.push(Routes.transactionDetail, extra: transaction);
      },
    );
  }
}
