import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/supabase.dart';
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

  //endregion
  @override
  void init() {
    uid = int.parse(localManager.getString(Pref.uid));
    budgetAlert = localManager.getBool(Pref.budgetAlert);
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

  Future<AuthResponse> googleSignIn() async {
    const webClientId =
        '449223671429-c1upeg9bn0ff1t2nlppm6o955re0mp2n.apps.googleusercontent.com';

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

    return supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  }
}
