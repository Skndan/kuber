import 'package:flutter/services.dart';

/// Allows up to nine rupee digits and two decimals.
class MoneyInputFormatter extends TextInputFormatter {
  MoneyInputFormatter({bool allowNegative = false})
    : _pattern = RegExp(
        '^${allowNegative ? '-?' : ''}\\d{0,9}(\\.\\d{0,2})?\$',
      );

  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => _pattern.hasMatch(newValue.text) ? newValue : oldValue;
}
