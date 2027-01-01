import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/widgets.dart';

/// Where a home-screen widget save reaches the open app.
const widgetSavePort = 'kuber.widget_save';

/// Called from the widget's isolate after it saves. Does nothing when the app
/// is closed.
void notifyAppOfWidgetSave() =>
    IsolateNameServer.lookupPortByName(widgetSavePort)?.send(null);

/// Reloads data that the home-screen widget may have changed.
///
/// The widget saves from its own isolate and database connection, so the app
/// does not see the write by itself. Resuming covers a save made while the app
/// was in the background. The port covers one that finishes after resuming.
class RefreshOnResume extends StatefulWidget {
  const RefreshOnResume({
    super.key,
    required this.onRefresh,
    this.onHide,
    required this.child,
  });

  final VoidCallback onRefresh;
  final VoidCallback? onHide;
  final Widget child;

  @override
  State<RefreshOnResume> createState() => _RefreshOnResumeState();
}

class _RefreshOnResumeState extends State<RefreshOnResume> {
  late final AppLifecycleListener _lifecycle;
  final _saves = ReceivePort();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => widget.onRefresh(),
      onHide: () => widget.onHide?.call(),
    );
    IsolateNameServer.removePortNameMapping(widgetSavePort);
    IsolateNameServer.registerPortWithName(_saves.sendPort, widgetSavePort);
    _saves.listen((_) => widget.onRefresh());
  }

  @override
  void dispose() {
    IsolateNameServer.removePortNameMapping(widgetSavePort);
    _saves.close();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
