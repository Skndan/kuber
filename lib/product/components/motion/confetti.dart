import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

/// Fires one burst of confetti over the whole screen, [delay] after it appears.
///
/// Follows the canvas-confetti library: same physics, shapes and colours.
class Confetti extends StatefulWidget {
  const Confetti({super.key, this.delay = Duration.zero, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  static const _ticksPerSecond = 60;
  static const _pieceCount = 150;

  final _overlay = OverlayPortalController();
  late final AnimationController _ticks;
  late final List<_Piece> _pieces;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _ticks = AnimationController(
      vsync: this,
      lowerBound: -widget.delay.inMilliseconds * _ticksPerSecond / 1000,
      upperBound: _Piece.lifetime,
      duration:
          widget.delay +
          Duration(
            milliseconds: (_Piece.lifetime * 1000 / _ticksPerSecond).round(),
          ),
    )..addStatusListener((status) {
      if (status.isCompleted) _overlay.hide();
    });
    final random = math.Random();
    _pieces = [for (var i = 0; i < _pieceCount; i++) _Piece(random, i)];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || reduceMotion(context)) return;
    _started = true;
    _overlay.show();
    _ticks.forward();
  }

  @override
  void dispose() {
    _ticks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _overlay,
    overlayChildBuilder:
        (_) => IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              key: const Key('confetti'),
              size: Size.infinite,
              painter: _ConfettiPainter(_ticks, _pieces),
            ),
          ),
        ),
    child: widget.child,
  );
}

class _Piece {
  _Piece(math.Random random, int index)
    : color = _colors[index % _colors.length],
      round = random.nextBool(),
      _angle = -math.pi / 2 + (0.5 - random.nextDouble()) * _spread,
      _velocity = _startVelocity * (0.5 + random.nextDouble()),
      _wobble = random.nextDouble() * 10,
      _wobbleSpeed = math.min(0.11, random.nextDouble() * 0.1 + 0.05),
      _tilt = (random.nextDouble() * 0.5 + 0.25) * math.pi;

  /// In ticks. A piece fades out over its whole life.
  static const lifetime = 200.0;
  static const _spread = 100 * math.pi / 180;
  static const _startVelocity = 40;
  static const _decay = 0.9;
  static const _gravity = 3;
  static const _colors = [
    Color(0xff26ccff),
    Color(0xffa25afd),
    Color(0xffff5e7e),
    Color(0xff88ff5a),
    Color(0xfffcff42),
    Color(0xffffa62d),
    Color(0xffff36ff),
  ];

  final Color color;
  final bool round;
  final double _angle;
  final double _velocity;
  final double _wobble;
  final double _wobbleSpeed;
  final double _tilt;

  void paint(Canvas canvas, Offset origin, double tick, Paint paint) {
    // The sum of a velocity that shrinks by [_decay] every tick.
    final travelled = _velocity * (1 - math.pow(_decay, tick)) / (1 - _decay);
    final at =
        origin +
        Offset.fromDirection(_angle, travelled) +
        Offset(0, _gravity * tick);
    final wobble = _wobble + _wobbleSpeed * tick;
    final across = Offset.fromDirection(wobble, 10);
    final tilt = Offset.fromDirection(_tilt + 0.1 * tick, 2.5);
    paint.color = color.withValues(alpha: 1 - tick / lifetime);

    if (round) {
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(math.pi / 10 * wobble)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: across.dx.abs() * 1.2,
            height: across.dy.abs() * 1.2,
          ),
          paint,
        )
        ..restore();
      return;
    }
    final far = at + across;
    canvas.drawPath(
      Path()..addPolygon([
        at,
        Offset(far.dx, at.dy + tilt.dy),
        far + tilt,
        Offset(at.dx + tilt.dx, far.dy),
      ], true),
      paint,
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.ticks, this.pieces) : super(repaint: ticks);

  final Animation<double> ticks;
  final List<_Piece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    final tick = ticks.value;
    if (tick <= 0) return;
    final origin = Offset(size.width * 0.5, size.height * 0.6);
    final paint = Paint();
    for (final piece in pieces) {
      piece.paint(canvas, origin, tick, paint);
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.pieces != pieces;
}
