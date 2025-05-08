import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:provider/provider.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:02.
class Logo extends StatelessWidget {
  const Logo({super.key, required this.height, this.text = false});

  final bool text;
  final double height;

  @override
  Widget build(BuildContext context) {
    var theme = context.watch<ThemeNotifier>().currentThemeEnum;
    return SvgPicture.asset(
      theme == AppThemes.light
          ? text
              ? "assets/svg/kuber_light.svg"
              : "assets/svg/logo-lite.svg"
          : text
          ? "assets/svg/kuber_dark.svg"
          : "assets/svg/logo-dark.svg",
      height: height,
    );
  }
}

class GoogleLogo extends StatelessWidget {
  final double height;

  const GoogleLogo({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset("assets/svg/google.svg", height: height);
  }
}
