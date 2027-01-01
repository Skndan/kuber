import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/core/money/money.dart';
import 'package:kuber/core/money/money_input_formatter.dart';
import 'package:kuber/features/onboarding/domain/onboarding_draft.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';
import 'package:kuber/product/components/ui/keypad.dart';
import 'package:kuber/product/components/ui/scrollhandle.widget.dart';
import 'package:kuber/product/package/animated_flipper_counter.dart';

const starterAccountEmoji = {
  StarterAccount.cash: '💵',
  StarterAccount.bank: '🏦',
  StarterAccount.wallet: '👛',
  StarterAccount.card: '💳',
};

({Color fill, Color on}) _accountColors(
  ColorScheme colors,
  StarterAccount type,
) => switch (type) {
  StarterAccount.cash => (
    fill: colors.tertiaryContainer,
    on: colors.onTertiaryContainer,
  ),
  StarterAccount.bank => (
    fill: colors.primaryContainer,
    on: colors.onPrimaryContainer,
  ),
  StarterAccount.wallet => (fill: colors.secondary, on: colors.onSecondary),
  StarterAccount.card => (
    fill: colors.errorContainer,
    on: colors.onErrorContainer,
  ),
};

/// One-tap names, so two banks do not both read "Bank account".
const _nameIdeas = {
  StarterAccount.bank: ['SBI', 'HDFC', 'ICICI', 'Axis', 'Kotak', 'Canara'],
  StarterAccount.wallet: ['Paytm', 'PhonePe', 'Amazon Pay', 'MobiKwik'],
  StarterAccount.card: [
    'HDFC card',
    'SBI card',
    'ICICI card',
    'Axis card',
    'Kotak card',
  ],
};

const _anotherLabels = {
  StarterAccount.bank: 'Add bank',
  StarterAccount.wallet: 'Add wallet',
  StarterAccount.card: 'Add card',
};

List<DraftAccount> _byType(List<DraftAccount> accounts) => [
  for (final type in StarterAccount.values)
    ...accounts.where((account) => account.type == type),
];

/// Tap a tile, type what is in it, and watch the total build up.
class AccountsStep extends StatefulWidget {
  const AccountsStep({
    super.key,
    this.header,
    required this.accounts,
    required this.onAdd,
    required this.onRemove,
    required this.onAmount,
    required this.onName,
  });

  /// Shown above the question and scrolls away with it.
  final Widget? header;
  final List<DraftAccount> accounts;

  /// Adds an empty account and returns its id.
  final String Function(StarterAccount type) onAdd;
  final ValueChanged<String> onRemove;
  final void Function(String id, Money amount) onAmount;
  final void Function(String id, String? name) onName;

  @override
  State<AccountsStep> createState() => _AccountsStepState();
}

class _AccountsStepState extends State<AccountsStep> {
  String? _added;
  String? _editing;

  void _add(StarterAccount type) {
    setState(() => _added = widget.onAdd(type));
    // Only the first build of the new tile should take focus.
    WidgetsBinding.instance.addPostFrameCallback((_) => _added = null);
  }

  void _remove(String id) {
    if (_editing == id) FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (_editing == id) _editing = null;
    });
    widget.onRemove(id);
  }

  void _focusChanged(String id, bool focused) {
    if (!mounted) return;
    setState(() {
      if (focused) {
        _editing = id;
      } else if (_editing == id) {
        _editing = null;
      }
    });
  }

  Widget _tiles() {
    final canRemove = widget.accounts.length > 1;
    final tiles = <Widget>[
      for (final type in StarterAccount.values)
        if (widget.accounts.where((a) => a.type == type).toList()
            case final owned when owned.isNotEmpty)
          for (final account in owned)
            _AccountTile(
              key: ValueKey(account.id),
              account: account,
              label: accountLabel(account, widget.accounts),
              autofocus: account.id == _added,
              onFocusChange: (focused) => _focusChanged(account.id, focused),
              // The first expense needs an account, so one always stays.
              onRemove: canRemove ? () => _remove(account.id) : null,
              onAmount: (amount) => widget.onAmount(account.id, amount),
            )
        else
          _AddTile(key: ValueKey(type), type: type, onTap: () => _add(type)),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final large = MediaQuery.textScalerOf(context).scale(1) > 1.4;
        final width =
            large
                ? constraints.maxWidth
                : ((constraints.maxWidth - gap) / 2).floorToDouble();
        // One parent for every tile, so typing survives tiles moving rows.
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles)
              SizedBox(key: tile.key, width: width, child: tile),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final more = [
      for (final type in _anotherLabels.keys)
        if (widget.accounts.any((a) => a.type == type)) type,
    ];
    final editing =
        widget.accounts.where((account) => account.id == _editing).firstOrNull;
    final ideas = _nameIdeas[editing?.type];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (widget.header case final header?) ...[
                header,
                const SizedBox(height: 20),
              ],
              Text(
                'Where is your money right now?',
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap the ones you use. A rough amount is fine.',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _tiles(),
              if (more.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final type in more)
                        ActionChip(
                          avatar: const Icon(Icons.add, size: 18),
                          label: Text(_anotherLabels[type]!),
                          onPressed: () => _add(type),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              _Total(accounts: widget.accounts),
            ],
          ),
        ),
        if (editing != null && ideas != null)
          _NameStrip(
            key: ValueKey(editing.id),
            ideas: ideas,
            name: editing.name,
            onName: (name) => widget.onName(editing.id, name),
          ),
      ],
    );
  }
}

