import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

class PlanAssembly extends StatefulWidget {
  const PlanAssembly({super.key, required this.lines, required this.child});

  final List<String> lines;
  final Widget child;

  @override
  State<PlanAssembly> createState() => _PlanAssemblyState();
}

class _PlanAssemblyState extends State<PlanAssembly>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  var _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context) || _done) {
      _finish();
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward().whenComplete(_finish);
    }
  }

  void _finish() {
    if (!mounted) return;
    _controller.stop();
    _controller.value = 1;
    setState(() => _done = true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _finish,
      child:
          _done
              ? widget.child
              : AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final shown = (_controller.value * widget.lines.length)
                      .ceil()
                      .clamp(0, widget.lines.length);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < shown; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('✓ ${widget.lines[i]}'),
                        ),
                    ],
                  );
                },
              ),
    );
  }
}
