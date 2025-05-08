import 'package:kuber/env/app_env.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Created by Balaji Malathi on 5/8/2025 at 14:21.
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  SupabaseService._internal();

  static SupabaseService get instance => _instance;

  Future<void> init(AppEnvironment? env) async {
    await Supabase.initialize(
      url: 'https://viccdisccxcotoiifpjp.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZpY2NkaXNjY3hjb3RvaWlmcGpwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDY2OTQ1NDksImV4cCI6MjA2MjI3MDU0OX0.gQ--PmmZ-dduYqlyxfMOnf5R3za5YKuTfJVfXI0JImU',
    );
  }
}

final supabase = Supabase.instance.client;
