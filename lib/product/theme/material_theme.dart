import "package:flutter/material.dart";
import "package:flutter/scheduler.dart";
import "package:kuber/core/enums/app_theme.dart";
import "package:kuber/product/theme/typography.dart";


/// Created by Balaji Malathi on 3/3/2024 at 12:55 PM.
class MaterialTheme {
  /// [savedTheme] is the stored preference: light, dark, system or empty.
  MaterialTheme([this.savedTheme = '']);

  final String savedTheme;

  ThemeData getTheme() {
    final theme = savedTheme;
    var brightness =
        SchedulerBinding.instance.platformDispatcher.platformBrightness;
    bool isDarkMode = brightness == Brightness.dark;
    if (theme == 'system' || theme == '') {
      return isDarkMode ? dark() : light();
    }
    if (theme == 'light') {
      return light();
    }
    if (theme == 'dark') {
      return dark();
    }

    return light();
  }

  AppThemes getAppTheme() {
    final theme = savedTheme;

    var brightness =
        SchedulerBinding.instance.platformDispatcher.platformBrightness;
    bool isDarkMode = brightness == Brightness.dark;

    if (theme == 'dark') {
      return AppThemes.dark;
    }
    if (theme == 'light') {
      return AppThemes.light;
    }

    if (isDarkMode) {
      return AppThemes.dark;
    }
    return AppThemes.light;
  }

