import 'package:firebase_core/firebase_core.dart';
import 'package:kuber/env/app_env.dart';

/// Created by Balaji Malathi on 4/18/2025 at 19:48.
Future initFirebase({AppEnvironment? appEnv}) async {
  final options = AppEnvironment().firebaseOptions;

  // Messaging talks to the default Firebase app. Android may already have
  // created it from google-services.json; iOS needs an explicit init.
  final hasDefault = Firebase.apps.any(
    (app) => app.name == defaultFirebaseAppName,
  );
  if (!hasDefault) {
    await Firebase.initializeApp(options: options);
  }

  await Firebase.initializeApp(
    name: 'Firebase_${appEnv?.appEnvType.name ?? 'dev'}',
    options: options,
  );
}
