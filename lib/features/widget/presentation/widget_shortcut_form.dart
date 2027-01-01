import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/features/transaction/presentation/transaction_form.dart'
    show CurrencyPrefixInputFormatter;
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/features/widget/presentation/home_widget_preview.dart';
import 'package:kuber/features/widget/presentation/widget_settings_viewmodel.dart';
import 'package:kuber/product/components/ui/field_builder_widget.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/db/schema/account.schema.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

/// The sheet that adds or edits one shortcut.
class WidgetShortcutForm extends StatefulWidget {
  const WidgetShortcutForm({
    super.key,
    required this.cashAccounts,
    required this.debitCategories,
    this.existing,
    required this.onSave,
    this.onDelete,
  });

  final List<Account> cashAccounts;
  final List<Category> debitCategories;
  final WidgetShortcut? existing;
  final Future<void> Function(WidgetShortcutDraft draft) onSave;
  final Future<void> Function()? onDelete;

  @override
  State<WidgetShortcutForm> createState() => _WidgetShortcutFormState();
}

class _WidgetShortcutFormState extends State<WidgetShortcutForm> {
  late final TextEditingController _label;
  late final TextEditingController _amount;
  String? _categoryId;
  String? _accountId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _label = TextEditingController(text: existing?.label ?? '');
    _amount = TextEditingController(
      text: existing == null ? '' : '₹${existing.amount.toInput}',
    );
    // Nothing is guessed for a new shortcut, and a deleted category or account
    // is left unselected, so the user has to choose.
    _categoryId =
        existing == null
            ? (widget.debitCategories.length == 1
                ? widget.debitCategories.single.id
                : null)
            : widget.debitCategories
                .where((c) => c.id == existing.categoryId)
                .firstOrNull
                ?.id;
    _accountId =
        existing == null || widget.cashAccounts.length == 1
            ? widget.cashAccounts.firstOrNull?.id
            : widget.cashAccounts
                .where((a) => a.id == existing.accountId)
                .firstOrNull
                ?.id;
  }

  @override
  void dispose() {
    _label.dispose();
    _amount.dispose();
    super.dispose();
  }

  Money? get _money {
    final amount = Money.tryParse(_amount.text);
    return amount != null && amount > Money.zero ? amount : null;
  }

  bool get _valid =>
      _label.text.trim().isNotEmpty &&
      _money != null &&
      _categoryId != null &&
      _accountId != null;

  Future<void> _submit() async {
    if (!_valid || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(
        WidgetShortcutDraft(
          id: widget.existing?.id,
          label: _label.text,
          amount: _money!,
          categoryId: _categoryId!,
          accountId: _accountId!,
        ),
      );
      if (mounted) Navigator.pop(context);
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    }
  }

  Future<void> _delete() async {
    await widget.onDelete!();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.height * 0.86,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: KeypadHost(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    _title(),
                    _amountField(),
                    const SizedBox(height: 16),
                    FieldBuilder(
                      label: 'Name on the button',
                      child: TextField(
                        key: const Key('shortcut-label'),
                        controller: _label,
                        textCapitalization: TextCapitalization.sentences,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(
                            maxWidgetShortcutLabel,
                          ),
                        ],
                        decoration: const InputDecoration(hintText: 'Tea'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FieldBuilder(
                      label: 'Category',
                      child: _choices([
                        for (final category in widget.debitCategories)
                          _choice(
                            emoji: category.icon,
                            label: category.name,
                            color: Color(category.color),
                            selected: category.id == _categoryId,
                            onTap:
                                () => setState(() => _categoryId = category.id),
                          ),
                      ]),
                    ),
                    if (widget.cashAccounts.length > 1) ...[
                      const SizedBox(height: 20),
                      FieldBuilder(
                        label: 'Take it from',
                        child: _choices([
                          for (final account in widget.cashAccounts)
                            _choice(
                              emoji: '💵',
                              label: account.name ?? 'Cash',
                              color: context.colors.primaryContainer,
                              selected: account.id == _accountId,
                              onTap:
                                  () => setState(() => _accountId = account.id),
                            ),
                        ]),
                      ),
                    ],
                  ],
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    _error!,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton(
                    onPressed: _valid && !_saving ? _submit : null,
                    child: const Text('Save shortcut'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title() => SizedBox(
    height: 48,
    child: Row(
      children: [
        Expanded(
          child: Text(
            widget.existing == null ? 'New shortcut' : 'Edit shortcut',
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
        ),
        if (widget.onDelete != null)
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            child: const Text('Delete'),
          ),
      ],
    ),
  );

  Widget _amountField() {
    final style = context.textTheme.displayMedium?.copyWith(
      fontSize: 56,
      fontWeight: FontWeight.w800,
      letterSpacing: -2,
    );
    return KeypadTarget(
      mode: KeypadMode.money,
      formatters: [CurrencyPrefixInputFormatter()],
      child: TextField(
        key: const Key('shortcut-amount'),
        controller: _amount,
        autofocus: widget.existing == null,
        keyboardType: TextInputType.none,
        textAlign: TextAlign.center,
        style: style,
        decoration: InputDecoration(
          filled: false,
          hintText: '₹0',
          hintStyle: style?.copyWith(
            color: context.colors.onSurface.withValues(alpha: 0.3),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
        inputFormatters: [CurrencyPrefixInputFormatter()],
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _choices(List<Widget> children) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Wrap(spacing: 8, runSpacing: 8, children: children),
  );

  Widget _choice({
    required String emoji,
    required String label,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected
                  ? color.withValues(alpha: widgetTileAlpha)
                  : context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? context.colors.onSurface : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Text(emoji, style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 8),
            Flexible(child: Text(label, style: context.textTheme.titleSmall)),
          ],
        ),
      ),
    ),
  );
}