  static MaterialScheme lightScheme() {
    return const MaterialScheme(
      brightness: Brightness.light,
      primary: Color(0xff785a00),
      surfaceTint: Color(0xff785a00),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xffffca4b),
      onPrimaryContainer: Color(0xff503a00),
      secondary: Color(0xff745b1e),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xfffeeae1),
      onSecondaryContainer: Color(0xff5c4508),
      tertiary: Color(0xff566500),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xffc6de4a),
      onTertiaryContainer: Color(0xff394300),
      error: Color(0xffba1a1a),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffffdad6),
      onErrorContainer: Color(0xff410002),
      background: Color(0xffffebe1),
      onBackground: Color(0xff201b11),
      surface: Color(0xfffff8f2),
      onSurface: Color(0xff201b11),
      surfaceVariant: Color(0xfff0e1c6),
      onSurfaceVariant: Color(0xff4f4632),
      outline: Color(0xff82765f),
      outlineVariant: Color(0xffd4c5ab),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff363024),
      inverseOnSurface: Color(0xfffbefde),
      inversePrimary: Color(0xfffabd00),
      primaryFixed: Color(0xffffdf9d),
      onPrimaryFixed: Color(0xff251a00),
      primaryFixedDim: Color(0xfffabd00),
      onPrimaryFixedVariant: Color(0xff5b4300),
      secondaryFixed: Color(0xffffdf9d),
      onSecondaryFixed: Color(0xff251a00),
      secondaryFixedDim: Color(0xffe4c27b),
      onSecondaryFixedVariant: Color(0xff5a4306),
      tertiaryFixed: Color(0xffd6ee59),
      onTertiaryFixed: Color(0xff181e00),
      tertiaryFixedDim: Color(0xffbad23f),
      onTertiaryFixedVariant: Color(0xff414c00),
      surfaceDim: Color(0xffe4d9c8),
      surfaceBright: Color(0xfffff8f2),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfffef2e1),
      surfaceContainer: Color(0xfff8ecdb),
      surfaceContainerHigh: Color(0xfff2e7d5),
      surfaceContainerHighest: Color(0xffece1d0),
    );
  }

  ThemeData light() {
    return theme(lightScheme().toColorScheme());
  }

  static MaterialScheme darkScheme() {
    return const MaterialScheme(
      brightness: Brightness.dark,
      primary: Color(0xffffeed0),
      surfaceTint: Color(0xfffabd00),
      onPrimary: Color(0xff3f2e00),
      primaryContainer: Color(0xfff9bc00),
      onPrimaryContainer: Color(0xff463300),
      secondary: Color(0xffe4c27b),
      onSecondary: Color(0xff3f2e00),
      secondaryContainer: Color(0xff1e1609),
      onSecondaryContainer: Color(0xffefcc84),
      tertiary: Color(0xffe3fc65),
      onTertiary: Color(0xff2c3400),
      tertiaryContainer: Color(0xffb9d13e),
      onTertiaryContainer: Color(0xff313a00),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      background: Color(0xff1e1709),
      onBackground: Color(0xffece1d0),
      surface: Color(0xff181309),
      onSurface: Color(0xffece1d0),
      surfaceVariant: Color(0xff4f4632),
      onSurfaceVariant: Color(0xffd4c5ab),
      outline: Color(0xff9c8f78),
      outlineVariant: Color(0xff4f4632),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffece1d0),
      inverseOnSurface: Color(0xff363024),
      inversePrimary: Color(0xff785a00),
      primaryFixed: Color(0xffffdf9d),
      onPrimaryFixed: Color(0xff251a00),
      primaryFixedDim: Color(0xfffabd00),
      onPrimaryFixedVariant: Color(0xff5b4300),
      secondaryFixed: Color(0xffffdf9d),
      onSecondaryFixed: Color(0xff251a00),
      secondaryFixedDim: Color(0xffe4c27b),
      onSecondaryFixedVariant: Color(0xff5a4306),
      tertiaryFixed: Color(0xffd6ee59),
      onTertiaryFixed: Color(0xff181e00),
      tertiaryFixedDim: Color(0xffbad23f),
      onTertiaryFixedVariant: Color(0xff414c00),
      surfaceDim: Color(0xff181309),
      surfaceBright: Color(0xff3f382c),
      surfaceContainerLowest: Color(0xff120e05),
      surfaceContainerLow: Color(0xff201b11),
      surfaceContainer: Color(0xff241f14),
      surfaceContainerHigh: Color(0xff2f291e),
      surfaceContainerHighest: Color(0xff3a3428),
    );
  }

  ThemeData dark() {
    return theme(darkScheme().toColorScheme());
  }

  ThemeData theme(ColorScheme colorScheme) => ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    fontFamily: "Gabarito",
    colorScheme: colorScheme,
    textTheme: TextTypoGraphy.instance?.textTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    ),
    scaffoldBackgroundColor: colorScheme.surface,
    canvasColor: colorScheme.surface,
    cardTheme: CardThemeData(
      shape: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: colorScheme.outline, width: 1.0),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      isDense: true,
      fillColor: colorScheme.surface,
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: colorScheme.error, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: colorScheme.primary, width: 2.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: colorScheme.outline, width: 1.0),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: colorScheme.outline, width: 1.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: colorScheme.error, width: 1.0),
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 10.0,
        horizontal: 8.0,
      ),
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontWeight: FontWeight.w500,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        minimumSize: WidgetStateProperty.all(const Size(64, 48)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.primaryFixedDim.withValues(alpha: 0.5);
          }
          return colorScheme.onPrimaryContainer;
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.primaryContainer.withValues(alpha: 0.5);
          }
          return colorScheme.primaryContainer;
        }),
        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
          ),
        ),
        padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
        minimumSize: WidgetStateProperty.all(const Size(double.infinity, 48)),
        textStyle: WidgetStateProperty.all(
          const TextStyle(
            fontSize: 14,
            fontFamily: "Gabarito",
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.primaryContainer.withValues(alpha: 0.5);
          }
          return colorScheme.primaryContainer;
        }),

        backgroundColor: WidgetStateProperty.all(colorScheme.surface),

        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return BorderSide(
              color: colorScheme.primaryContainer.withValues(alpha: 0.3),
              width: 1.5,
            );
          }
          return BorderSide(color: colorScheme.primaryContainer, width: 1.5);
        }),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
        minimumSize: WidgetStateProperty.all(const Size(double.infinity, 48)),
        textStyle: WidgetStateProperty.all(
          TextStyle(
            fontSize: 14,
            fontFamily: "Gabarito",
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.primaryFixedDim.withValues(
              alpha: 0.5,
            ); // default disabled text
          }
          return colorScheme.onPrimaryContainer;
        }),

        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.primaryContainer.withValues(
              alpha: 0.5,
            ); // default disabled bg
          }
          return colorScheme.primaryContainer;
        }),

        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
          ),
        ),
        padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
        minimumSize: WidgetStateProperty.all(
          Size(double.infinity, 48), // full width, custom height
        ),
        textStyle: WidgetStateProperty.all(
          TextStyle(
            fontSize: 14,
            fontFamily: "Gabarito",
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
    appBarTheme: AppBarTheme(centerTitle: true),
    iconTheme: IconThemeData(color: colorScheme.primary),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primaryContainer,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        iconColor: WidgetStateProperty.all<Color>(colorScheme.primary),
      ),
    ),
  );

  List<ExtendedColor> get extendedColors => [];
}

