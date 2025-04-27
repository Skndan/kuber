import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:provider/provider.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:02.
class Logo extends StatefulWidget {
  const Logo({super.key, required this.height});

  final double height;

  @override
  State<Logo> createState() => _LogoState();
}

class _LogoState extends State<Logo> {
  @override
  Widget build(BuildContext context) {
    var theme = context.watch<ThemeNotifier>().currentThemeEnum;
    return SvgPicture.asset(
      theme == AppThemes.light
          ? "assets/svg/logo-lite.svg"
          : "assets/svg/logo-dark.svg",
      height: widget.height,
    );
  }
}
