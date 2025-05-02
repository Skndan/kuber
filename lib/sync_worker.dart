import 'package:workmanager/workmanager.dart';

/// Created by Balaji Malathi on 4/22/2025 at 19:15.
void syncSmsData() {
  // This function will be triggered every 15 minutes
  // print("Syncing SMS data...");

  // Headless Drift Method to sync by timestamp,
}

// Register your worker in the main file
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) {
    // Handle background task
    syncSmsData();
    return Future.value(true);
  });
}
