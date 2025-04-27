import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/product/db/dao/transactions.dao.dart';
import 'package:kuber/product/db/db.dart';

import '../../product/components/ui/amount.widget.dart';

/// Created by Balaji Malathi on 4/25/2025 at 22:34.
class TransactionTile extends StatelessWidget {
  final TransactionWithDetails transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    String title = "", subtitle = "";

    List<String> buffer = [];

    String descriptionIcon = "📃";
    String paymentIcon = "💰";

    Transaction tx = transaction.transaction;
    CategoryData? cd = transaction.category;

    title = tx.merchant ?? cd?.name ?? '';

    buffer.add(transaction.transaction.createdAt.timeAgo());
    buffer.add(tx.description == null ? '' : descriptionIcon);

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
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color(transaction.category!.color).withOpacity(0.2),
        ),
        child: Text(
          transaction.category?.icon ?? '',
          style: context.textTheme.titleLarge,
        ),
      ),
      title: Text(title, style: context.textTheme.titleMedium),
      subtitle: Text(subtitle, style: context.textTheme.titleSmall),
      trailing: AmountWidget(
        amountString: '₹10.00',
      ),



      // Text(
      //   transaction.transaction.amount.toAmount,
      //   style: context.textTheme.titleLarge?.copyWith(
      //     fontWeight: FontWeight.w600,
      //   ),
      // ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: () {
        RouterService.instance.pushTo(
          Routes.transactionDetail,
          data: {"transaction": transaction},
        );
      },
    );
  }
}
