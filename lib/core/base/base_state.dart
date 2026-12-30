import 'package:flutter/material.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:kuber/locator.dart';

/// Owns the ViewModel for a page [State].
///
/// Subclasses call [super.initState] first, then initialize [model]
/// (`setContext`, `init`, first load). Override [createModel] only in tests.
abstract class BaseState<W extends StatefulWidget, M extends BaseModel>
    extends State<W> {
  late final M model;

  M createModel() => locator<M>();

  void _onModelChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    model = createModel();
    model.addListener(_onModelChanged);
  }

  @override
  void dispose() {
    model.removeListener(_onModelChanged);
    model.dispose();
    super.dispose();
  }
}
