import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:26.
class PageScaffold extends StatefulWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? logo;
  final Widget child;

  const PageScaffold({
    super.key,
    required this.title,
    this.actions,
    this.logo,
    required this.child,
  });

  @override
  State<PageScaffold> createState() => _PageScaffoldState();
}

class _PageScaffoldState extends State<PageScaffold>
    with TickerProviderStateMixin {
  static const _kBasePadding = 8.0;
  static const kExpandedHeight = 140.0;
  static const _kLogoExpandedHeight = 168.0;

  final ValueNotifier<double> _titlePaddingNotifier = ValueNotifier(
    _kBasePadding,
  );

  final _scrollController = ScrollController();

  double get _expandedHeight =>
      widget.logo == null ? kExpandedHeight : _kLogoExpandedHeight;

  double get _horizontalTitlePadding {
    const kCollapsedPadding = 60.0;

    if (_scrollController.hasClients) {
      return min(
        _kBasePadding + kCollapsedPadding,
        _kBasePadding +
            (kCollapsedPadding * _scrollController.offset) /
                (_expandedHeight - kToolbarHeight),
      );
    }

    return _kBasePadding > 68 ? _kBasePadding : 68;
  }

  @override
  Widget build(BuildContext context) {
    _scrollController.addListener(() {
      _titlePaddingNotifier.value = _horizontalTitlePadding;
    });
    return NestedScrollView(
      controller: _scrollController,
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [
          SliverAppBar(
            expandedHeight: _expandedHeight,
            floating: true,
            pinned: true,
            centerTitle: widget.logo != null,
            actions: widget.actions,
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            flexibleSpace:
                widget.logo == null
                    ? _titleBar(context)
                    : _logoBar(context),
          ),
        ];
      },
      body: widget.child,
    );
  }

  Widget _titleBar(BuildContext context) {
    return FlexibleSpaceBar(
      collapseMode: CollapseMode.pin,
      centerTitle: false,
      titlePadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 0),
      title: ValueListenableBuilder<double>(
        valueListenable: _titlePaddingNotifier,
        builder: (context, value, child) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: value),
            child: Text(
              widget.title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                letterSpacing: -1,
                fontWeight: FontWeight.w600,
                fontSize: 24,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _logoBar(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = _expandedHeight + top;
        final minH = kToolbarHeight + top;
        final t = ((maxH - constraints.maxHeight) / (maxH - minH)).clamp(
          0.0,
          1.0,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: Alignment(0, lerpDouble(0.05, 0, t)!),
              child: widget.logo,
            ),
            Align(
              alignment: Alignment(0, lerpDouble(0.62, 0.2, t)!),
              child: Opacity(
                opacity: (1 - t * 1.4).clamp(0.0, 1.0),
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    letterSpacing: -1,
                    fontWeight: FontWeight.w600,
                    fontSize: 24,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