class MaterialScheme {
  const MaterialScheme({
    required this.brightness,
    required this.primary,
    required this.surfaceTint,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.shadow,
    required this.scrim,
    required this.inverseSurface,
    required this.inverseOnSurface,
    required this.inversePrimary,
    required this.primaryFixed,
    required this.onPrimaryFixed,
    required this.primaryFixedDim,
    required this.onPrimaryFixedVariant,
    required this.secondaryFixed,
    required this.onSecondaryFixed,
    required this.secondaryFixedDim,
    required this.onSecondaryFixedVariant,
    required this.tertiaryFixed,
    required this.onTertiaryFixed,
    required this.tertiaryFixedDim,
    required this.onTertiaryFixedVariant,
    required this.surfaceDim,
    required this.surfaceBright,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
  });

  final Brightness brightness;
  final Color primary;
  final Color surfaceTint;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color surfaceVariant;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color shadow;
  final Color scrim;
  final Color inverseSurface;
  final Color inverseOnSurface;
  final Color inversePrimary;
  final Color primaryFixed;
  final Color onPrimaryFixed;
  final Color primaryFixedDim;
  final Color onPrimaryFixedVariant;
  final Color secondaryFixed;
  final Color onSecondaryFixed;
  final Color secondaryFixedDim;
  final Color onSecondaryFixedVariant;
  final Color tertiaryFixed;
  final Color onTertiaryFixed;
  final Color tertiaryFixedDim;
  final Color onTertiaryFixedVariant;
  final Color surfaceDim;
  final Color surfaceBright;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
}

extension MaterialSchemeUtils on MaterialScheme {
  ColorScheme toColorScheme() {
    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiary,
      onTertiary: onTertiary,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      surface: surface,
      onSurface: onSurface,
      surfaceDim: surfaceDim,
      surfaceBright: surfaceBright,
      surfaceContainerLowest: surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow,
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainerHighest: surfaceContainerHighest,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      outlineVariant: outlineVariant,
      shadow: shadow,
      scrim: scrim,
      inverseSurface: inverseSurface,
      onInverseSurface: inverseOnSurface,
      inversePrimary: inversePrimary,
    );
  }
}

class ExtendedColor {
  final Color seed, value;
  final ColorFamily light;
  final ColorFamily lightHighContrast;
  final ColorFamily lightMediumContrast;
  final ColorFamily dark;
  final ColorFamily darkHighContrast;
  final ColorFamily darkMediumContrast;

  const ExtendedColor({
    required this.seed,
    required this.value,
    required this.light,
    required this.lightHighContrast,
    required this.lightMediumContrast,
    required this.dark,
    required this.darkHighContrast,
    required this.darkMediumContrast,
  });
}

class ColorFamily {
  const ColorFamily({
    required this.color,
    required this.onColor,
    required this.colorContainer,
    required this.onColorContainer,
  });

  final Color color;
  final Color onColor;
  final Color colorContainer;
  final Color onColorContainer;
}
