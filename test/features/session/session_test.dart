import '../../support/fake_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/features/session/domain/start_session_use_case.dart';
import 'package:kuber/features/session/domain/unlock_app_use_case.dart';
import 'package:kuber/features/session/presentation/shell_viewmodel.dart';
import 'package:kuber/features/session/presentation/splash_viewmodel.dart';
import 'package:kuber/product/db/schema/user.schema.dart';

import '../../support/fixture.dart';

class FakeLock implements AppLock {
  FakeLock({this.isEnabled = true, this.supported = true, this.ok = true});

  @override
  final bool isEnabled;
  final bool supported;
  final bool ok;

  @override
  Future<bool> canAuthenticate() async => supported;

  @override
  Future<bool> authenticate() async => ok;
}

void main() {
  late Fixture f;
  setUp(() async => f = await Fixture.create());

  StartSessionUseCase start(String device) => StartSessionUseCase(
    users: f.users,
    session: f.session,
    deviceId: () async => device,
  );

  test('session repository stores and clears the session', () async {
    expect(f.session.userId, f.userId);
    await f.session.markLoggedIn();
    expect(f.session.isLoggedIn, isTrue);
    await f.session.clear();
    expect(f.session.isLoggedIn, isFalse);
    expect(f.session.userId, '');
  });

  test('a login flag without a user id does not count as signed in', () async {
    await f.session.clear();
    await f.session.markLoggedIn();
    expect(f.session.isLoggedIn, isFalse);
  });

  test('user repository saves and finds users', () async {
    final id = await f.users.save(User()..deviceId = 'other');
    expect((await f.users.get(id))!.deviceId, 'other');
    expect((await f.users.findByDeviceId('other'))!.id, id);
    expect(await f.users.findByDeviceId('missing'), isNull);
  });

  test('start session reuses the user for this device', () async {
    expect(await start('device-1')(), f.userId);
    expect(await f.count(f.db.users), 1);
  });

  test('start session creates an anonymous user for a new device', () async {
    final id = await start('device-2')();
    final user = (await f.users.get(id))!;
    expect(user.isAnonymous, isTrue);
    expect(user.suid, isNotEmpty);
    expect(f.session.userId, id);
  });

  test('splash view model starts the session', () async {
    final model = SplashViewModel(startSession: start('device-1'));
    addTearDown(model.dispose);
    await model.startSession.execute();
    expect(model.startSession.result.valueOrNull, f.userId);
  });

  test('unlock reports each lock outcome', () async {
    expect(
      await UnlockAppUseCase(FakeLock(isEnabled: false))(),
      UnlockStatus.notRequired,
    );
    expect(
      await UnlockAppUseCase(FakeLock(supported: false))(),
      UnlockStatus.notRequired,
    );
    expect(await UnlockAppUseCase(FakeLock())(), UnlockStatus.unlocked);

    final model = ShellViewModel(
      unlockApp: UnlockAppUseCase(FakeLock(ok: false)),
      auth: FakeAuthRepository(),
    );
    addTearDown(model.dispose);
    await model.unlock.execute();
    expect(model.unlock.result.valueOrNull, UnlockStatus.locked);
  });
}
