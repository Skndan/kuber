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

  @override
  String get supabaseUrl => 'https://viccdisccxcotoiifpjp.supabase.co';

  @override
  String get supabaseAnonKey => 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZpY2NkaXNjY3hjb3RvaWlmcGpwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDY2OTQ1NDksImV4cCI6MjA2MjI3MDU0OX0.gQ--PmmZ-dduYqlyxfMOnf5R3za5YKuTfJVfXI0JImU';

}
