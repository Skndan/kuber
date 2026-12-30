import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:kuber/product/db/db.dart';

/// Opens a throwaway Isar database that is deleted after the current test.
Future<DatabaseService> openTestDatabase() async {
  final config =
      jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
          as Map<String, dynamic>;
  final package = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'isar_flutter_libs');
  final root = Uri.parse(package['rootUri'] as String).toFilePath();
  await Isar.initializeIsarCore(
    libraries: {
      Abi.current():
          Platform.isMacOS
              ? '$root/macos/libisar.dylib'
              : '$root/linux/libisar.so',
    },
  );
  final dir = await Directory.systemTemp.createTemp('kuber_isar');
  final isar = await Isar.open(
    DatabaseService.schemas,
    directory: dir.path,
    name: 'test_${dir.path.hashCode}',
    inspector: false,
  );
  addTearDown(() async {
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });
  return DatabaseService.withIsar(isar);
}
