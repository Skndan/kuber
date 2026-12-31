import 'package:flutter/material.dart';

/// Status colour for a spent/planned ratio from 0 to 1.
Color budgetProgressColor(BuildContext context, double spentRatio) {
  final colors = Theme.of(context).colorScheme;
  final dark = Theme.of(context).brightness == Brightness.dark;
  if (spentRatio < 0.5) {
    return dark ? const Color(0xFF81C784) : const Color(0xFF2E7D32);
  }
  if (spentRatio < 0.7) {
    return dark ? const Color(0xFFFFD54F) : const Color(0xFFF9A825);
  }
  if (spentRatio < 0.9) {
    return dark ? const Color(0xFFFFB74D) : const Color(0xFFEF6C00);
  }
  return colors.error;
}
