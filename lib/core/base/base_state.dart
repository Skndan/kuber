import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:provider/provider.dart';

/// Rebuilds a page [State] whenever its route-scoped ViewModel changes.
///
/// The route owns [model] and disposes it.
abstract class BaseState<W extends StatefulWidget, M extends BaseModel>
    extends State<W> {
  late final M model;

  void _onModelChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    model = context.read<M>();
    model.addListener(_onModelChanged);
  }

  @override
  void dispose() {
    model.removeListener(_onModelChanged);
    super.dispose();
  }
}
