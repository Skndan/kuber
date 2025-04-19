import 'package:flutter/material.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/enums/app_theme.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:provider/provider.dart';

/// Created by Balaji Malathi on 3/7/2024 at 5:03 AM.
class Avatar extends StatelessWidget {
  final double height, width;
  final String image;

  const Avatar(
      {super.key,
        this.height = 40,
        this.width = 40,
        required this.image});

  @override
  Widget build(BuildContext context) {

    var theme = context.watch<ThemeNotifier>().currentThemeEnum;

    return ClipRRect(
      borderRadius: BorderRadius.circular(56),
      child: FadeInImage(
        image: NetworkImage(image),
        imageErrorBuilder: (BuildContext context, Object exception,
            StackTrace? stackTrace) {
          return Image.asset(theme == AppThemes.dark ? 'assets/image/user-lite.png' : 'assets/image/user-dark.png');
        },
        placeholder: AssetImage(theme == AppThemes.dark ? "assets/image/user-lite.png" : "assets/image/user-dark.png"),
        height: height,
        width: width,
        fit: BoxFit.fitHeight,
      ),
    );
  }
}
