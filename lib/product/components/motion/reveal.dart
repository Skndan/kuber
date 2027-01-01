import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

/// Plays its content in once, on one timeline from 0 to 1. A tap finishes it.
///
/// [builder] runs once per build, not per frame. Animate with [RevealTimeline].
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.builder,
    this.duration = const Duration(milliseconds: 2200),
    this.hapticAt,
  });

  final Widget Function(BuildContext context, RevealTimeline timeline) builder;
  final Duration duration;

  /// Gives one tap of feedback here. Not played when the reveal is skipped.
  final double? hapticAt;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addListener(_onTick);
  late final _timeline = RevealTimeline(_controller, _finish);
  var _felt = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _finish();
    } else if (_controller.value == 0 && !_controller.isAnimating) {
      _controller.forward();
    }
  }

  void _onTick() {
    final at = widget.hapticAt;
    if (_felt || at == null || _controller.value < at) return;
    _felt = true;
    HapticFeedback.mediumImpact();
  }

  void _finish() {
    _felt = true;
    _controller.stop();
    _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: _finish,
    child: widget.builder(context, _timeline),
  );
}

class RevealTimeline {
  const RevealTimeline(this._parent, this._finish);

  final Animation<double> _parent;
  final VoidCallback _finish;

  /// Jumps to the end, for a touch that should skip the opening.
  void finish() => _finish();

  bool get isDone => _parent.value >= 1;

  Animation<double> between(
    double from,
    double to, [
    Curve curve = Curves.easeOutCubic,
  ]) => _parent.drive(CurveTween(curve: Interval(from, to, curve: curve)));

  Widget fade(double from, double to, Widget child) => FadeTransition(
    opacity: between(from, to),
    alwaysIncludeSemantics: true,
    child: child,
  );
}
