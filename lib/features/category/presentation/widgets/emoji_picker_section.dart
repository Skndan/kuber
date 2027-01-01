import 'dart:math' as math;

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emoji_data;
import 'package:flutter/material.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/features/category/presentation/emoji_search.dart';
import 'package:kuber/product/components/motion/pressable_scale.dart';
import 'package:kuber/product/components/motion/reduce_motion.dart';

const _sections = {
  emoji_data.Category.FOODS: ('🍕', 'Food'),
  emoji_data.Category.ACTIVITIES: ('🎮', 'Fun'),
  emoji_data.Category.TRAVEL: ('✈️', 'Travel'),
  emoji_data.Category.OBJECTS: ('💡', 'Things'),
  emoji_data.Category.ANIMALS: ('🐶', 'Nature'),
  emoji_data.Category.SMILEYS: ('😀', 'People'),
  emoji_data.Category.SYMBOLS: ('💜', 'Symbols'),
  emoji_data.Category.FLAGS: ('🏁', 'Flags'),
};

/// An emoji picker that lives in the page's own scroll view.
///
/// The search field and section chips pin to the top while the grid scrolls,
/// and everything is tinted with the category's [color].
class EmojiPickerSection extends StatefulWidget {
  const EmojiPickerSection({
    super.key,
    required this.selected,
    required this.color,
    required this.categoryName,
    required this.onSelected,
  });

  final String selected;
  final Color color;

  /// Drives the suggestions shown above the grid.
  final String categoryName;
  final ValueChanged<String> onSelected;

  @override
  State<EmojiPickerSection> createState() => _EmojiPickerSectionState();
}

class _EmojiPickerSectionState extends State<EmojiPickerSection> {
  static const _gutter = 16.0;
  static const _minCellExtent = 52.0;

  /// Lower bound of the pinned header, used to size the space below the grid.
  static const _minHeaderExtent = 112.0;

  final _anchor = GlobalKey();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  late Map<emoji_data.Category, List<String>> _emojis;
  late EmojiSearch _search;
  late emoji_data.Category _section;
  List<String> _results = const [];
  List<String> _suggestions = const [];

  String get _query => _searchController.text.trim();

  @override
  void initState() {
    super.initState();
    _index(categoryIconEmojis);
    _section = _sectionOf(widget.selected);
    _searchFocus.addListener(_onSearchFocus);
    _dropUnsupported();
  }

