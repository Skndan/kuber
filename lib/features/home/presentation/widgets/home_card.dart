import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';

/// A titled block on home. Tapping it opens the full page, if [onTap] is set.
class HomeCard extends StatelessWidget {
  const HomeCard({
    super.key,
    required this.title,
    required this.children,
    this.onTap,
  });

  final String title;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right, color: context.colors.onSurface),
            ],
          ),
          ...children,
        ],
      ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      child: PressableScale(onTap: onTap, child: card),
    );
  }
}

/// The large amount on a [HomeCard]. Shrinks to fit.
class HomeAmount extends StatelessWidget {
  const HomeAmount(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      style: context.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
        color: color ?? context.colors.onSurface,
      ),
    ),
  );
}

/// A rounded label with an emoji, such as an account and its balance.
class HomeChip extends StatelessWidget {
  const HomeChip({super.key, required this.emoji, required this.label});

  final String emoji;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(emoji, style: const TextStyle(fontSize: 18)),
        ),
        const SizedBox(width: 8),
        Flexible(child: Text(label, style: context.textTheme.titleSmall)),
      ],
    ),
  );
}
