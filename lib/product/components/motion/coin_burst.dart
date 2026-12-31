import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

class CoinBurst extends StatefulWidget {
  const CoinBurst({super.key});

  @override
  State<CoinBurst> createState() => _CoinBurstState();
}

class _CoinBurstState extends State<CoinBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _controller.value = 1;
    } else if (_controller.value == 0 && !_controller.isAnimating) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return const SizedBox.expand();
    return AnimatedBuilder(
      animation: _controller,
      builder:
          (context, _) => CustomPaint(
            painter: _BurstPainter(
              progress: _controller.value,
              color: Theme.of(context).colorScheme.primary,
            ),
            child: const SizedBox.expand(),
          ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final origin = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 60; i++) {
      final angle = (i / 60) * math.pi * 2;
      final distance = 24 + progress * (40 + (i % 7) * 8);
      final opacity = (1 - progress).clamp(0.0, 1.0);
      canvas.drawCircle(
        origin + Offset(math.cos(angle), math.sin(angle)) * distance,
        4,
        paint..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
