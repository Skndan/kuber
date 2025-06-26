import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:isar/isar.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/env/app_env.dart';
import 'package:kuber/product/data/about.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/user.schema.dart' as userSchema;
import 'package:kuber/product/db/supabase.dart';
import 'package:kuber/product/service/device.service.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'menu/rateus.view.dart';

/// Created by Balaji Malathi on 1/28/2025 at 21:56.

class ProfileViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization
  String? profile, displayName;
  int uid = 0;
  userSchema.User? user;

  bool _isSynced = false;

  bool get isSynced => _isSynced;

  set isSynced(bool value) {
    _isSynced = value;
    notifyListeners();
  }

  late DeviceInfo deviceInfo;

  //endregion
  @override
  void init() {
    uid = localManager.getInt(Pref.uid);
    budgetAlert = localManager.getBool(Pref.budgetAlert);
    getDeviceId();
  }

  Future getUser() async {
    user = await db.user.filter().idEqualTo(uid).findFirst();

    notifyListeners();
  }

  AppThemes _appThemes = AppThemes.system;

  void changeTheme() {
    _appThemes =
        getTheme() == AppThemes.light ? AppThemes.dark : AppThemes.light;

    Provider.of<ThemeNotifier>(context, listen: false).changeValue(_appThemes);
  }

  getTheme() {
    var theme = localManager.getString(Pref.theme);
    var brightness = MediaQuery.of(context).platformBrightness;
    bool isDarkMode = brightness == Brightness.dark;
    if (theme == 'system') {
      return isDarkMode ? AppThemes.dark : AppThemes.light;
    }
    if (theme == 'light') {
      return AppThemes.light;
    }
    if (theme == 'dark') {
      return AppThemes.dark;
    }
  }

  Future showRateUs() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => DraggableScrollableSheet(
            snap: true,
            // Snap to initial size when released
            snapSizes: const [0.4, 0.7],
            // Snap points
            expand: false,
            initialChildSize: 0.8,
            minChildSize: 0.3,
            maxChildSize: 0.9,
            builder:
                (context, scrollController) =>
                    RateAppBottomSheet(controller: scrollController),
          ),
    );
  }

  bool _budgetAlert = false;

  bool get budgetAlert => _budgetAlert;

  set budgetAlert(bool value) {
    _budgetAlert = value;
    notifyListeners();
  }

  void changeBudgetAlert(bool value) {
    localManager.setBool(Pref.budgetAlert, value);
    budgetAlert = value;
  }

  void setupAuthListener() {
    supabase.auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      if (event == AuthChangeEvent.signedIn) {
        final user = supabase.auth.currentUser;
        final profileImageUrl = user?.userMetadata?['avatar_url'];
        final fullName = user?.userMetadata?['full_name'];

        // TODO Update local database
        var dbUser = await db.user.get(uid);

        await db.isar.writeTxn(() async {
          if (dbUser != null) {
            dbUser.isAnonymous = false;
            dbUser.avatarUrl = profileImageUrl;
            dbUser.name = fullName;
            await db.user.put(dbUser);
          }
        });
      }

      if (event == AuthChangeEvent.signedOut) {
        // TODO Update local database
      }
    });
  }

  Future googleSignIn() async {
    var webClientId = AppEnvironment().supaWebClientId;

    final GoogleSignIn googleSignIn = GoogleSignIn(
      scopes: ['email'],
      serverClientId: webClientId,
    );

    final googleUser = await googleSignIn.signIn();
    final googleAuth = await googleUser!.authentication;
    final accessToken = googleAuth.accessToken;
    final idToken = googleAuth.idToken;

    if (accessToken == null) {
      throw 'No Access Token found.';
    }
    if (idToken == null) {
      throw 'No ID Token found.';
    }

    AuthResponse response = await supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );

    return response;
  }

  Future<Map<String, dynamic>?> getUserByDeviceId() async {
    final response =
        await supabase
            .from('user')
            .select()
            .eq('deviceid', deviceInfo.deviceId)
            .maybeSingle(); // returns null if not found

    if (response == null) {
      print('User not found');
      return null;
    }

    return response;
  }

  Future<void> insertUser({
    required String deviceId,
    String? suid,
    String? platform,
    String? manufacturer,
    String? model,
    String? osVersion,
    String? sdk,
    String? appVersion,
    String? persona,
    String? bottomNavMenus,
    String? dashboardWidgets,
    bool syncEnabled = false,
    bool budgetAlert = false,
    bool? dailyAlert,
    String? dailyAlertTime,
    String currency = 'INR',
  }) async {
    final data = {
      'suid': suid,
      'platform': platform,
      'deviceid': deviceId,
      'manufacturer': manufacturer,
      'model': model,
      'osversion': osVersion,
      'sdk': sdk,
      'appversion': appVersion,
      'persona': persona,
      'bottomnavmenus': bottomNavMenus,
      'dashboardwidgets': dashboardWidgets,
      'syncenabled': syncEnabled,
      'budgetalert': budgetAlert,
      'dailyalert': dailyAlert,
      'dailyalerttime': dailyAlertTime,
      'currency': currency,
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    // await supabase.from('user').insert(data).select().single();
    final response =
        await supabase
            .from('user')
            .upsert(data, onConflict: 'suid')
            .select()
            .single();
  }

  Future getDeviceId() async {
    deviceInfo = await DeviceInfoService.instance.getDeviceInfo();
  }

  Future sync(AuthResponse response) async {
    // After signed in

    // check the user table with device ID
    final user = await getUserByDeviceId();

    // if present

    if (user != null) {
      // Update local
      // suid
      localManager.setString(Pref.suid, response.user?.id ?? '');
    }
    // else
    else {
      final user = await db.user.get(uid);

      final reminderTime = localManager.getString(Pref.reminderTime);
      final reminderEnabled = localManager.getBool(Pref.reminderEnabled);
      final budgetAlert = localManager.getBool(Pref.budgetAlert);
      final securityEnabled = localManager.getBool(Pref.securityEnabled);
      final sync = localManager.getBool(Pref.sync);

      // create a record in user table
      insertUser(
        suid: response.user?.id,
        deviceId: deviceInfo.deviceId,
        platform: deviceInfo.platform,
        manufacturer: deviceInfo.manufacturer,
        model: deviceInfo.model,
        osVersion: deviceInfo.osVersion,
        sdk: deviceInfo.sdk,
        appVersion: appInfo.version,
        persona: user?.personaType,
        bottomNavMenus: user?.bottomNavMenus?.join(','),
        dashboardWidgets: user?.dashboardWidgets?.join(','),
        budgetAlert: budgetAlert,
        dailyAlertTime: reminderTime,
        dailyAlert: reminderEnabled,
      );
    }
  }
}
