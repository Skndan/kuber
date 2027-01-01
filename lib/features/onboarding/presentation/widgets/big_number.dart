import 'package:flutter/material.dart';

/// A large amount drawn as wide as its parent.
///
/// [widest] holds the size, so the number can change without moving the layout.
class BigNumber extends StatelessWidget {
  const BigNumber({
    super.key,
    required this.text,
    required this.widest,
    required this.style,
    this.semanticsLabel,
  });

  final String text;
  final String widest;
  final TextStyle? style;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel ?? text,
    container: true,
    excludeSemantics: true,
    child: FittedBox(
      fit: BoxFit.fitWidth,
      child: Stack(
        children: [
          Visibility.maintain(
            visible: false,
            child: Text(widest, softWrap: false, style: style),
          ),
          Positioned.fill(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                text,
                key: const Key('big-number'),
                softWrap: false,
                style: style,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
