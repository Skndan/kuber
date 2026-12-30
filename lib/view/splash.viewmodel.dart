import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/command/command.dart';
import 'package:kuber/core/command/result.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/service/device.service.dart';
import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';

import '../product/db/schema/user.schema.dart';

/// Created by Balaji Malathi on 4/23/2025 at 13:16.
class SplashViewModel extends BaseModel with BaseViewModel {
  SplashViewModel() {
    loadLoginStatus = bindCommand(Command0(_loadLoginStatus));
  }

  late final Command0<void> loadLoginStatus;

  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization
  bool _didAuthenticate = false;

  bool get didAuthenticate => _didAuthenticate;

  set didAuthenticate(bool value) {
    _didAuthenticate = value;
    notifyListeners();
  }

  //endregion
  @override
  void init() {
    loadLoginStatus.execute();
  }

  nav() {
    if (context.mounted) context.go(Routes.onboarding);
  }

  Future<Result<void>> _loadLoginStatus() async {
    localManager.getBool(Pref.isLoggedIn);
    return const Result.ok(null);
  }

  Future<void> initializeUserSession({
    String? email,
    String? phone,
    String? authProvider,
  }) async {
    final deviceInfo = await DeviceInfoService.instance.getDeviceInfo();

    // Check if already exists
    final existingUser =
        await db.user.where().deviceIdEqualTo(deviceInfo.deviceId).findFirst();

    if (existingUser != null) {
      localManager.setString(Pref.suid, existingUser.suid.toString());
      localManager.setInt(Pref.uid, existingUser.id);
      nav();
      return;
    }

    var uuid = Uuid();
    String suid = uuid.v4();

    final anonymousUser =
        User()
          ..suid = suid
          ..deviceId = deviceInfo.deviceId
          ..email = email
          ..authProvider = authProvider
          ..isAnonymous = true
          ..createdAt = DateTime.now()
          ..updatedAt = DateTime.now();

    var isarId = 0;
    await db.isar.writeTxn(() async {
      isarId = await db.user.put(anonymousUser);
    });

    localManager.setString(Pref.suid, suid);
    localManager.setInt(Pref.uid, isarId);
    nav();
  }

  Future checkBioMetric() async {
    bool isBioMetricEnabled = localManager.getBool(Pref.securityEnabled);
    if (!isBioMetricEnabled) {
      return;
    }

    final LocalAuthentication auth = LocalAuthentication();

    final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
    final bool canAuthenticate =
        canAuthenticateWithBiometrics || await auth.isDeviceSupported();

    if (canAuthenticate) {
      didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate to show account balance',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!didAuthenticate) {
        showAuthDialog();
      }
    }
  }

  Future showAuthDialog() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            '🔒 Kuber is locked',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Authentication is required to access the Kuber app',
            style: context.textTheme.bodyLarge?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop(1);
              },
              child: const Text('Unlock now'),
            ),
          ],
        );
      },
    ).then((v) {
      if (v == 1) {
        checkBioMetric();
      } else {
        showAuthDialog();
      }
    });
  }
}
