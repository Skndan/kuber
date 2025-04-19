import 'package:firebase_core/firebase_core.dart';
import 'package:kuber/config/firebase/dev_firebase_options.dart';

import 'app_env.dart';

/// Created by Balaji Malathi on 4/18/2025 at 19:26.
class DevEnvironment extends AppEnvironment {
  DevEnvironment() : super.public();

  @override
  AppEnvType get appEnvType => AppEnvType.dev;

  @override
  String get baseUrl => 'https://abcduat1.abcscuat.com/';

  @override
  FirebaseOptions get firebaseOptions => DevFirebaseOptions.currentPlatform;

}
