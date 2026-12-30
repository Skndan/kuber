import 'package:kuber/env/app_env.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


/// Created by Balaji Malathi on 5/8/2025 at 14:21.
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  SupabaseService._internal();

  static SupabaseService get instance => _instance;

  SupabaseClient get client => Supabase.instance.client;

  Future<void> init(AppEnvironment? env) async {
    await Supabase.initialize(
      url: env?.supabaseUrl ?? '',
      anonKey: env?.supabaseAnonKey ?? '',
    );
  }
}