  @override
  void didUpdateWidget(EmojiPickerSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryName != widget.categoryName) {
      _suggestions = _search.suggest(widget.categoryName);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _index(List<emoji_data.CategoryEmoji> sections) {
    _emojis = {
      for (final section in sections)
        section.category: [for (final emoji in section.emoji) emoji.emoji],
    };
    _search = EmojiSearch(sections);
    _results = _search.find(_query);
    _suggestions = _search.suggest(widget.categoryName);
  }

  /// Older Android versions cannot draw the newest emojis.
  Future<void> _dropUnsupported() async {
    final supported = await emoji_data.EmojiPickerUtils().filterUnsupported(
      categoryIconEmojis,
    );
    if (mounted) setState(() => _index(supported));
  }

  emoji_data.Category _sectionOf(String emoji) {
    // The default bulb is a placeholder, so new categories start on food.
    if (widget.categoryName.isEmpty) return emoji_data.Category.FOODS;
    final target = normalizeEmoji(emoji);
    return _sections.keys.firstWhere(
      (section) => _emojis[section]!.any((e) => normalizeEmoji(e) == target),
      orElse: () => emoji_data.Category.FOODS,
    );
  }

  void _onSearchFocus() {
    if (_searchFocus.hasFocus) _scrollToPicker();
  }

  void _scrollToPicker() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final anchor = _anchor.currentContext;
      if (!mounted || anchor == null) return;
      Scrollable.ensureVisible(
        anchor,
        duration:
            reduceMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _onQueryChanged(String _) {
    setState(() => _results = _search.find(_query));
    _scrollToPicker();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _results = const []);
  }

  void _openSection(emoji_data.Category section) {
    _searchFocus.unfocus();
    _clearSearch();
    setState(() => _section = section);
    _scrollToPicker();
  }

  void _select(String emoji) {
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onSelected(emoji);
  }

  @override
  Widget build(BuildContext context) {
    final searching = _query.isNotEmpty;
    final emojis = searching ? _results : _emojis[_section] ?? const <String>[];
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(_gutter, 24, _gutter, 0),
            child: Text(
              'Choose category icon',
              style: context.textTheme.bodyMedium,
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(key: _anchor)),
        PinnedHeaderSliver(child: _header(context, searching)),
        if (!searching && _suggestions.isNotEmpty)
          SliverToBoxAdapter(child: _suggestionRow(context)),
        if (searching && emojis.isEmpty)
          SliverToBoxAdapter(child: _noMatches(context)),
        _grid(emojis),
      ],
    );
  }

  Widget _header(BuildContext context, bool searching) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _gutter),
            child: Row(
              children: [
                _SelectedEmoji(emoji: widget.selected, color: widget.color),
                const SizedBox(width: 12),
                Expanded(child: _searchField()),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: _gutter),
            child: Row(
              children: [
                for (final MapEntry(key: section, value: (emoji, label))
                    in _sections.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _SectionChip(
                      emoji: emoji,
                      label: label,
                      color: widget.color,
                      selected: !searching && section == _section,
                      onTap: () => _openSection(section),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _searchField() => TextField(
    controller: _searchController,
    focusNode: _searchFocus,
    autocorrect: false,
    textInputAction: TextInputAction.search,
    onChanged: _onQueryChanged,
    decoration: InputDecoration(
      hintText: 'Search emojis',
      prefixIcon: const Icon(Icons.search_rounded),
      suffixIcon:
          _searchController.text.isEmpty
              ? null
              : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded),
                onPressed: _clearSearch,
              ),
    ),
  );

  Widget _suggestionRow(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _gutter),
          child: Text(
            'Goes with “${widget.categoryName.trim()}”',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: _gutter),
          child: Row(
            children: [
              for (final emoji in _suggestions)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SizedBox.square(
                    dimension: _minCellExtent,
                    child: _cell(
                      emoji,
                      background: context.colors.surfaceContainer,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _noMatches(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(_gutter, 24, _gutter, 0),
    child: Column(
      children: [
        Text(
          'No emoji for “$_query”',
          textAlign: TextAlign.center,
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Try a simpler word, like food or car',
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );

  Widget _grid(List<String> emojis) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.crossAxisExtent - _gutter * 2;
      final columns = math.max(1, width ~/ _minCellExtent);
      final height = (emojis.length / columns).ceil() * width / columns;
      // Without this space a short result list would shrink the page and
      // throw the search field down the screen while typing.
      final space =
          constraints.viewportMainAxisExtent - _minHeaderExtent - height;
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(
          _gutter,
          0,
          _gutter,
          math.max(_gutter, space),
        ),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
          ),
          itemCount: emojis.length,
          itemBuilder: (_, index) => _cell(emojis[index]),
        ),
      );
    },
  );

  Widget _cell(String emoji, {Color? background}) => _EmojiCell(
    key: ValueKey(emoji),
    emoji: emoji,
    color: widget.color,
    background: background,
    selected: normalizeEmoji(emoji) == normalizeEmoji(widget.selected),
    onTap: () => _select(emoji),
  );
}

class _SelectedEmoji extends StatelessWidget {
  const _SelectedEmoji({required this.emoji, required this.color});

  final String emoji;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    return Semantics(
      label: 'Selected icon',
      child: AnimatedContainer(
        duration: still ? Duration.zero : const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedSwitcher(
          duration: still ? Duration.zero : const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder:
              (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
          child: Text(
            emoji,
            key: ValueKey(emoji),
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 26),
          ),
        ),
      ),
    );
  }
}

/// Shows only its emoji until selected, then opens up to reveal its label.
class _SectionChip extends StatelessWidget {
  const _SectionChip({
    required this.emoji,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration =
        reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 240);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: PressableScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          height: 44,
          constraints: const BoxConstraints(minWidth: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color:
                selected
                    ? color.withValues(alpha: 0.35)
                    : context.colors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedSize(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  emoji,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 18),
                ),
                if (selected) ...[
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colors.onSurface,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmojiCell extends StatelessWidget {
  const _EmojiCell({
    super.key,
    required this.emoji,
    required this.color,
    required this.selected,
    required this.onTap,
    this.background,
  });

  final String emoji;
  final Color color;
  final Color? background;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
            reduceMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 160),
        margin: const EdgeInsets.all(2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              selected
                  ? color.withValues(alpha: 0.35)
                  : background ?? Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            width: 2,
            color: selected ? color : Colors.transparent,
          ),
        ),
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: const TextStyle(fontSize: 28),
        ),
      ),
    ),
  );
}
