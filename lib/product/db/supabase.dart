import 'package:isar/isar.dart';
import 'package:kuber/env/app_env.dart';
import 'package:kuber/product/db/schema/category.schema.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'db.dart';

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

  Future<void> syncToSupabase() async {



    final unsynced = await db.category.filter().isSyncedEqualTo(false).findAll();

    // for (final model in unsynced) {
    //   final response = await supabase.from('my_models').upsert({
    //     'id': model.serverId ?? model.id, // Use existing or assign UUID
    //     'biceps': model.biceps,
    //     'updated_at': model.updatedAt.toIso8601String(),
    //   }).execute();
    //
    //   if (response.error == null) {
    //     isar.writeTxnSync(() {
    //       model.isSynced = true;
    //       if (model.serverId == null) {
    //         model.serverId = response.data['id'];
    //       }
    //       isar.myModels.putSync(model);
    //     });
    //   }
    // }
  }

}

final supabase = Supabase.instance.client;
