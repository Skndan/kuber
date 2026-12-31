import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/features/profile/data/prefs_settings_repository.dart';
import 'package:kuber/features/profile/domain/auth_repository.dart';
import 'package:kuber/features/profile/domain/delete_local_data_use_case.dart';
import 'package:kuber/features/profile/domain/feedback_repository.dart';
import 'package:kuber/features/profile/domain/profile_sync_repository.dart';
import 'package:kuber/features/profile/domain/schedule_reminder_use_case.dart';
import 'package:kuber/features/profile/domain/sign_in_with_google_use_case.dart';
import 'package:kuber/features/profile/presentation/feedback_viewmodel.dart';
import 'package:kuber/features/profile/presentation/profile_viewmodel.dart';
import 'package:kuber/features/profile/presentation/settings_viewmodel.dart';

import '../../support/fake_auth.dart';
import '../../support/fixture.dart';

class FakeSync implements ProfileSyncRepository {
  bool exists = false;
  final upserts = <RemoteProfile>[];

  @override
  Future<bool> hasRemoteProfile() async => exists;

  @override
  Future<void> upsert(RemoteProfile profile) async => upserts.add(profile);
}

class FakeScheduler implements ReminderScheduler {
  DateTime? scheduled;
  bool cancelled = false;

  @override
  Future<void> scheduleDaily({
    required DateTime time,
    required String title,
    required String body,
  }) async => scheduled = time;

  @override
  Future<void> cancel() async => cancelled = true;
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
  late FakeAuthRepository auth;
  late FakeSync sync;
  late FakeScheduler scheduler;
  late PrefsSettingsRepository settings;
  late SignInWithGoogleUseCase signIn;

  setUp(() async {
    f = await Fixture.create();
    auth = FakeAuthRepository(
      const AuthUser(id: 'remote-1', name: 'Asha', avatarUrl: 'pic'),
    );
    sync = FakeSync();
    scheduler = FakeScheduler();
    settings = PrefsSettingsRepository(LocalManager.instance);
    signIn = SignInWithGoogleUseCase(
      auth: auth,
      users: f.users,
      session: f.session,
      profileSync: sync,
      settings: settings,
    );
  });

  SettingsViewModel settingsModel() {
    final model = SettingsViewModel(
      settings: settings,
      auth: auth,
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
    );
    addTearDown(model.dispose);
    return model;
  }

  test('signing in updates the local user and creates a remote one', () async {
    await settings.setBudgetAlert(true);
    await signIn();
    final user = (await f.users.get(f.userId))!;
    expect(user.isAnonymous, isFalse);
    expect(user.name, 'Asha');
    expect(user.avatarUrl, 'pic');
    expect(sync.upserts.single.suid, 'remote-1');
    expect(sync.upserts.single.budgetAlert, isTrue);
  });

  test('signing in adopts an existing remote profile', () async {
    sync.exists = true;
    await signIn();
    expect(sync.upserts, isEmpty);
    expect(LocalManager.instance.getString(Pref.suid), 'remote-1');
    expect(f.session.userId, f.userId);
  });

  test('cancelling sign in changes nothing', () async {
    auth.user = null;
    expect(await signIn(), isNull);
    expect((await f.users.get(f.userId))!.isAnonymous, isTrue);
    expect(sync.upserts, isEmpty);
  });

  test('profile view model reports sign in failures', () async {
    final model = ProfileViewModel(
      auth: auth,
      users: f.users,
      session: f.session,
      settings: settings,
      signInWithGoogle: signIn,
    );
    addTearDown(model.dispose);

    await model.load.execute();
    expect(model.user!.id, f.userId);
    expect((await model.authUser.first)!.name, 'Asha');

    auth.failure = Exception('No ID Token found.');
    await model.signIn.execute();
    expect(model.signIn.error, isTrue);

    await model.setBudgetAlert.execute(true);
    expect(model.budgetAlert, isTrue);
    expect(settings.budgetAlert, isTrue);

    await model.signOut.execute();
    expect(auth.signedOut, isTrue);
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

    await model.setReminderEnabled.execute(true);
    final time = DateTime(2026, 1, 1, 21, 30);
    await model.setReminderTime.execute(time);
    expect(settings.reminderTime, time);
    expect(scheduler.scheduled, time);

    await model.setReminderEnabled.execute(false);
    expect(scheduler.cancelled, isTrue);
  });

  test('deleting local data clears the database and session', () async {
    await f.session.markLoggedIn();
    await f.addAccount();
    final model = settingsModel();
    await model.deleteLocalData.execute();
    expect(model.deleteLocalData.completed, isTrue);
    expect(await f.count(f.db.accounts), 0);
    expect(f.session.isLoggedIn, isFalse);
  });

  test('deleting the account needs a signed in user', () async {
    final model = settingsModel();
    await model.deleteAccount.execute();
    expect(auth.deleted, isTrue);
    auth.user = null;
    await model.deleteAccount.execute();
    expect(model.deleteAccount.error, isTrue);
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
}
