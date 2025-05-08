import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:kuber/product/navigation/route_constant.dart';
import 'package:kuber/product/service/device.service.dart';

import '../product/db/schema/user.schema.dart';

/// Created by Balaji Malathi on 4/23/2025 at 13:16.
class SplashViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization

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
    final existingUser = await db.user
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
}
