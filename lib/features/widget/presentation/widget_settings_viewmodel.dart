import 'dart:async';

import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/ids/new_id.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/account/domain/account_repository.dart';
import 'package:kuber/features/category/domain/category_repository.dart';
import 'package:kuber/features/session/domain/session_repository.dart';
import 'package:kuber/features/transaction/domain/transaction_repository.dart';
import 'package:kuber/features/widget/domain/home_widget_publisher.dart';
import 'package:kuber/features/widget/domain/suggest_widget_shortcuts.dart';
import 'package:kuber/features/widget/domain/sync_home_widget_use_case.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/features/widget/domain/widget_shortcut_repository.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

class WidgetSettingsViewModel extends BaseModel {
  WidgetSettingsViewModel({
    required WidgetShortcutRepository shortcuts,
    required AccountRepository accounts,
    required CategoryRepository categories,
    required TransactionRepository transactions,
    required SessionRepository session,
    required SyncHomeWidgetUseCase sync,
    required HomeWidgetPublisher publisher,
    Future<bool> Function()? requestNotifications,
  }) : _shortcuts = shortcuts,
       _accounts = accounts,
       _categories = categories,
       _transactions = transactions,
       _session = session,
       _sync = sync,
       _publisher = publisher,
       _requestNotifications = requestNotifications {
    load = bindCommand(Command0(() => guard(_load)));
    save = bindCommand(Command1((draft) => guard(() => _save(draft))));
    delete = bindCommand(Command1((id) => guard(() => _delete(id))));
    pinSuggestion = bindCommand(
      Command1((suggestion) => guard(() => _pin(suggestion))),
    );
    addToHome = bindCommand(Command0(() => guard(_publisher.addToHome)));
    reorder = bindCommand(Command1((move) => guard(() => _reorder(move))));
  }

  final WidgetShortcutRepository _shortcuts;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final TransactionRepository _transactions;
  final SessionRepository _session;
  final SyncHomeWidgetUseCase _sync;
  final HomeWidgetPublisher _publisher;
  final Future<bool> Function()? _requestNotifications;

  late final Command0<void> load;
  late final Command1<void, WidgetShortcutDraft> save;
  late final Command1<void, String> delete;
  late final Command1<void, WidgetShortcut> pinSuggestion;
  late final Command0<void> addToHome;
  late final Command1<void, ({int from, int to})> reorder;

  List<WidgetShortcut> shortcuts = [];
  List<WidgetShortcut> suggestions = [];
  List<Account> cashAccounts = [];
  List<Category> debitCategories = [];
  WidgetPlacement placement = WidgetPlacement.manual;

  /// False until the first read, so the page does not flash its empty state.
  bool loaded = false;

  Category? categoryOf(WidgetShortcut shortcut) =>
      debitCategories.where((c) => c.id == shortcut.categoryId).firstOrNull;

  Account? accountOf(WidgetShortcut shortcut) =>
      cashAccounts.where((a) => a.id == shortcut.accountId).firstOrNull;

  bool get canAdd =>
      cashAccounts.isNotEmpty &&
      debitCategories.isNotEmpty &&
      shortcuts.length < maxWidgetShortcuts;

  Future<void> _load() async {
    final userId = _session.userId;
    shortcuts = _shortcuts.load();
    cashAccounts =
        (await _accounts.getAll(userId)).where(isCashAccount).toList();
    debitCategories =
        (await _categories.getAll(
          userId,
        )).where((category) => category.type == CategoryType.debit).toList();
    final now = DateTime.now();
    final history = await _transactions.getInDays(
      now.subtract(const Duration(days: 90)),
      now,
      userId: userId,
    );
    suggestions = suggestWidgetShortcuts(
      transactions: history,
      pinned: shortcuts,
    );
    placement = await _publisher.placement();
    loaded = true;
    notifyListeners();
  }

  Future<void> _save(WidgetShortcutDraft draft) async {
    final shortcut = WidgetShortcut.validated(
      id: draft.id ?? newId(),
      label: draft.label,
      amount: draft.amount,
      categoryId: draft.categoryId,
      accountId: draft.accountId,
    );
    _requireCashAndDebit(shortcut);
    final next = [...shortcuts];
    final index = next.indexWhere((item) => item.id == shortcut.id);
    if (index >= 0) {
      next[index] = shortcut;
    } else {
      if (next.length >= maxWidgetShortcuts) {
        throw const FormatException('You can pin 4 shortcuts');
      }
      next.add(shortcut);
    }
    await _persist(next);
    unawaited(_askToNotify());
  }

  /// A widget tap confirms itself with a notification. Saying no only loses
  /// that, so it never blocks the shortcut.
  Future<void> _askToNotify() async {
    try {
      await _requestNotifications?.call();
    } catch (error) {
      AppLog.error('widget', 'notification permission failed: $error');
    }
  }

  Future<void> _delete(String id) async {
    await _persist(shortcuts.where((item) => item.id != id).toList());
  }

  Future<void> _pin(WidgetShortcut suggestion) async {
    if (shortcuts.length >= maxWidgetShortcuts) {
      throw const FormatException('You can pin 4 shortcuts');
    }
    await _save(
      WidgetShortcutDraft(
        label: suggestion.label,
        amount: suggestion.amount,
        categoryId: suggestion.categoryId,
        accountId: suggestion.accountId,
      ),
    );
  }

  Future<void> _reorder(({int from, int to}) move) async {
    if (move.from < 0 ||
        move.to < 0 ||
        move.from >= shortcuts.length ||
        move.to >= shortcuts.length) {
      return;
    }
    final next = [...shortcuts];
    final item = next.removeAt(move.from);
    next.insert(move.to, item);
    await _persist(next);
  }

  void _requireCashAndDebit(WidgetShortcut shortcut) {
    if (!cashAccounts.any((account) => account.id == shortcut.accountId)) {
      throw const FormatException('Choose a Cash account');
    }
    if (!debitCategories.any(
      (category) => category.id == shortcut.categoryId,
    )) {
      throw const FormatException('Choose a spending category');
    }
  }

  Future<void> _persist(List<WidgetShortcut> next) async {
    await _shortcuts.save(next);
    await _sync();
    await _load();
  }
}

class WidgetShortcutDraft {
  const WidgetShortcutDraft({
    this.id,
    required this.label,
    required this.amount,
    required this.categoryId,
    required this.accountId,
  });

  final String? id;
  final String label;
  final Money amount;
  final String categoryId;
  final String accountId;
}
