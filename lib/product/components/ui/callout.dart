import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';

/// Created by Balaji Malathi on 5/3/2025 at 15:26.
class CalloutBox extends StatelessWidget {
  final VoidCallback onTap;
  final String title, subtitle;
  final String? icon;
  final CalloutType type;

  const CalloutBox({
    super.key,
    required this.onTap,
    required this.title,
    required this.subtitle,
    this.icon,
    this.type = CalloutType.error,
  });

  @override
  Widget build(BuildContext context) {
    String emoji = '';
    Color color = Colors.red;

    switch (type) {
      case CalloutType.error:
        emoji = '❌';
        color = Colors.red;
        break;
      case CalloutType.warning:
        emoji = '⚠️';
        color = Colors.orange;
        break;
      case CalloutType.success:
        emoji = '✅';
        color = Colors.green;
        break;
      case CalloutType.info:
        emoji = 'ℹ️';
        color = Colors.blue;
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: context.colors.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade50.withOpacity(0.1))
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(icon ?? emoji, style: context.textTheme.bodySmall),
              ),
            ).pr(8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.textTheme.titleMedium),
                  Text(
                    subtitle,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: context.colors.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onTap,
              icon: Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

enum CalloutType { error, warning, success, info }
