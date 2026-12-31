import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/features/home/presentation/widgets/stacked_bar.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/core/money/money.dart';

class SpendBreakdown extends StatelessWidget {
  const SpendBreakdown({super.key, required this.rows});

  final List<({Category category, Money amount})> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          alignment: Alignment.center,
          child: const Text('No spending this month yet'),
        ),
      );
    }
    return Column(
      children: [
        StackedBar(
          colors: [
            for (final row in rows) Color(row.category.color | 0xFF000000),
          ],
          values: [for (final row in rows) row.amount.rupees],
        ),
        const SizedBox(height: 8),
        for (final row in rows)
          ListTile(
            dense: true,
            title: Text(row.category.name),
            trailing: Text(row.amount.toWholeAmount),
          ),
      ],
    );
  }
}
