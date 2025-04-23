import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/navigation/route_constant.dart';
import 'package:kuber/product/service/device.service.dart';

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

  Future<void> initializeUserSession({
    String? email,
    String? phone,
    String? authProvider,
  }) async {
    final deviceInfo = await DeviceInfoService.instance.getDeviceInfo();

    // Check if already exists
    final existingUser = await AppDatabase.instance.usersDao.findByDeviceId(
      deviceInfo["id"],
    );

    if (existingUser != null) {
      // await AppDatabase.instance.usersDao.setCurrentUser(existingUser.id);
      localManager.setString(Pref.uid, existingUser.id.toString());
      localManager.setBool(Pref.isLoggedIn, true);
      nav();
      return;
    }

    final anonymousUser = UsersCompanion(
      deviceId: Value(deviceInfo["id"].toString()),
      email: email != null ? Value(email) : const Value.absent(),
      authProvider:
          authProvider != null ? Value(authProvider) : const Value.absent(),
      createdAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    );

    var user = await db.into(db.users).insert(anonymousUser);

    localManager.setString(Pref.uid, user.toString());
    localManager.setBool(Pref.isLoggedIn, true);
    nav();
  }

  nav() {
    routerService.pushAndClear(Routes.home);
  }

  void _getLoggedInStatus() {
    setState(ViewState.busy);

    localManager.getBool(Pref.isLoggedIn);

    setState(ViewState.idle);
  }
}
