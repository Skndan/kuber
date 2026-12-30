import 'package:kuber/features/debug/domain/notification_probe.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';


/// Floating button that opens [NotificationProbeView] and hides while it is open.
class NotificationProbeLauncher extends StatefulWidget {
  const NotificationProbeLauncher({super.key, required this.onOpen});

  final Future<void> Function() onOpen;

  @override
  State<NotificationProbeLauncher> createState() =>
      _NotificationProbeLauncherState();
}

class _NotificationProbeLauncherState extends State<NotificationProbeLauncher> {
  bool _open = false;

  Future<void> _launch() async {
    setState(() => _open = true);
    await widget.onOpen();
    if (mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_open) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: FloatingActionButton.small(
        heroTag: null,
        onPressed: _launch,
        child: const Icon(
          Icons.bug_report,
          semanticLabel: 'Payment notifications',
        ),
      ),
    );
  }
}

class NotificationProbeView extends StatelessWidget {
  const NotificationProbeView({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Theme.of(context);
    // The app theme makes every button full width, which breaks ListTile.
    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: app.colorScheme.primary,
          brightness: app.brightness,
        ),
      ),
      child: const _ProbePage(),
    );
  }
}

class _ProbePage extends StatefulWidget {
  const _ProbePage();

  @override
  State<_ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends State<_ProbePage> with WidgetsBindingObserver {
  late final _service = context.read<NotificationProbe>();
  bool _enabled = false;
  bool _failed = false;
  List<ProbeApp> _apps = [];
  List<NotificationSample> _samples = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _run(_load);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _run(_load);
  }

  Future<void> _run(Future<void> Function() action) async {
    var failed = false;
    try {
      await action();
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => _failed = failed);
  }

  Future<void> _load() async {
    _enabled = await _service.isEnabled();
    _apps = await _service.getApps();
    _samples = await _service.readSamples();
  }

  Future<void> _confirmClear() async {
    final theme = Theme.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (context) => Theme(
            data: theme,
            child: AlertDialog(
              title: const Text('Delete all recorded notifications?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ),
    );
    if (ok != true) return;
    await _run(() async {
      await _service.clear();
      await _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment log'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => _run(_load),
          ),
          IconButton(
            tooltip: 'Export',
            icon: const Icon(Icons.ios_share),
            onPressed: _samples.isEmpty ? null : () => _run(_service.export),
          ),
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.delete_outline),
            onPressed: _samples.isEmpty ? null : _confirmClear,
          ),
        ],
      ),
      body: ListView(
        children: [
          if (_failed)
            const ListTile(title: Text('Something went wrong. Tap Refresh.')),
          ListTile(
            title: Text(
              _enabled
                  ? 'Notification access is on'
                  : 'Notification access is off',
            ),
            subtitle: const Text(
              'Recordings stay on this phone until you export them.',
            ),
            trailing: TextButton(
              onPressed: () => _run(_service.openSettings),
              child: const Text('Settings'),
            ),
          ),
          ExpansionTile(
            title: const Text('Apps to record'),
            children: [
              for (final app in _apps)
                SwitchListTile(
                  title: Text(app.label),
                  value: app.enabled,
                  onChanged:
                      (value) => _run(() async {
                        await _service.setAppEnabled(app.packageName, value);
                        await _load();
                      }),
                ),
            ],
          ),
          if (_samples.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No notifications recorded yet')),
            ),
          for (final s in _samples)
            ListTile(
              title: Text('${s.appLabel}: ${s.title}'),
              subtitle: Text(
                '${s.redacted ? '[Hidden by Android] ' : ''}${s.text}\n${s.postedAt}',
              ),
              isThreeLine: true,
            ),
        ],
      ),
    );
  }
}
