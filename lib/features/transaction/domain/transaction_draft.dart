/// The values needed to create or update a transaction.
class TransactionDraft {
  const TransactionDraft({
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.createdAt,
    this.description,
    this.merchant,
    this.paymentMode,
  });

  /// Throws [FormatException] when the account, category or amount is missing.
  factory TransactionDraft.fromForm(Map<String, dynamic> form) {
    final accountId = form['account'];
    final categoryId = form['category'];
    if (accountId is! int || categoryId is! int) {
      throw const FormatException('Account and category are required');
    }
    final cleaned = form['amount'].toString().replaceAll(
      RegExp(r'[^0-9.]'),
      '',
    );
    return TransactionDraft(
      accountId: accountId,
      categoryId: categoryId,
      amount: double.parse(cleaned),
      createdAt: _parseDate(form['createdAt']),
      description: form['description'] as String?,
      merchant: form['merchant'] as String?,
      paymentMode: form['paymentMode'] as String?,
    );
  }

  final int accountId;
  final int categoryId;
  final double amount;
  final DateTime createdAt;
  final String? description;
  final String? merchant;
  final String? paymentMode;

  static DateTime _parseDate(Object? date) =>
      (date == null ? null : DateTime.tryParse(date.toString())) ??
      DateTime.now();
}
