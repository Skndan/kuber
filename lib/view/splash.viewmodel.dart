import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:kuber/product/navigation/route_constant.dart';
import 'package:kuber/product/service/device.service.dart';
import 'package:local_auth/local_auth.dart';

import '../product/db/schema/user.schema.dart';

/// Created by Balaji Malathi on 4/23/2025 at 13:16.
class SplashViewModel extends BaseModel with BaseViewModel {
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
    _getLoggedInStatus();
  }

  nav() {
    routerService.pushAndReplace(Routes.onboarding);
  }

  void _getLoggedInStatus() {
    setState(ViewState.busy);

    localManager.getBool(Pref.isLoggedIn);

    setState(ViewState.idle);
  }

  Future<void> initializeUserSession({
    String? email,
    String? phone,
    String? authProvider,
  }) async {
    final deviceInfo = await DeviceInfoService.instance.getDeviceInfo();

    // Check if already exists
    final existingUser =
        await db.user
            .where()
            .deviceIdEqualTo(deviceInfo["id"].toString())
            .findFirst();

    if (existingUser != null) {
      // await AppDatabase.instance.usersDao.setCurrentUser(existingUser.id);
      localManager.setString(Pref.uid, existingUser.id.toString());
      nav();
      return;
    }

    var suUser = await supabase.auth.signInAnonymously();

    final anonymousUser =
        User()
          ..deviceId = deviceInfo["id"].toString()
          ..email = email
          ..suid = suUser.user?.id
          ..authProvider = authProvider
          ..isAnonymous = true
          ..createdAt = DateTime.now()
          ..updatedAt = DateTime.now();

    var user = 0;
    await db.isar.writeTxn(() async {
      user = await db.user.put(anonymousUser);
    });

    localManager.setString(Pref.uid, user.toString());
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
              color: context.colors.onSurface.withOpacity(0.5),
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
