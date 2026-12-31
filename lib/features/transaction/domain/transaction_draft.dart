import 'package:kuber/core/money/money.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

/// The values needed to create or update a transaction.
class TransactionDraft {
  const TransactionDraft({
    required this.accountId,
    this.categoryId,
    required this.amount,
    required this.createdAt,
    this.kind,
    this.toAccountId,
    this.description,
    this.merchant,
    this.paymentMode,
  });

  /// Throws [FormatException] when the account, category or amount is missing.
  factory TransactionDraft.fromForm(Map<String, dynamic> form) {
    final accountId = form['account'];
    final categoryId = form['category'];
    if (accountId is! String || categoryId is! String) {
      throw const FormatException('Account and category are required');
    }
    return TransactionDraft(
      accountId: accountId,
      categoryId: categoryId,
      amount: Money.parse(form['amount'].toString()),
      createdAt: _parseDate(form['createdAt']),
      description: form['description'] as String?,
      merchant: form['merchant'] as String?,
      paymentMode: form['paymentMode'] as String?,
    );
  }

  final String accountId;
  final String? categoryId;
  final String? toAccountId;
  final TransactionKind? kind;
  final Money amount;
  final DateTime createdAt;
  final String? description;
  final String? merchant;
  final String? paymentMode;

  /// Throws [FormatException] unless the amount is positive.
  void validate() {
    if (!(amount > Money.zero)) {
      throw const FormatException('Amount must be greater than zero');
    }
    if (kind == TransactionKind.transfer) {
      if (toAccountId == null || toAccountId == accountId) {
        throw const FormatException('Choose two different accounts');
      }
    } else if (categoryId == null) {
      throw const FormatException('Category is required');
    }
  }

  static DateTime _parseDate(Object? date) =>
      (date == null ? null : DateTime.tryParse(date.toString())) ??
      DateTime.now();
}
