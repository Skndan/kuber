import 'package:flutter/material.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

class MoneyCheckReveal extends StatefulWidget {
  const MoneyCheckReveal({super.key, required this.areas});

  final List<({String title, bool weak})> areas;

  @override
  State<MoneyCheckReveal> createState() => _MoneyCheckRevealState();
}

class _MoneyCheckRevealState extends State<MoneyCheckReveal>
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shown =
            reduceMotion(context)
                ? widget.areas.length
                : (_controller.value * widget.areas.length).ceil().clamp(
                  0,
                  widget.areas.length,
                );
        return Column(
          children: [
            for (var i = 0; i < shown; i++)
              ListTile(
                minVerticalPadding: 12,
                title: Text(widget.areas[i].title),
                trailing: Text(widget.areas[i].weak ? 'Needs work' : 'Strong'),
              ),
          ],
        );
      },
    );
  }
}
