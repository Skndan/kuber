import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/profile/data/mailto_feedback_repository.dart';
import 'package:kuber/features/profile/data/prefs_settings_repository.dart';
import 'package:kuber/features/profile/domain/delete_local_data_use_case.dart';
import 'package:kuber/features/profile/domain/feedback_repository.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/profile/presentation/feedback_viewmodel.dart';
import 'package:kuber/features/profile/presentation/profile_viewmodel.dart';
import 'package:kuber/features/onboarding/domain/consent_repository.dart';
import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';
import 'package:kuber/product/analytics/analytics_service.dart';
import 'package:kuber/product/data/support.dart';

import '../../support/fake_lock.dart';
import '../../support/fixture.dart';

class FakeScheduler implements ReminderScheduler {
  DateTime? scheduled;
  bool cancelled = false;
  bool granted = true;
  bool confirmed = false;
  int shownNow = 0;

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<bool> hasPermission() async => granted;

  @override
  Future<void> scheduleDaily({
    required DateTime time,
    required String title,
    required String body,
    bool confirm = true,
  }) async {
    scheduled = time;
    confirmed = confirm;
  }

  @override
  Future<void> showNow({required String title, required String body}) async {
    shownNow++;
  }

  @override
  Future<void> cancel() async => cancelled = true;
}

class _FakeConsent implements ConsentRepository {
  bool granted = true;

  @override
  Future<bool> analyticsEnabled() async => granted;

  @override
  Future<void> setAnalyticsConsent(bool granted) async =>
      this.granted = granted;
}

class FakeFeedback implements FeedbackRepository {
  final sent = <Object?>[];

  @override
  Future<void> sendFeedback({
    required int type,
    required String feedback,
    String? email,
  }) async => sent.addAll([type, feedback, email]);

  @override
  Future<void> sendRating({
    required int rating,
    required String feedback,
  }) async => sent.addAll([rating, feedback]);
}

