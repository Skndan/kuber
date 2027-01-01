import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

/// A dark top and a lime bottom, split by a wave the user can drag.
///
/// [stop] runs from 0 to [stops] - 1. Dragging snaps to the nearest stop.
class WavePanel extends StatefulWidget {
  const WavePanel({
    super.key,
    required this.stops,
    required this.stop,
    required this.onChanged,
    required this.onChangeEnd,
    required this.top,
    required this.bottom,
    required this.semanticsValue,
    this.level,
    this.onHandleDown,
    this.hint,
  });

  static const handleKey = Key('wave-handle');

  final int stops;
  final int stop;
  final ValueChanged<int> onChanged;
  final VoidCallback onChangeEnd;
  final Widget top;
  final Widget bottom;
  final String semanticsValue;

  /// When set, drives the wave instead of [stop]. Used for the opening rise.
  final Animation<double>? level;
  final VoidCallback? onHandleDown;

  /// Shown just under the handle, so the drag is obvious.
  final Widget? hint;

  @override
  State<WavePanel> createState() => _WavePanelState();
}

class _WavePanelState extends State<WavePanel>
    with SingleTickerProviderStateMixin {
  static const _minFill = 0.30;
  static const _maxFill = 0.62;
  static const _handle = 48.0;

  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  late Animation<double> _level = AlwaysStoppedAnimation(_fillFor(widget.stop));
  var _dragging = false;
  var _tilt = 0.0;
  double? _dragFill;

  double _fillFor(int stop) {
    if (widget.stops <= 1) return _minFill;
    final t = stop.clamp(0, widget.stops - 1) / (widget.stops - 1);
    return _minFill + (_maxFill - _minFill) * t;
  }

  int _stopFor(double fill) {
    if (widget.stops <= 1) return 0;
    final t = ((fill - _minFill) / (_maxFill - _minFill)).clamp(0.0, 1.0);
    return (t * (widget.stops - 1)).round();
  }

  double get _shownFill => _dragFill ?? widget.level?.value ?? _level.value;

  @override
  void didUpdateWidget(WavePanel old) {
    super.didUpdateWidget(old);
    if (_dragging || widget.level != null) return;
    if (old.stop == widget.stop && old.stops == widget.stops) return;
    _animateTo(_fillFor(widget.stop));
  }

  void _animateTo(double fill) {
    if (reduceMotion(context)) {
      _level = AlwaysStoppedAnimation(fill);
      setState(() {});
      return;
    }
    _level = Tween(
      begin: _shownFill,
      end: fill,
    ).animate(CurvedAnimation(parent: _settle, curve: Curves.easeOutCubic));
    _settle
      ..value = 0
      ..forward();
  }

  void _onDragStart(DragStartDetails details) {
    widget.onHandleDown?.call();
    _dragging = true;
    _dragFill = _shownFill;
    _settle.stop();
  }

  void _onDragUpdate(DragUpdateDetails details, double height) {
    final next = (_shownFill - details.delta.dy / height).clamp(
      _minFill,
      _maxFill,
    );
    final stop = _stopFor(next);
    if (!reduceMotion(context)) {
      _tilt = (details.delta.dy / 24).clamp(-0.12, 0.12);
    }
    // Keep the settled level with the finger, so a rebuild cannot snap back.
    _level = AlwaysStoppedAnimation(next);
    setState(() => _dragFill = next);
    if (stop != widget.stop) {
      HapticFeedback.selectionClick();
      widget.onChanged(stop);
    }
  }

  void _onDragEnd() {
    final fill = _dragFill ?? _shownFill;
    final stop = _stopFor(fill);
    _dragging = false;
    _tilt = 0;
    // Hold the finger position before clearing the drag, or the wave jumps
    // back to the stop it started from.
    _level = AlwaysStoppedAnimation(fill);
    _dragFill = null;
    if (stop != widget.stop) widget.onChanged(stop);
    _animateTo(_fillFor(stop));
    widget.onChangeEnd();
  }

  void _nudge(int delta) {
    final next = (widget.stop + delta).clamp(0, widget.stops - 1);
    if (next == widget.stop) return;
    HapticFeedback.selectionClick();
    widget.onChanged(next);
    widget.onChangeEnd();
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      _settle,
      if (widget.level != null) widget.level!,
    ];
    return AnimatedBuilder(
      animation: Listenable.merge(listenables),
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final fill = _shownFill;
            final waveY = height * (1 - fill);
            final position = Scrollable.maybeOf(context)?.position;
            final dragAnywhere =
                position == null ||
                !position.hasContentDimensions ||
                position.maxScrollExtent <= 0;

            Widget panel = ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(color: context.colors.inverseSurface),
                  ),
                  Positioned.fill(
                    child: ClipPath(
                      clipper: _WaveClipper(fill: fill, tilt: _tilt),
                      child: ColoredBox(
                        color: context.lime.background,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                            child: DefaultTextStyle.merge(
                              style: TextStyle(color: context.lime.foreground),
                              child: widget.bottom,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    top: 24,
                    bottom: height * fill + 16,
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: context.colors.onInverseSurface),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: constraints.maxWidth - 40,
                          child: widget.top,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: waveY - _handle / 2,
                    child: Center(child: _handleButton(height)),
                  ),
                  if (widget.hint != null)
                    Positioned(
                      left: 20,
                      right: 20,
                      top: waveY + _handle / 2 + 4,
                      child: IgnorePointer(child: widget.hint),
                    ),
                ],
              ),
            );

            if (dragAnywhere) {
              panel = GestureDetector(
                onVerticalDragStart: _onDragStart,
                onVerticalDragUpdate: (d) => _onDragUpdate(d, height),
                onVerticalDragEnd: (_) => _onDragEnd(),
                child: panel,
              );
            }
            return panel;
          },
        );
      },
    );
  }

  Widget _handleButton(double height) {
    final stop = widget.stop;
    return Semantics(
      key: WavePanel.handleKey,
      slider: true,
      value: widget.semanticsValue,
      increasedValue: stop < widget.stops - 1 ? widget.semanticsValue : null,
      decreasedValue: stop > 0 ? widget.semanticsValue : null,
      onIncrease: stop < widget.stops - 1 ? () => _nudge(1) : null,
      onDecrease: stop > 0 ? () => _nudge(-1) : null,
      child: GestureDetector(
        onVerticalDragStart: _onDragStart,
        onVerticalDragUpdate: (d) => _onDragUpdate(d, height),
        onVerticalDragEnd: (_) => _onDragEnd(),
        child: Container(
          width: _handle,
          height: _handle,
          decoration: BoxDecoration(
            color: context.lime.background,
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.inverseSurface, width: 3),
          ),
          child: Icon(Icons.drag_handle, color: context.lime.foreground),
        ),
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  const _WaveClipper({required this.fill, required this.tilt});

  final double fill;
  final double tilt;

  @override
  Path getClip(Size size) {
    final mid = size.height * (1 - fill);
    const amplitude = 10.0;
    final path = Path()..moveTo(0, size.height);
    path.lineTo(0, mid + tilt * size.width / 2);
    for (var x = 0.0; x <= size.width; x += 8) {
      final wave = sin((x / size.width) * pi * 2) * amplitude;
      final slope = tilt * (x - size.width / 2);
      path.lineTo(x, mid + wave + slope);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(_WaveClipper old) => old.fill != fill || old.tilt != tilt;
}
