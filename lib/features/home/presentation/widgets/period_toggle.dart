import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';

/// Created by Balaji Malathi on 6/26/2025 at 16:12.
///
/// Steps through [options]. A plain label when there is nothing to switch to.
class PeriodToggle extends StatelessWidget {
  const PeriodToggle({
    super.key,
    required this.options,
    required this.current,
    required this.onChanged,
  });

  final List<String> options;
  final String current;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final canSwitch = options.length > 1;
    final next =
        canSwitch
            ? options[(options.indexOf(current) + 1) % options.length]
            : null;
    return Semantics(
      button: canSwitch,
      child: GestureDetector(
        onTap: next == null ? null : () => onChanged(next),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration:
              canSwitch
                  ? BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: context.colors.shadow.withValues(alpha: 0.2),
                    ),
                  )
                  : null,
          child: Text(
            current.toCapitalize(),
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.shadow,
            ),
          ),
        ),
      ),
    );
  }
}
