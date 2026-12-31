import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

enum CoinScene { slip, drain, catchCoins }

class CoinFall extends StatefulWidget {
  const CoinFall({super.key, required this.scene});

  final CoinScene scene;

  @override
  State<CoinFall> createState() => _CoinFallState();
}

class _CoinFallState extends State<CoinFall>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder:
          (context, _) => CustomPaint(
            painter: _CoinPainter(
              progress: _controller.value,
              scene: widget.scene,
              coin: scheme.primary,
              rim: scheme.onPrimaryContainer,
              track: scheme.outlineVariant,
            ),
            child: const SizedBox.expand(),
          ),
    );
  }
}

class _CoinPainter extends CustomPainter {
  _CoinPainter({
    required this.progress,
    required this.scene,
    required this.coin,
    required this.rim,
    required this.track,
  });

  final double progress;
  final CoinScene scene;
  final Color coin;
  final Color rim;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    _paintScene(canvas, size);
    for (var i = 0; i < 18; i++) {
      final lane = (i * 7) % 18;
      final xBase = size.width * ((lane + 1) / 19);
      final delay = (i % 6) / 6;
      final phase = (progress + delay) % 1;
      final fall = Curves.easeIn.transform(phase);
      final drift = math.sin((progress + i) * math.pi * 2) * 6;
      final spin =
          0.55 + 0.45 * math.sin((progress + i / 8) * math.pi * 2).abs();
      final (x, y, opacity) = switch (scene) {
        CoinScene.slip => _slip(size, xBase, fall, drift),
        CoinScene.drain => _drain(size, xBase, fall, drift),
        CoinScene.catchCoins => _catch(size, xBase, fall, drift),
      };
      if (opacity <= 0) continue;
      _drawCoin(
        canvas,
        Offset(x, y),
        9 + (i % 3).toDouble(),
        spin,
        coin.withValues(alpha: opacity),
        rim.withValues(alpha: opacity),
      );
    }
  }

  void _paintScene(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = track;
    switch (scene) {
      case CoinScene.slip:
        final barTop = size.height * 0.72;
        final gap = size.width * 0.18;
        canvas.drawRRect(
          RRect.fromLTRBR(
            16,
            barTop,
            size.width / 2 - gap,
            size.height - 12,
            const Radius.circular(8),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromLTRBR(
            size.width / 2 + gap,
            barTop,
            size.width - 16,
            size.height - 12,
            const Radius.circular(8),
          ),
          paint,
        );
      case CoinScene.drain:
        final jar = RRect.fromLTRBR(
          size.width * 0.28,
          8,
          size.width * 0.72,
          size.height * 0.78,
          const Radius.circular(18),
        );
        canvas.drawRRect(jar, paint);
      case CoinScene.catchCoins:
        canvas.drawRRect(
          RRect.fromLTRBR(
            20,
            size.height * 0.62,
            size.width - 20,
            size.height - 10,
            const Radius.circular(16),
          ),
          paint,
        );
    }
  }

  (double, double, double) _slip(
    Size size,
    double xBase,
    double fall,
    double drift,
  ) {
    final y = -20 + fall * (size.height + 40);
    final inGap = (xBase - size.width / 2).abs() < size.width * 0.16;
    final pastBars = y > size.height * 0.72;
    final opacity =
        pastBars && !inGap
            ? (1 - ((y - size.height * 0.72) / 28)).clamp(0.0, 1.0)
            : 1.0;
    final x = inGap ? size.width / 2 + drift * 0.3 : xBase + drift;
    return (x, y, opacity);
  }

  (double, double, double) _drain(
    Size size,
    double xBase,
    double fall,
    double drift,
  ) {
    final startY = size.height * 0.22;
    final y = startY + fall * size.height * 0.85;
    final x = size.width * 0.5 + (xBase - size.width * 0.5) * 0.35 + drift;
    return (x, y, (1 - fall * 0.15).clamp(0.4, 1.0));
  }

  (double, double, double) _catch(
    Size size,
    double xBase,
    double fall,
    double drift,
  ) {
    final land = size.height * 0.72;
    final y = -16 + fall * (land + 16);
    final settled = fall > 0.92;
    return (xBase + (settled ? 0 : drift), settled ? land : y, 1);
  }

  void _drawCoin(
    Canvas canvas,
    Offset center,
    double radius,
    double spin,
    Color fill,
    Color edge,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(spin, 1);
    final oval = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.drawOval(oval, Paint()..color = fill);
    canvas.drawOval(
      oval,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = edge,
    );
    canvas.drawOval(
      Rect.fromCircle(center: Offset.zero, radius: radius * 0.45),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = edge,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CoinPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.scene != scene ||
      oldDelegate.coin != coin;
}
