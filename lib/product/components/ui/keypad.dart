import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:solar_icons/solar_icons.dart';

enum KeypadMode { money, signedMoney, digits }

/// Marks a number field so [KeypadHost] can type into it.
class KeypadTarget extends InheritedWidget {
  const KeypadTarget({
    super.key,
    required this.mode,
    required this.formatters,
    required super.child,
  });

  final KeypadMode mode;
  final List<TextInputFormatter> formatters;

  static KeypadTarget? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<KeypadTarget>();

  @override
  bool updateShouldNotify(KeypadTarget oldWidget) =>
      mode != oldWidget.mode || formatters != oldWidget.formatters;
}

/// A number field that opens the Kuber keypad instead of the system keyboard.
class KeypadField extends StatelessWidget {
  const KeypadField({
    super.key,
    required this.mode,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.decoration,
    this.style,
    this.textAlign = TextAlign.start,
    this.autofocus = false,
    this.onChanged,
    this.validator,
    this.formatters = const [],
    this.formField = false,
  });

  final KeypadMode mode;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final InputDecoration? decoration;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter> formatters;
  final bool formField;

  @override
  Widget build(BuildContext context) {
    final field =
        formField
            ? TextFormField(
              controller: controller,
              initialValue: controller == null ? initialValue : null,
              focusNode: focusNode,
              keyboardType: TextInputType.none,
              enableInteractiveSelection: true,
              decoration: decoration,
              style: style,
              textAlign: textAlign,
              autofocus: autofocus,
              onChanged: onChanged,
              validator: validator,
              inputFormatters: formatters,
            )
            : TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.none,
              enableInteractiveSelection: true,
              decoration: decoration,
              style: style,
              textAlign: textAlign,
              autofocus: autofocus,
              onChanged: onChanged,
              inputFormatters: formatters,
            );
    return KeypadTarget(mode: mode, formatters: formatters, child: field);
  }
}

/// Docks the keypad above the bottom of [child] while a [KeypadTarget] has focus.
class KeypadHost extends StatefulWidget {
  const KeypadHost({super.key, required this.child, this.onOpenChanged});

  final Widget child;
  final ValueChanged<bool>? onOpenChanged;

  static KeypadHostState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<KeypadHostState>();

  @override
  State<KeypadHost> createState() => KeypadHostState();
}

class KeypadHostState extends State<KeypadHost> {
  EditableTextState? _editable;
  KeypadTarget? _target;
  var _open = false;

