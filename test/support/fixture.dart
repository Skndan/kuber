import 'package:kuber/features/account/data/isar_account_repository.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/category/data/isar_category_repository.dart';
import 'package:kuber/features/session/data/isar_user_repository.dart';
import 'package:kuber/features/session/data/prefs_session_repository.dart';
import 'package:kuber/product/db/db.dart';
import 'package:kuber/product/db/schema/user.schema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_database.dart';

/// Real repositories over a throwaway database with one signed-in user.
class Fixture {
  Fixture._(this.db, this.userId);

  static Future<Fixture> create() async {
    SharedPreferences.setMockInitialValues({});
    await LocalManager.preferencesInit();
    final db = await openTestDatabase();
    final id = await IsarUserRepository(db).save(
      User()
        ..deviceId = 'device-1'
        ..email = 'fixture@example.com',
    );
    await PrefsSessionRepository(
      LocalManager.instance,
    ).start(userId: id, suid: 'suid-1');
    return Fixture._(db, id);
  }

  final DatabaseService db;
  final int userId;
  final session = PrefsSessionRepository(LocalManager.instance);
  late final users = IsarUserRepository(db);
  late final categories = IsarCategoryRepository(db);
  late final accounts = IsarAccountRepository(db);
}
