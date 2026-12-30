import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';

/// Created by Balaji Malathi on 6/26/2025 at 16:12.
class PeriodToggle extends StatefulWidget {
  final ValueChanged<String> onChanged;
  final String initialValue;

  const PeriodToggle({
    super.key,
    required this.onChanged,
    this.initialValue = 'Monthly',
  });

  @override
  State<PeriodToggle> createState() => _PeriodToggleState();
}

class _PeriodToggleState extends State<PeriodToggle> {
  final List<String> _options = ['Yearly', 'Monthly', 'Weekly', 'Daily'];
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = _options.indexOf(widget.initialValue);
    if (_currentIndex == -1) _currentIndex = 1; // Default to Monthly
  }

  void _toggle() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _options.length;
    });
    widget.onChanged(_options[_currentIndex]);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: context.colors.shadow.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          _options[_currentIndex],
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.shadow,
          ),
        ),
      ),
    );
  }
}