void main() {
  late Fixture f;
  late FakeScheduler scheduler;
  late PrefsSettingsRepository settings;

  setUp(() async {
    f = await Fixture.create();
    scheduler = FakeScheduler();
    settings = PrefsSettingsRepository(LocalManager.instance);
  });

  SettingsViewModel settingsModel({FakeLock? lock}) {
    final model = SettingsViewModel(
      settings: settings,
      lock: lock ?? FakeLock(),
      scheduleReminder: ScheduleReminderUseCase(
        settings: settings,
        users: f.users,
        session: f.session,
        scheduler: scheduler,
      ),
      deleteLocalData: DeleteLocalDataUseCase(
        clearDatabase: f.db.clear,
        session: f.session,
      ),
      applyMonthCycle: f.applyMonthCycle,
      consent: _FakeConsent(),
      analytics: AnalyticsService.silent(),
    );
    addTearDown(model.dispose);
    return model;
  }

  test('profile view model loads the local user', () async {
    final model = ProfileViewModel(
      users: f.users,
      session: f.session,
      settings: settings,
    );
    addTearDown(model.dispose);

    await model.load.execute();
    expect(model.user!.id, f.userId);

    await model.setBudgetAlert.execute(true);
    expect(model.budgetAlert, isTrue);
    expect(settings.budgetAlert, isTrue);
  });

  test('month start day defaults to 1 and clamps to 1 through 28', () async {
    expect(settings.monthStartDay, 1);
    await settings.setMonthStartDay(5);
    expect(settings.monthStartDay, 5);
    await settings.setMonthStartDay(31);
    expect(settings.monthStartDay, 28);
  });

  test('settings persist app lock and reminders', () async {
    final model = settingsModel();
    expect(model.reminderTime.hour, 19);

    await model.setAppLock.execute(true);
    expect(settings.appLock, isTrue);

    await model.setAppLock.execute(false);
    expect(settings.appLock, isFalse);

    await model.setReminderEnabled.execute(true);
    expect(settings.reminderEnabled, isTrue);
    expect(scheduler.scheduled?.hour, 19);
    expect(scheduler.confirmed, isTrue);

    final time = DateTime(2026, 1, 1, 21, 30);
    await model.setReminderTime.execute(time);
    expect(settings.reminderTime, time);
    expect(scheduler.scheduled, time);

    await model.setReminderEnabled.execute(false);
    expect(scheduler.cancelled, isTrue);
  });

  test('granted permission schedules the chosen time', () async {
    scheduler.granted = true;
    final time = DateTime(2026, 1, 1, 19);
    await ScheduleReminderUseCase(
      settings: settings,
      users: f.users,
      session: f.session,
      scheduler: scheduler,
    )(time);
    expect(scheduler.scheduled, time);
    expect(settings.reminderEnabled, isTrue);
  });

  test('turning reminders on schedules the saved time', () async {
    await settings.setReminderTime(DateTime(2026, 1, 1, 8, 15));
    await settingsModel().setReminderEnabled.execute(true);
    expect(scheduler.scheduled, DateTime(2026, 1, 1, 8, 15));
    expect(settings.reminderEnabled, isTrue);
  });

  test('denied permission leaves the reminder switch off', () async {
    scheduler.granted = false;
    await settingsModel().setReminderEnabled.execute(true);
    expect(scheduler.scheduled, isNull);
    expect(settings.reminderEnabled, isFalse);
  });

  test(
    'app start reschedules an enabled reminder without a confirmation',
    () async {
      await settings.setReminderEnabled(true);
      await settings.setReminderTime(DateTime(2026, 1, 1, 7, 45));
      await ScheduleReminderUseCase(
        settings: settings,
        users: f.users,
        session: f.session,
        scheduler: scheduler,
      ).restore();
      expect(scheduler.scheduled, DateTime(2026, 1, 1, 7, 45));
      expect(scheduler.confirmed, isFalse);
    },
  );

  test('app start leaves reminders alone when they are off', () async {
    await ScheduleReminderUseCase(
      settings: settings,
      users: f.users,
      session: f.session,
      scheduler: scheduler,
    ).restore();
    expect(scheduler.scheduled, isNull);
  });

  test('a test reminder is shown immediately', () async {
    await settingsModel().sendTestReminder.execute();
    expect(scheduler.shownNow, 1);
  });

  test(
    'denied permission schedules nothing and leaves reminders off',
    () async {
      scheduler.granted = false;
      await ScheduleReminderUseCase(
        settings: settings,
        users: f.users,
        session: f.session,
        scheduler: scheduler,
      )(DateTime(2026, 1, 1, 19));
      expect(scheduler.scheduled, isNull);
      expect(settings.reminderEnabled, isFalse);
    },
  );

  test(
    'app lock stays off when the device has no enrolled biometrics',
    () async {
      final lock = FakeLock(supported: false);
      final model = settingsModel(lock: lock);

      await model.loadBiometrics.execute();
      expect(model.biometricsAvailable, isFalse);

      await model.setAppLock.execute(true);
      expect(settings.appLock, isFalse);
      expect(lock.authenticateCalls, 0);
    },
  );

  test('app lock stays off when biometric authentication fails', () async {
    final lock = FakeLock(ok: false);
    final model = settingsModel(lock: lock);

    await model.setAppLock.execute(true);
    expect(settings.appLock, isFalse);
    expect(lock.authenticateCalls, 1);
  });

  test(
    'app lock turns on only after biometric authentication succeeds',
    () async {
      final lock = FakeLock();
      final model = settingsModel(lock: lock);

      await model.loadBiometrics.execute();
      expect(model.biometricsAvailable, isTrue);

      await model.setAppLock.execute(true);
      expect(settings.appLock, isTrue);
      expect(lock.authenticateCalls, 1);
    },
  );

  test('deleting local data clears the database and session', () async {
    await f.session.markLoggedIn();
    await f.addAccount();
    final model = settingsModel();
    await model.deleteLocalData.execute();
    expect(model.deleteLocalData.completed, isTrue);
    expect(await f.count(f.db.accounts), 0);
    expect(f.session.isLoggedIn, isFalse);
  });

  test('feedback view model sends feedback and ratings', () async {
    final feedback = FakeFeedback();
    final model = FeedbackViewModel(feedback: feedback);
    addTearDown(model.dispose);

    await model.send.execute({'type': 1, 'feedback': 'Nice'});
    await model.rate.execute((rating: 3, feedback: ''));
    expect(feedback.sent, [1, 'Nice', null, 3, '']);

    await model.send.execute({});
    expect(model.send.error, isTrue);
  });

  test('mailto feedback opens email and the Play listing', () async {
    final launched = <Uri>[];
    final repo = MailtoFeedbackRepository(
      launch: (uri) async {
        launched.add(uri);
        return true;
      },
    );

    await repo.sendFeedback(type: 1, feedback: 'Nice', email: 'a@b.c');
    await repo.sendRating(rating: 3, feedback: '');

    expect(launched.first.scheme, 'mailto');
    expect(launched.first.path, Support.email);
    expect(launched.first.queryParameters['subject'], 'Kuber: Feature request');
    expect(launched.first.queryParameters['body'], contains('Nice'));
    expect(launched.last.toString(), Support.playStoreUrl);
  });
}