  bool get isOpen => _open;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_sync);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_sync);
    super.dispose();
  }

  void close() {
    _editable?.widget.focusNode.unfocus();
    _setOpen(false);
  }

  void _sync() {
    if (!mounted) return;
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    if (context == null) {
      _setOpen(false);
      return;
    }
    final target = KeypadTarget.maybeOf(context);
    final editable = context.findAncestorStateOfType<EditableTextState>();
    if (target == null || editable == null) {
      _setOpen(false);
      return;
    }
    _editable = editable;
    _target = target;
    _setOpen(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_open) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.2,
        duration:
            reduceMotion(this.context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
      );
    });
  }

  void _setOpen(bool open) {
    if (_open == open) return;
    setState(() => _open = open);
    widget.onOpenChanged?.call(open);
  }

  void _apply(TextEditingValue next) {
    final editable = _editable;
    final target = _target;
    if (editable == null || target == null) return;
    var value = next;
    for (final formatter in target.formatters) {
      value = formatter.formatEditUpdate(editable.textEditingValue, value);
    }
    editable.userUpdateTextEditingValue(value, SelectionChangedCause.keyboard);
  }

  void insert(String key) {
    final editable = _editable;
    final target = _target;
    if (editable == null || target == null) return;
    final current = editable.textEditingValue;
    final text = current.text;
    final selection =
        current.selection.isValid
            ? current.selection
            : TextSelection.collapsed(offset: text.length);

    if (key == '-') {
      if (target.mode != KeypadMode.signedMoney) return;
      final next =
          text.startsWith('-') ? text.substring(1) : '-$text';
      _apply(
        TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        ),
      );
      return;
    }

    if (key == '.' && target.mode == KeypadMode.digits) return;
    if (key == '.' && text.contains('.')) return;

    final start = selection.start.clamp(0, text.length);
    final end = selection.end.clamp(0, text.length);
    final next = text.replaceRange(start, end, key);
    _apply(
      TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: start + key.length),
      ),
    );
  }

  void delete({bool clear = false}) {
    final editable = _editable;
    if (editable == null) return;
    if (clear) {
      _apply(const TextEditingValue());
      return;
    }
    final current = editable.textEditingValue;
    final text = current.text;
    if (text.isEmpty) return;
    final selection =
        current.selection.isValid
            ? current.selection
            : TextSelection.collapsed(offset: text.length);
    if (!selection.isCollapsed) {
      final start = selection.start.clamp(0, text.length);
      final end = selection.end.clamp(0, text.length);
      final next = text.replaceRange(start, end, '');
      _apply(
        TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: start),
        ),
      );
      return;
    }
    final offset = selection.start.clamp(0, text.length);
    if (offset == 0) return;
    final next = text.replaceRange(offset - 1, offset, '');
    _apply(
      TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: offset - 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) close();
      },
      child: Column(
        children: [
          Expanded(child: widget.child),
          if (_open)
            Keypad(
              mode: _target?.mode ?? KeypadMode.money,
              onKey: insert,
              onDelete: () => delete(),
              onClear: () => delete(clear: true),
              onDone: close,
            ),
        ],
      ),
    );
  }
}

class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.mode,
    required this.onKey,
    required this.onDelete,
    required this.onClear,
    required this.onDone,
  });

  final KeypadMode mode;
  final ValueChanged<String> onKey;
  final VoidCallback onDelete;
  final VoidCallback onClear;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: onDone, child: const Text('Done')),
              ),
              _row(context, const ['1', '2', '3']),
              const SizedBox(height: 6),
              _row(context, const ['4', '5', '6']),
              const SizedBox(height: 6),
              _row(context, const ['7', '8', '9']),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: _bottomLeft(context)),
                  const SizedBox(width: 6),
                  Expanded(child: _key(context, '0')),
                  const SizedBox(width: 6),
                  Expanded(child: _delete(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, List<String> keys) {
    return Row(
      children: [
        for (var i = 0; i < keys.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: _key(context, keys[i])),
        ],
      ],
    );
  }

  Widget _bottomLeft(BuildContext context) {
    return switch (mode) {
      KeypadMode.money => _key(context, '.'),
      KeypadMode.signedMoney => _key(context, '-', label: 'Plus or minus'),
      KeypadMode.digits => const SizedBox(height: 56),
    };
  }

  Widget _key(BuildContext context, String key, {String? label}) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label ?? key,
      child: Material(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onKey(key);
          },
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 56,
            child: Center(
              child: Text(
                key,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _delete(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Delete',
      child: Material(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        child: _HoldDelete(
          onDelete: onDelete,
          onClear: onClear,
          child: SizedBox(
            height: 56,
            child: Icon(SolarIconsBold.backspace, color: colors.onSurface),
          ),
        ),
      ),
    );
  }
}

class _HoldDelete extends StatefulWidget {
  const _HoldDelete({
    required this.onDelete,
    required this.onClear,
    required this.child,
  });

  final VoidCallback onDelete;
  final VoidCallback onClear;
  final Widget child;

  @override
  State<_HoldDelete> createState() => _HoldDeleteState();
}

class _HoldDeleteState extends State<_HoldDelete> {
  Timer? _hold;

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onDelete();
      },
      onLongPressStart: (_) {
        widget.onClear();
        _hold = Timer.periodic(const Duration(milliseconds: 80), (_) {
          widget.onDelete();
        });
      },
      onLongPressEnd: (_) => _hold?.cancel(),
      onLongPressCancel: () => _hold?.cancel(),
      child: widget.child,
    );
  }
}
