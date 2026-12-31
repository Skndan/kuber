import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

class StepTransition extends StatefulWidget {
  const StepTransition({super.key, required this.forward, required this.child});

  final bool forward;
  final Widget child;

  @override
  State<StepTransition> createState() => _StepTransitionState();
}

class _StepTransitionState extends State<StepTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return widget.child;
    final begin = widget.forward ? 0.08 : -0.08;
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(
              begin * (1 - t) * MediaQuery.sizeOf(context).width,
              0,
            ),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
