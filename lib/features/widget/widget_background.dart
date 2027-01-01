import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:kuber/app/refresh_on_resume.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/features/account/data/drift_account_repository.dart';
import 'package:kuber/features/budget/data/drift_budget_repository.dart';
import 'package:kuber/features/budget/data/notification_budget_alert_notifier.dart';
import 'package:kuber/features/budget/data/prefs_budget_alert_log.dart';
import 'package:kuber/features/budget/domain/check_budget_alerts_use_case.dart';
import 'package:kuber/features/budget/domain/ensure_budget_periods_use_case.dart';
import 'package:kuber/features/budget/domain/get_active_budgets_use_case.dart';
import 'package:kuber/features/category/data/drift_category_repository.dart';
import 'package:kuber/features/profile/data/prefs_settings_repository.dart';
import 'package:kuber/features/session/data/prefs_session_repository.dart';
import 'package:kuber/features/transaction/data/drift_transaction_repository.dart';
import 'package:kuber/features/transaction/domain/create_transactions_use_case.dart';
import 'package:kuber/features/widget/data/home_widget_plugin_publisher.dart';
import 'package:kuber/features/widget/data/prefs_widget_shortcut_repository.dart';
import 'package:kuber/features/widget/domain/log_widget_shortcut_use_case.dart';
import 'package:kuber/features/widget/domain/sync_home_widget_use_case.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/product/db/app_database.dart';
import 'package:kuber/product/analytics/analytics_event.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/service/consent.service.dart';
import 'package:kuber/product/service/notification.service.dart';

/// Parses a widget tap and logs the shortcut id when the URI is `kuber://log`.
Future<void> handleWidgetUri(
  Uri? uri, {
  required Future<void> Function(String id) log,
}) async {
  if (uri == null || uri.host != 'log') return;
  final id = uri.queryParameters['id'];
  if (id == null || id.isEmpty) return;
  await log(id);
}

Future<void> _last = Future.value();

/// Runs taps one at a time, so a quick second tap sees what the first saved.
Future<void> runInOrder(Future<void> Function() job) {
  final next = _last.then((_) => job());
  _last = next.catchError((Object _) {});
  return next;
}

/// Called from the Android widget without opening the Flutter UI.
@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalManager.preferencesInit();
  await runInOrder(() async {
    // This isolate outlives a tap, so its values may be older than the app's.
    await LocalManager.instance.reload();
    await handleWidgetUri(uri, log: _logShortcut);
  });
}

/// What the notification says once [shortcut] is saved.
({String title, String body}) savedMessage(
  WidgetShortcut shortcut,
  DateTime at,
) => (
  title: '₹${shortcut.amount.toInput} added for ${shortcut.label}',
  body: 'Cash expense, ${DateFormat.jm().format(at)}',
);

/// The expense is already saved, so a blocked notification is not a failure.
Future<void> _notifySaved(WidgetShortcut shortcut, DateTime at) async {
  final message = savedMessage(shortcut, at);
  try {
    await NotificationService.instance.showCashSaved(
      title: message.title,
      body: message.body,
    );
  } catch (error) {
    AppLog.error('widget', 'notification failed: $error');
  }
}

Future<void> _logShortcut(String id) async {
  final db = await AppDatabase.open();
  final prefs = LocalManager.instance;
  final session = PrefsSessionRepository(prefs);
  final shortcuts = PrefsWidgetShortcutRepository(prefs);
  final publisher = HomeWidgetPluginPublisher();
  final sync = SyncHomeWidgetUseCase(
    shortcuts: shortcuts,
    categories: DriftCategoryRepository(db),
    session: session,
    publisher: publisher,
  );
  try {
    final accounts = DriftAccountRepository(db);
    final categories = DriftCategoryRepository(db);
    final transactions = DriftTransactionRepository(db);
    final budgets = DriftBudgetRepository(db);
    final settings = PrefsSettingsRepository(prefs);
    final ensurePeriods = EnsureBudgetPeriodsUseCase(
      budgets: budgets,
      settings: settings,
      runInTransaction: db.transaction,
    );
    try {
      await ConsentService.instance.init();
      await NotificationService.instance.initializeInBackground();
    } catch (_) {}
    final create = CreateTransactionsUseCase(
      transactions: transactions,
      accounts: accounts,
      ensurePeriods: ensurePeriods,
      session: session,
      runInTransaction: db.transaction,
      checkBudgetAlerts: CheckBudgetAlertsUseCase(
        settings: settings,
        activeBudgets: GetActiveBudgetsUseCase(
          budgets: budgets,
          transactions: transactions,
          ensurePeriods: ensurePeriods,
          session: session,
        ),
        alerts: NotificationBudgetAlertNotifier(NotificationService.instance),
        log: PrefsBudgetAlertLog(prefs),
      ),
    );
    final saved = await LogWidgetShortcutUseCase(
      shortcuts: shortcuts,
      accounts: accounts,
      categories: categories,
      session: session,
      createTransactions: create,
    )(id);
    if (saved == null) {
      await sync();
      return;
    }
    notifyAppOfWidgetSave();
    await AnalyticsService.enqueue(AnalyticsEvent.expenseAdded, {
      'source': 'widget',
    });
    final now = DateTime.now();
    await sync(status: '${saved.label} saved, ${DateFormat.jm().format(now)}');
    await _notifySaved(saved, now);
  } on FormatException catch (error) {
    await sync(status: error.message, failed: true);
  } catch (_) {
    await sync(status: 'Could not save', failed: true);
  } finally {
    await db.close();
  }
}
