import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';

/// Created by Balaji Malathi on 11/1/2023 at 4:00 PM.
class EmptyStateWidget extends StatelessWidget {
  final String asset;
  final String title;
  final String message;
  final double ratio;
  final Widget? action;

  const EmptyStateWidget({
    super.key,
    required this.asset,
    required this.title,
    required this.message,
    this.ratio = 2,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            asset.split('.').last == 'svg'
                ? SvgPicture.asset(asset, width: context.width / ratio)
                : Image.asset(asset, width: context.width / ratio),
            Text(
              title,
              style: context.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ).pt(16),
            Text(
              message,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.5),
              ),
              textAlign: TextAlign.center,
            ).pb(16),
            action ?? const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
