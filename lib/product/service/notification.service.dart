import 'dart:async';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/core/logging/app_log.dart';
import 'package:kuber/product/service/notification_action.dart';

class NotificationService {
  static const int dailyExpenseId = 101;
  static const int testExpenseId = 102;
  static const int budgetAlertId = 201;
  static const int cashSavedId = 301;
  static const String dailyExpenseChannel = 'expense_reminder_channel';
  static const String budgetAlertChannel = 'budget_alert_channel';
  static const String cashSavedChannel = 'cash_saved_channel';

  static final NotificationService instance = NotificationService._internal();

  NotificationService._internal();

  final _taps = StreamController<String>.broadcast();
  final _reminderOpens = StreamController<String>.broadcast();
  String? _pendingRoute;
  String? _pendingReminderAction;
  var _ready = false;
  var _listens = true;

  /// Routes opened from a reminder tap while the app is running.
  Stream<String> get taps => _taps.stream;

  /// `body` or `log_now` when a daily reminder is opened.
  Stream<String> get reminderOpens => _reminderOpens.stream;

  /// Sets up sending from a background isolate. Taps stay with the app, since
  /// only its isolate can open a page.
  Future<void> initializeInBackground() {
    _listens = false;
    return initialize();
  }

  Future<void> initialize() async {
    if (!_ready) {
      await AwesomeNotifications().initialize(null, [
        NotificationChannel(
          channelKey: 'basic_channel',
          channelName: 'Basic Notifications',
          channelDescription: 'Used for general notifications',
          importance: NotificationImportance.High,
        ),
        NotificationChannel(
          channelKey: dailyExpenseChannel,
          channelName: 'Expense Reminders',
          channelDescription: 'Reminds users to record daily expenses',
          importance: NotificationImportance.High,
          channelShowBadge: true,
        ),
        NotificationChannel(
          channelKey: budgetAlertChannel,
          channelName: 'Budget Alerts',
          channelDescription: 'Alert when a budget or category limit is hit',
          importance: NotificationImportance.High,
          channelShowBadge: true,
        ),
        NotificationChannel(
          channelKey: cashSavedChannel,
          channelName: 'Widget expenses',
          channelDescription: 'Confirms an expense saved from the widget',
          importance: NotificationImportance.High,
          playSound: false,
          enableVibration: false,
        ),
      ]);
      _ready = true;
    }

    if (!_listens) return;
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> onActionReceivedMethod(ReceivedAction action) async {
    instance._handleAction(action);
  }

  Future<void> showBasicNotification({
    required String title,
    required String body,
    Map<String, String>? payload,
  }) async {
    await initialize();
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: 'basic_channel',
        title: title,
        body: body,
        payload: payload,
      ),
    );
  }

  Future<void> showExpenseReminder({
    required String title,
    required String body,
  }) => _showReminder(id: testExpenseId, title: title, body: body);

  Future<void> showBudgetAlert({
    required String title,
    required String body,
  }) async {
    await initialize();
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: budgetAlertId,
        channelKey: budgetAlertChannel,
        title: title,
        body: body,
        wakeUpScreen: true,
        category: NotificationCategory.Reminder,
        payload: {'route': Routes.budget},
      ),
    );
  }

  /// Confirms an expense saved from the home screen widget. A newer one
  /// replaces it, so quick taps do not pile up.
  Future<void> showCashSaved({
    required String title,
    required String body,
  }) async {
    await initialize();
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: cashSavedId,
        channelKey: cashSavedChannel,
        title: title,
        body: body,
        category: NotificationCategory.Status,
        payload: {'route': Routes.transactions},
      ),
    );
  }

  Future<void> scheduleDailyExpenseReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
    Map<String, String>? payload,
  }) async {
    await initialize();
    await cancelExpenseReminder();

    await AwesomeNotifications().createNotification(
      content: _reminderContent(
        id: dailyExpenseId,
        title: title,
        body: body,
        payload: payload,
      ),
      schedule: NotificationCalendar(
        hour: hour,
        minute: minute,
        second: 0,
        millisecond: 0,
        repeats: true,
        allowWhileIdle: true,
        preciseAlarm: true,
        timeZone: await AwesomeNotifications().getLocalTimeZoneIdentifier(),
      ),
      actionButtons: _reminderButtons,
    );
  }

  Future<void> cancelExpenseReminder() async {
    try {
      await AwesomeNotifications().cancel(dailyExpenseId);
    } catch (e) {
      AppLog.error('notification', 'cancel reminder failed: $e');
    }
  }

  /// Returns the route carried by the notification that launched the app.
  Future<String?> launchRoute() async {
    await initialize();
    final receivedAction = await AwesomeNotifications()
        .getInitialNotificationAction(removeFromActionEvents: true);
    if (receivedAction != null) {
      _handleAction(receivedAction, emit: false);
    }
    return takePendingRoute();
  }

  String? takePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  String? takePendingReminderAction() {
    final action = _pendingReminderAction;
    _pendingReminderAction = null;
    return action;
  }

  Future<void> _showReminder({
    required int id,
    required String title,
    required String body,
  }) async {
    await initialize();
    await AwesomeNotifications().createNotification(
      content: _reminderContent(id: id, title: title, body: body),
      actionButtons: _reminderButtons,
    );
  }

  NotificationContent _reminderContent({
    required int id,
    required String title,
    required String body,
    Map<String, String>? payload,
  }) => NotificationContent(
    id: id,
    channelKey: dailyExpenseChannel,
    title: title,
    body: body,
    wakeUpScreen: true,
    category: NotificationCategory.Reminder,
    payload: payload ?? {'route': Routes.transactionForm},
  );

  List<NotificationActionButton> get _reminderButtons => [
    NotificationActionButton(key: 'YES', label: 'Done!'),
    NotificationActionButton(
      key: 'NO',
      label: 'Log Now!',
      isDangerousOption: true,
    ),
  ];

  void _handleAction(ReceivedAction action, {bool emit = true}) {
    if (action.channelKey != dailyExpenseChannel &&
        action.channelKey != budgetAlertChannel &&
        action.channelKey != cashSavedChannel) {
      return;
    }
    final route = routeForReminderAction(
      buttonKey: action.buttonKeyPressed,
      payload: action.payload ?? {},
    );
    if (route == null) return;
    _pendingRoute = route;
    if (emit) _taps.add(route);
    if (action.channelKey == dailyExpenseChannel) {
      final reminderAction =
          action.buttonKeyPressed == 'NO' ? 'log_now' : 'body';
      _pendingReminderAction = reminderAction;
      if (emit) _reminderOpens.add(reminderAction);
    }
  }
}
