import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:provider/provider.dart';

import 'menu/rateus.view.dart';

/// Created by Balaji Malathi on 1/28/2025 at 21:56.

class ProfileViewModel extends BaseModel with BaseViewModel {
  @override
  void setContext(BuildContext context) => this.context = context;

  //region Variable Initialization
  String? profile, displayName;
  String uid = "";

  //endregion
  @override
  void init() {
    // profile = localManager.getString(Pref.profile);
    // displayName = localManager.getString(Pref.displayName);
    // uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    budgetAlert = localManager.getBool(Pref.budgetAlert);
  }

  AppThemes _appThemes = AppThemes.system;

  void changeTheme() {
    _appThemes =
        getTheme() == AppThemes.light ? AppThemes.dark : AppThemes.light;

    // FBAnalytics.logEvent(name: "theme", parameters: {'theme': _appThemes.name});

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
}
