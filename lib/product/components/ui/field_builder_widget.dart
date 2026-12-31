import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';

/// Created by Balaji Malathi on 22-03-2023 at 17:06.
class FieldBuilder extends StatelessWidget {
  final String label;
  final Widget child;
  final String? message;

  const FieldBuilder({
    super.key,
    required this.label,
    required this.child,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label).pb(4),
        child,
        message != null
            ? Text(
              message ?? '',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.5),
              ),
            ).pt(4)
            : const SizedBox.shrink(),
      ],
    );
  }
}
