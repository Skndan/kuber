import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _import = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

List<File> _dartFiles(String dir) =>
    Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();

String _path(File file) => file.path.replaceAll(r'\', '/');

final _database = [
  RegExp('^package:drift/'),
  RegExp(r'product/db/(app_database|tables|converters|mappers)\.dart'),
];

/// Resolves an import to a `package:` URI so relative paths are checked too.
String _resolve(File file, String uri) {
  if (uri.contains(':')) return uri;
  final path = Uri.parse(_path(file)).resolve(uri).path;
  return path.replaceFirst(RegExp('^lib/'), 'package:kuber/');
}

List<String> _violations(String layer, List<RegExp> banned) => [
  for (final file in _dartFiles('lib/features'))
    if (_path(file).split('/')[3] == layer)
      for (final match in _import.allMatches(file.readAsStringSync()))
        if (banned.any((b) => b.hasMatch(_resolve(file, match[1]!))))
          '${_path(file)} imports ${match[1]}',
];

RegExp _layer(String name) => RegExp('^package:kuber/features/[^/]+/$name/');

void main() {
  test('presentation does not reach into data sources', () {
    expect(
      _violations('presentation', [
        ..._database,
        _layer('data'),
      ]),
      isEmpty,
    );
  });

  test('domain depends on neither Flutter, the database nor outer layers', () {
    expect(
      _violations('domain', [
        RegExp('^package:flutter/'),
        ..._database,
        _layer('data'),
        _layer('presentation'),
      ]),
      isEmpty,
    );
  });

  test('legacy routing and service location stay removed', () {
    final banned = RegExp(r'MaterialPageRoute|package:get_it/|package:isar/');
    expect([
      for (final file in _dartFiles('lib'))
        if (banned.hasMatch(file.readAsStringSync())) _path(file),
    ], isEmpty);
  });

  test('cloud login stays removed', () {
    final banned = RegExp(
      r'package:supabase_flutter/|package:google_sign_in/',
    );
    expect([
      for (final file in _dartFiles('lib'))
        if (banned.hasMatch(file.readAsStringSync())) _path(file),
    ], isEmpty);
  });
}
