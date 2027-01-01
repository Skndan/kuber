import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/app/router/routes.dart';
import 'package:kuber/core/base/base_state.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/onboarding/presentation/widgets/poster.dart';
import 'package:kuber/features/widget/domain/home_widget_publisher.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/features/widget/presentation/home_widget_preview.dart';
import 'package:kuber/features/widget/presentation/widget_settings_viewmodel.dart';
import 'package:kuber/features/widget/presentation/widget_shortcut_form.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';
import 'package:kuber/product/components/ui/callout.dart';
import 'package:kuber/product/components/ui/toast.dart';

class WidgetSettingsView extends StatefulWidget {
  const WidgetSettingsView({super.key});

  @override
  State<WidgetSettingsView> createState() => _WidgetSettingsViewState();
}

class _WidgetSettingsViewState
    extends BaseState<WidgetSettingsView, WidgetSettingsViewModel> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    model.load.execute();
    // The launcher's prompt covers the app, so its result shows on return.
    _lifecycle = AppLifecycleListener(onResume: model.load.execute);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _openForm([WidgetShortcut? existing]) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.colors.surface,
    builder:
        (context) => WidgetShortcutForm(
          cashAccounts: model.cashAccounts,
          debitCategories: model.debitCategories,
          existing: existing,
          onSave: (draft) async {
            await model.save.execute(draft);
            if (model.save.error) {
              throw const FormatException('Could not save. Try again.');
            }
          },
          onDelete:
              existing == null ? null : () => model.delete.execute(existing.id),
        ),
  );

  Future<void> _addAccount() async {
    await context.push(Routes.accountForm);
    await model.load.execute();
  }

  Future<void> _addToHome() async {
    await model.addToHome.execute();
    if (mounted && model.addToHome.error) {
      showToast('Could not open the prompt. Add it from your widget list.');
    }
  }

  Color _color(WidgetShortcut shortcut) => switch (model.categoryOf(shortcut)) {
    final category? => Color(category.color),
    null => context.colors.outline,
  };

  String _emoji(WidgetShortcut shortcut) =>
      model.categoryOf(shortcut)?.icon ?? '❔';

  String _amount(WidgetShortcut shortcut) => '₹${shortcut.amount.toInput}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home screen widget')),
      body:
          !model.loaded
              ? const SizedBox.shrink()
              : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _stage(),
                  const SizedBox(height: 12),
                  _placement(),
                  const SizedBox(height: 24),
                  if (model.cashAccounts.isEmpty)
                    CalloutBox(
                      type: CalloutType.info,
                      icon: '💵',
                      title: 'Add a Cash account first',
                      subtitle: 'The widget takes each expense from it',
                      onTap: _addAccount,
                    )
                  else ...[
                    _heading(
                      'Shortcuts',
                      '${model.shortcuts.length} of $maxWidgetShortcuts',
                    ),
                    if (model.shortcuts.isNotEmpty) _shortcuts(),
                    if (model.shortcuts.length < maxWidgetShortcuts) _addRow(),
                    if (model.suggestions.isNotEmpty && model.canAdd) ...[
                      const SizedBox(height: 24),
                      _heading('You log these often'),
                      for (final suggestion in model.suggestions)
                        _suggestion(suggestion),
                    ],
                  ],
                ],
              ),
    );
  }

  /// The widget on a colored panel, as it looks on a wallpaper.
  Widget _stage() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
    decoration: BoxDecoration(
      color: context.lime.background,
      borderRadius: BorderRadius.circular(16),
    ),
    child: HomeWidgetPreview(
      tiles: [
        for (final shortcut in model.shortcuts)
          (
            emoji: _emoji(shortcut),
            label: shortcut.label,
            amount: _amount(shortcut),
            color: _color(shortcut),
          ),
      ],
    ),
  );

  Widget _placement() {
    if (model.placement == WidgetPlacement.canAdd &&
        model.shortcuts.isNotEmpty) {
      return FilledButton(
        onPressed: _addToHome,
        child: const Text('Add to home screen'),
      );
    }
    return Text(
      switch (model.placement) {
        WidgetPlacement.added =>
          'On your home screen. One tap saves the expense.',
        WidgetPlacement.canAdd =>
          'Add a shortcut, then place the widget on your home screen.',
        WidgetPlacement.manual =>
          'Long-press your home screen, choose Widgets, then Kuber.',
      },
      textAlign: TextAlign.center,
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    );
  }

  Widget _heading(String title, [String? trailing]) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            title,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
      ],
    ),
  );

  Widget _shortcuts() => ReorderableListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    buildDefaultDragHandles: false,
    itemCount: model.shortcuts.length,
    onReorderItem: (from, to) => model.reorder.execute((from: from, to: to)),
    proxyDecorator:
        (child, _, _) => Material(color: Colors.transparent, child: child),
    itemBuilder: (context, index) {
      final shortcut = model.shortcuts[index];
      final category = model.categoryOf(shortcut);
      final account = model.accountOf(shortcut);
      return Padding(
        key: ValueKey(shortcut.id),
        padding: const EdgeInsets.only(bottom: 8),
        child: _row(
          onTap: () => _openForm(shortcut),
          emoji: _emoji(shortcut),
          color: _color(shortcut),
          title: shortcut.label,
          subtitle:
              category == null || account == null
                  ? 'Tap to choose a category and account'
                  : '${category.name} · ${account.name ?? 'Cash'}',
          problem: category == null || account == null,
          amount: _amount(shortcut),
          trailing:
              model.shortcuts.length < 2
                  ? const SizedBox(width: 16)
                  : ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Icon(
                        Icons.drag_indicator_rounded,
                        semanticLabel: 'Reorder ${shortcut.label}',
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
        ),
      );
    },
  );

  Widget _suggestion(WidgetShortcut suggestion) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: _row(
      onTap: () => model.pinSuggestion.execute(suggestion),
      emoji: _emoji(suggestion),
      color: _color(suggestion),
      title: suggestion.label,
      subtitle: model.categoryOf(suggestion)?.name ?? '',
      amount: _amount(suggestion),
      trailing: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: context.lime.background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Pin',
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.lime.foreground,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _addRow() => Semantics(
    button: true,
    child: PressableScale(
      onTap: model.canAdd ? _openForm : null,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.outlineVariant, width: 1.5),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Icon(Icons.add_rounded, color: context.colors.onSurface),
            ),
            const SizedBox(width: 12),
            Text(
              'Add shortcut',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _row({
    required VoidCallback onTap,
    required String emoji,
    required Color color,
    required String title,
    required String subtitle,
    required String amount,
    required Widget trailing,
    bool problem = false,
  }) => Semantics(
    button: true,
    child: PressableScale(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: widgetTileAlpha),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExcludeSemantics(
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: problem ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color:
                          problem
                              ? context.colors.error
                              : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amount,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            trailing,
          ],
        ),
      ),
    ),
  );
}
