import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Names a setup page and says in a line what it is for.
class StepIntro extends StatelessWidget {
  const StepIntro({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.6,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        body,
        style: context.textTheme.bodyLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
