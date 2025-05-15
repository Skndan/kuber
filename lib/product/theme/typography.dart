import 'package:flutter/material.dart';

class TextTypoGraphy {
  static TextTypoGraphy? _instance;

  static TextTypoGraphy? get instance {
    _instance ??= TextTypoGraphy._init();
    return _instance;
  }

  TextTypoGraphy._init();

  final displayLarge = const TextStyle(fontSize: 93, fontWeight: FontWeight.w300, letterSpacing: -1.5);
  final displayMedium = const TextStyle(fontSize: 58, fontWeight: FontWeight.w300, letterSpacing: -0.5);
  final displaySmall = const TextStyle(fontSize: 46, fontWeight: FontWeight.w400);

  final headlineLarge = const TextStyle(fontSize: 36, fontWeight: FontWeight.w400, letterSpacing: -0.0);
  final headlineMedium = const TextStyle(fontSize: 33, fontWeight: FontWeight.w400, letterSpacing: -0.25);
  final headlineSmall = const TextStyle(fontSize: 23, fontWeight: FontWeight.w400);

  final titleLarge = const TextStyle(fontSize: 19, fontWeight: FontWeight.w500, letterSpacing: -0.15);
  final titleMedium = const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: -0.15);
  final titleSmall = const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: -0.1);

  final bodyLarge = const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: -0.5);
  final bodyMedium = const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: -0.25);
  final bodySmall = const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: -0.4);

  final labelLarge = const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: -0.1);
  final labelMedium = const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: -0.5);
  final labelSmall = const TextStyle(fontSize: 10, fontWeight: FontWeight.w400, letterSpacing: -0.5);

  TextTheme get textTheme => TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
