import 'package:flutter/material.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/enums/pref.dart';
import 'package:kuber/product/theme/material_theme.dart';

class ThemeNotifier extends ChangeNotifier implements IThemeNotifier {
  ThemeNotifier(this._prefs) {
    final theme = MaterialTheme(_prefs.getString(Pref.theme));
    _currentTheme = theme.getTheme();
    _currentThemeEnum = theme.getAppTheme();
  }

  final LocalManager _prefs;
  late ThemeData _currentTheme;
  late AppThemes _currentThemeEnum;

  /// Application theme enum.
  AppThemes get currentThemeEnum => _currentThemeEnum;

  ThemeData get currentTheme => _currentTheme;

  @override
  void changeValue(AppThemes theme) {
    if (theme == AppThemes.light) {
      _currentTheme = MaterialTheme().light();
      _currentThemeEnum = AppThemes.light;
      _prefs.setString(Pref.theme, 'light');
    } else {
      _currentTheme = MaterialTheme().dark();
      _currentThemeEnum = AppThemes.dark;
      _prefs.setString(Pref.theme, 'dark');
    }
    notifyListeners();
  }
}

abstract class IThemeNotifier {
  void changeValue(AppThemes theme);
}
