import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kuber/core/base/base_model.dart';
import 'package:provider/provider.dart';

/// A route that creates a ViewModel when opened and disposes it when closed.
GoRoute viewModelRoute<M extends BaseModel>({
  required String path,
  required Create<M> create,
  required Widget Function(BuildContext, GoRouterState) builder,
  bool fullscreenDialog = false,
  bool isTab = false,
  GoRouterRedirect? redirect,
}) => pageRoute(
  path,
  (_, state) => ChangeNotifierProvider<M>(
    create: create,
    child: Builder(builder: (context) => builder(context, state)),
  ),
  fullscreenDialog: fullscreenDialog,
  isTab: isTab,
  redirect: redirect,
);

/// A route whose page has no ViewModel of its own.
GoRoute pageRoute(
  String path,
  Widget Function(BuildContext, GoRouterState) builder, {
  bool fullscreenDialog = false,
  bool isTab = false,
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: path,
  redirect: redirect,
  pageBuilder: (context, state) {
    final child = builder(context, state);
    return isTab
        ? NoTransitionPage<Object?>(key: state.pageKey, child: child)
        : MaterialPage<Object?>(
          key: state.pageKey,
          fullscreenDialog: fullscreenDialog,
          child: child,
        );
  },
);
