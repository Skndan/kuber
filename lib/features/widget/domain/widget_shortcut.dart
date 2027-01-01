import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/account.schema.dart';

/// Most shortcuts the home-screen widget can show.
const maxWidgetShortcuts = 4;

/// Longest label that still fits a widget button.
const maxWidgetShortcutLabel = 20;

/// A cash expense the home-screen widget can log in one tap.
class WidgetShortcut {
  const WidgetShortcut({
    required this.id,
    required this.label,
    required this.amount,
    required this.categoryId,
    required this.accountId,
  });

  /// Throws [FormatException] when the label or amount cannot be shown.
  factory WidgetShortcut.validated({
    required String id,
    required String label,
    required Money amount,
    required String categoryId,
    required String accountId,
  }) {
    final trimmed = label.trim();
    if (trimmed.isEmpty || trimmed.length > maxWidgetShortcutLabel) {
      throw const FormatException('Enter a short label');
    }
    if (!(amount > Money.zero)) {
      throw const FormatException('Amount must be greater than zero');
    }
    if (categoryId.isEmpty || accountId.isEmpty) {
      throw const FormatException('Category and account are required');
    }
    return WidgetShortcut(
      id: id,
      label: trimmed,
      amount: amount,
      categoryId: categoryId,
      accountId: accountId,
    );
  }

  factory WidgetShortcut.fromJson(Map<String, dynamic> json) =>
      WidgetShortcut.validated(
        id: json['id'] as String,
        label: json['label'] as String,
        amount: Money(json['amount'] as int),
        categoryId: json['categoryId'] as String,
        accountId: json['accountId'] as String,
      );

  final String id;
  final String label;
  final Money amount;
  final String categoryId;
  final String accountId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'amount': amount.paise,
    'categoryId': categoryId,
    'accountId': accountId,
  };

  /// Same cash expense, ignoring the shortcut id.
  bool sameEntry(WidgetShortcut other) =>
      label == other.label &&
      amount == other.amount &&
      categoryId == other.categoryId &&
      accountId == other.accountId;
}

/// True for a Cash account, by starter type id or name.
bool isCashAccount(Account account) =>
    account.accountType?.id == 2 || account.accountType?.name == 'Cash';
