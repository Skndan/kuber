import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Created by Balaji Malathi on 4/27/2025 at 12:26.

class AmountWidget extends StatelessWidget {
  final String amountString;
  final TextStyle? mainTextStyle;
  final TextStyle? subTextStyle;
  final Color? textColor;

  const AmountWidget({
    super.key,
    required this.amountString,
    this.mainTextStyle,
    this.subTextStyle,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final parts = amountString.split('.');
    final hasDecimal = parts.length > 1;

    TextStyle? mainTextStyle_ = mainTextStyle ?? context.textTheme.titleLarge;
    TextStyle? subTextStyle_ = subTextStyle ?? context.textTheme.titleSmall;

    Color color = textColor ?? context.colors.onSurface;

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: parts[0],
            style: mainTextStyle_?.copyWith(fontWeight: FontWeight.w600, color: color),
          ),
          if (hasDecimal)
            TextSpan(
              text: '.${parts[1]}',
              style: subTextStyle_?.copyWith(
                fontWeight: FontWeight.w600,
                color: color.withValues(alpha: 0.5),
              ),
            ),
        ],
      ),
    );
  }
}
