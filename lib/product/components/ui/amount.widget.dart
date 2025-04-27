import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Created by Balaji Malathi on 4/27/2025 at 12:26.

class AmountWidget extends StatelessWidget {
  final String amountString;
  final bool showCurrencySymbol;

  const AmountWidget({
    super.key,
    required this.amountString,
    this.showCurrencySymbol = true,
  });

  @override
  Widget build(BuildContext context) {
    final parsedAmount = amountString.replaceAll(RegExp(r'[^0-9.]'), '');
    final parts = parsedAmount.split('.');
    final hasDecimal = parts.length > 1;
    final currencySymbol = amountString.replaceAll(RegExp(r'[0-9.]'), '');

    return RichText(
      text: TextSpan(
        style: TextStyle(fontFamily: 'Roboto'),
        children: [
          if (showCurrencySymbol && currencySymbol.isNotEmpty)
            TextSpan(
              text: currencySymbol,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: context.colors.onSurface,
              ),
            ),
          TextSpan(
            text: parts[0],
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (hasDecimal)
            TextSpan(
              text: '.${parts[1]}',
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: context.colors.onSurface.withOpacity(0.5),
              ),
            ),
        ],
      ),
    );
  }
}