/// The top row of the keypad: same colour, edge to edge, no gap between.
class _NameStrip extends StatelessWidget {
  const _NameStrip({
    super.key,
    required this.ideas,
    required this.name,
    required this.onName,
  });

  final List<String> ideas;
  final String? name;
  final ValueChanged<String?> onName;

  Future<void> _ask(BuildContext context) async {
    final typed = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NameSheet(initial: name ?? ''),
    );
    if (typed == null) return;
    onName(typed.trim().isEmpty ? null : typed.trim());
  }

  Widget _chip(
    BuildContext context, {
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
    IconData? icon,
  }) {
    final colors = context.colors;
    final on = selected ? colors.onPrimaryContainer : colors.onSurface;
    return ChoiceChip(
      avatar: icon == null ? null : Icon(icon, size: 16, color: on),
      showCheckmark: false,
      label: Text(label),
      labelStyle: context.textTheme.labelLarge?.copyWith(color: on),
      backgroundColor: colors.surfaceContainer,
      selectedColor: colors.primaryContainer,
      side: BorderSide(
        color: selected ? colors.primaryContainer : colors.outlineVariant,
      ),
      selected: selected,
      onSelected: onSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final custom = name != null && !ideas.contains(name);
    return Material(
      color: context.colors.surfaceContainer,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // Lines up with the keys. The keypad adds the space below.
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: Row(
          children: [
            _chip(
              context,
              icon: Icons.edit,
              label: custom ? name! : 'Name it',
              selected: custom,
              onSelected: (_) => _ask(context),
            ),
            for (final idea in ideas) ...[
              const SizedBox(width: 8),
              _chip(
                context,
                label: idea,
                selected: idea == name,
                onSelected: (selected) => onName(selected ? idea : null),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.initial});

  final String initial;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keeps the sheet above the system keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ScrollHandle(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'What do you call it?',
                        style: context.textTheme.headlineSmall?.copyWith(
                          letterSpacing: -0.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ).phv(16, 8),
                const Divider(height: 1),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLength: 30,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(hintText: 'Salary account'),
                  onSubmitted: (_) => _save(),
                ).pa(16),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ).pa(16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({super.key, required this.type, required this.onTap});

  final StarterAccount type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final on = context.colors.onSurfaceVariant;
    final label = starterAccountLabels[type]!;
    return Semantics(
      button: true,
      label: 'Add $label',
      excludeSemantics: true,
      onTap: onTap,
      child: PressableScale(
        onTap: onTap,
        child: _TileFrame(
          type: type,
          label: label,
          fill: context.colors.surfaceContainerLow,
          on: on,
          faded: true,
          action: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(Icons.add_circle, color: on),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Tap to add',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.copyWith(color: on),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountTile extends StatefulWidget {
  const _AccountTile({
    super.key,
    required this.account,
    required this.label,
    required this.autofocus,
    required this.onFocusChange,
    required this.onRemove,
    required this.onAmount,
  });

  final DraftAccount account;
  final String label;
  final bool autofocus;
  final ValueChanged<bool> onFocusChange;
  final VoidCallback? onRemove;
  final ValueChanged<Money> onAmount;

  @override
  State<_AccountTile> createState() => _AccountTileState();
}

class _AccountTileState extends State<_AccountTile> {
  late final _controller = TextEditingController(
    text:
        widget.account.amount == Money.zero
            ? ''
            : widget.account.amount.toInput,
  );
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_focusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _focusChanged() {
    setState(() {});
    widget.onFocusChange(_focus.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.account.type;
    final colors = _accountColors(context.colors, type);
    final on = colors.on;
    final label =
        type == StarterAccount.card ? '${widget.label} due' : widget.label;
    final style = context.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: on,
    );
    return PressableScale(
      onTap: _focus.requestFocus,
      child: _TileFrame(
        type: type,
        label: label,
        fill: colors.fill,
        on: on,
        outlined: _focus.hasFocus,
        action:
            widget.onRemove == null
                ? null
                : IconButton(
                  onPressed: widget.onRemove,
                  tooltip: 'Remove ${widget.label}',
                  iconSize: 18,
                  color: on,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 40,
                  ),
                  icon: const Icon(Icons.close),
                ),
        child: Row(
          children: [
            ExcludeSemantics(child: Text('₹', style: style)),
            const SizedBox(width: 2),
            Expanded(
              child: Semantics(
                label: '$label amount',
                child: KeypadField(
                  mode: KeypadMode.money,
                  controller: _controller,
                  focusNode: _focus,
                  style: style,
                  // A saved draft may hold a negative balance. Keep it
                  // editable.
                  formatters: [MoneyInputFormatter(allowNegative: true)],
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: '0',
                    hintStyle: style?.copyWith(
                      color: on.withValues(alpha: 0.5),
                    ),
                  ),
                  onChanged:
                      (value) =>
                          widget.onAmount(Money.tryParse(value) ?? Money.zero),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The shared shape of a tile, so every tile has the same height.
class _TileFrame extends StatelessWidget {
  const _TileFrame({
    required this.type,
    required this.label,
    required this.fill,
    required this.on,
    required this.child,
    this.action,
    this.faded = false,
    this.outlined = false,
  });

  final StarterAccount type;
  final String label;
  final Color fill;
  final Color on;
  final Widget child;
  final Widget? action;
  final bool faded;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration:
          reduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 10),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          width: 2,
          color: outlined ? on : on.withValues(alpha: 0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Opacity(
                  opacity: faded ? 0.6 : 1,
                  child: Text(
                    starterAccountEmoji[type]!,
                    style: const TextStyle(fontSize: 24),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
                const Spacer(),
                if (action case final action?) action,
              ],
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleSmall?.copyWith(color: on),
          ),
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(24) * 1.5,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// What the user can spend, split by where it sits. Card dues come off it.
class _Total extends StatelessWidget {
  const _Total({required this.accounts});

  final List<DraftAccount> accounts;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final available = availableMoney(accounts);
    final short = available != null && available < Money.zero;
    final cards = accounts.where((a) => a.type == StarterAccount.card);
    final due = cards.fold<Money>(Money.zero, (sum, a) => sum + a.amount);
    final shown = short ? -available : available ?? Money.zero;
    final label = short ? 'Short after your card due' : 'Yours to spend';
    final note =
        available == null
            ? 'Add an amount and watch this fill up.'
            : short
            ? 'Good to know before you set a budget.'
            : due > Money.zero
            ? 'After ${due.toWholeAmount} for your '
                '${cards.length == 1 ? 'card' : 'cards'}.'
            : "Next, we'll check your budget against this.";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.textTheme.titleSmall),
          Semantics(
            label: shown.toWholeAmount,
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AnimatedFlipCounter(
                prefix: '₹',
                value: shown.rupees.round(),
                duration:
                    reduceMotion(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                textStyle: context.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                  color: short ? colors.error : colors.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _SplitBar(accounts: accounts),
          const SizedBox(height: 8),
          Text(
            note,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// One coloured piece per account, in the colour of its tile.
class _SplitBar extends StatelessWidget {
  const _SplitBar({required this.accounts});

  final List<DraftAccount> accounts;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ordered = _byType(accounts);
    int share(DraftAccount a) => math.max(0, a.amount.paise);
    final total = ordered.fold(0, (sum, a) => sum + share(a));
    final duration =
        reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 300);

    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 12,
        color: colors.surfaceContainerHighest,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Keeps two accounts of one colour apart. The last gap falls
            // outside the bar.
            const gap = 2.0;
            final full = constraints.maxWidth + gap;
            final pieces = <Widget>[];
            var left = 0.0;
            for (final account in ordered) {
              final width =
                  total == 0 ? 0.0 : full * share(account) / total;
              pieces.add(
                AnimatedPositioned(
                  key: ValueKey(account.id),
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  left: left,
                  width: math.max(0, width - gap),
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(
                    color: _accountColors(colors, account.type).fill,
                  ),
                ),
              );
              left += width;
            }
            return Stack(children: pieces);
          },
        ),
      ),
    );
  }
}
