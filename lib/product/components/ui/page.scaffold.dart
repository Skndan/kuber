import 'dart:math';

import 'package:flutter/material.dart';

/// Created by Balaji Malathi on 4/23/2025 at 12:26.
class PageScaffold extends StatefulWidget {
  final Widget child;
  final List<Widget>? actions;
  final String title;

  const PageScaffold({
    super.key,
    required this.child,
    required this.title,
    this.actions,
  });

  @override
  State<PageScaffold> createState() => _PageScaffoldState();
}

class _PageScaffoldState extends State<PageScaffold>
    with TickerProviderStateMixin {
  static const _kBasePadding = 8.0;
  static const kExpandedHeight = 140.0;

  final ValueNotifier<double> _titlePaddingNotifier = ValueNotifier(
    _kBasePadding,
  );

  final _scrollController = ScrollController();

  double get _horizontalTitlePadding {
    const kCollapsedPadding = 60.0;

    if (_scrollController.hasClients) {
      return min(
        _kBasePadding + kCollapsedPadding,
        _kBasePadding +
            (kCollapsedPadding * _scrollController.offset) /
                (kExpandedHeight - kToolbarHeight),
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
            expandedHeight: kExpandedHeight,
            floating: true,
            pinned: true,
            actions: widget.actions,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              centerTitle: false,
              titlePadding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 0,
              ),
              title: ValueListenableBuilder<double>(
                valueListenable: _titlePaddingNotifier,
                builder: (context, value, child) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: value),
                    child: Text(
                      widget.title,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  );
                },
              ),
            ),
          ),
        ];
      },
      body: widget.child,
    );
  }
}
