import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/transaction/domain/transaction_draft.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/features/widget/domain/widget_shortcut_repository.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:kuber/product/db/schema/transaction_kind.dart';

/// Same shortcut tapped twice in this window is ignored.
const widgetTapDebounce = Duration(milliseconds: 1500);

/// Saves the pinned cash expense for [shortcutId].
class LogWidgetShortcutUseCase {
  LogWidgetShortcutUseCase({
    required WidgetShortcutRepository shortcuts,
    required AccountRepository accounts,
    required CategoryRepository categories,
    required SessionRepository session,
    required CreateTransactionsUseCase createTransactions,
    DateTime Function()? clock,
  }) : _shortcuts = shortcuts,
       _accounts = accounts,
       _categories = categories,
       _session = session,
       _createTransactions = createTransactions,
       _clock = clock ?? DateTime.now;

  final WidgetShortcutRepository _shortcuts;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final SessionRepository _session;
  final CreateTransactionsUseCase _createTransactions;
  final DateTime Function() _clock;

  /// Returns the shortcut that was saved, or null when the tap was ignored.
  Future<WidgetShortcut?> call(String shortcutId) async {
    if (!_session.isLoggedIn) {
      throw const FormatException('Finish setup in Kuber');
    }
    final shortcut =
        _shortcuts.load().where((item) => item.id == shortcutId).firstOrNull;
    if (shortcut == null) {
      throw const FormatException('Shortcut not found');
    }
    if (_isRepeat(shortcutId)) return null;

    final userId = _session.userId;
    final account =
        (await _accounts.getAll(
          userId,
        )).where((item) => item.id == shortcut.accountId).firstOrNull;
    if (account == null || !isCashAccount(account)) {
      throw const FormatException('Choose a Cash account');
    }
    final category =
        (await _categories.getAll(
          userId,
        )).where((item) => item.id == shortcut.categoryId).firstOrNull;
    if (category == null || category.type != CategoryType.debit) {
      throw const FormatException('Choose a spending category');
    }

    await _createTransactions([
      TransactionDraft(
        accountId: shortcut.accountId,
        categoryId: shortcut.categoryId,
        amount: shortcut.amount,
        createdAt: _clock(),
        kind: TransactionKind.expense,
        description: shortcut.label,
        merchant: shortcut.label,
        paymentMode: 'Cash',
      ),
    ]);
    await _shortcuts.setLastTap(
      '$shortcutId|${_clock().millisecondsSinceEpoch}',
    );
    return shortcut;
  }

  bool _isRepeat(String shortcutId) {
    final raw = _shortcuts.lastTap;
    final split = raw.split('|');
    if (split.length != 2 || split[0] != shortcutId) return false;
    final previous = int.tryParse(split[1]);
    if (previous == null) return false;
    final elapsed = _clock().millisecondsSinceEpoch - previous;
    return elapsed >= 0 && elapsed < widgetTapDebounce.inMilliseconds;
  }
}
