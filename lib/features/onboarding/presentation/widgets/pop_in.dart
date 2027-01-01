import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

/// Gives [child] a small bounce when it appears and when [trigger] changes.
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.trigger, required this.child});

  final Object? trigger;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    key: ValueKey(trigger),
    tween: Tween(begin: 0.94, end: 1.0),
    duration:
        reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 320),
    curve: Curves.easeOutBack,
    builder:
        (context, scale, child) => Transform.scale(scale: scale, child: child),
    child: child,
  );
}
