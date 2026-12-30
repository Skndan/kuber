import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/notifier/theme_notifier.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/supabase.dart';
import 'package:kuber/product/service/device.service.dart';
import 'package:kuber/product/service/notification.service.dart';
import 'package:kuber/view/consent/consent.service.dart';
import 'package:kuber/view/consent/sms.service.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// App-wide dependencies, ordered services, repositories, use cases, notifiers.
List<SingleChildWidget> appProviders({
  required LocalManager localManager,
  required DatabaseService database,
}) => [
  // Services
  Provider<LocalManager>.value(value: localManager),
  Provider<DatabaseService>.value(value: database),
  Provider<ConsentService>.value(value: ConsentService.instance),
  Provider<NotificationService>.value(value: NotificationService.instance),
  Provider<SMSService>.value(value: SMSService.instance),
  Provider<SupabaseService>.value(value: SupabaseService.instance),
  Provider<DeviceInfoService>.value(value: DeviceInfoService.instance),

  // Repositories

  // Use cases

  // Notifiers
  ChangeNotifierProvider<ThemeNotifier>(create: (_) => ThemeNotifier()),
];
