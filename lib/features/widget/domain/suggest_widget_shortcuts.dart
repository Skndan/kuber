import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/product/db/schema/transaction.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

/// Most history suggestions shown on the widget settings screen.
const maxWidgetSuggestions = 5;

/// Repeated cash expenses that are not already pinned.
List<WidgetShortcut> suggestWidgetShortcuts({
  required List<Transaction> transactions,
  required List<WidgetShortcut> pinned,
}) {
  final groups = <String, _Group>{};
  for (final tx in transactions) {
    if (!_isCashExpense(tx)) continue;
    final label = _label(tx);
    if (label.isEmpty) continue;
    final categoryId = tx.category?.id;
    final accountId = tx.account?.id;
    if (categoryId == null || accountId == null) continue;
    final key = '$label|${tx.amount.paise}|$categoryId|$accountId';
    final group = groups.putIfAbsent(
      key,
      () => _Group(
        label: label,
        amount: tx.amount,
        categoryId: categoryId,
        accountId: accountId,
      ),
    );
    group.count++;
  }

  final ranked =
      groups.values.where((group) => group.count >= 2).toList()
        ..sort((a, b) => b.count.compareTo(a.count));

  return [
    for (final group in ranked)
      if (!_alreadyPinned(group, pinned))
        WidgetShortcut(
          id: newId(),
          label: group.label,
          amount: group.amount,
          categoryId: group.categoryId,
          accountId: group.accountId,
        ),
  ].take(maxWidgetSuggestions).toList();
}

bool _isCashExpense(Transaction tx) {
  if (tx.kind != TransactionKind.expense) return false;
  if (tx.paymentMode == 'Cash') return true;
  final account = tx.account;
  return tx.paymentMode == null && account != null && isCashAccount(account);
}

String _label(Transaction tx) {
  final merchant = tx.merchant?.trim() ?? '';
  if (merchant.isNotEmpty) return _clip(merchant);
  final description = tx.description?.trim() ?? '';
  if (description.isNotEmpty) return _clip(description);
  return _clip(tx.category?.name.trim() ?? '');
}

String _clip(String value) =>
    value.length <= maxWidgetShortcutLabel
        ? value
        : value.substring(0, maxWidgetShortcutLabel);

bool _alreadyPinned(_Group group, List<WidgetShortcut> pinned) => pinned.any(
  (shortcut) =>
      shortcut.label == group.label &&
      shortcut.amount == group.amount &&
      shortcut.categoryId == group.categoryId &&
      shortcut.accountId == group.accountId,
);

class _Group {
  _Group({
    required this.label,
    required this.amount,
    required this.categoryId,
    required this.accountId,
  });

  final String label;
  final Money amount;
  final String categoryId;
  final String accountId;
  int count = 0;
}
