import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/repo_paths.dart';

const _forbiddenInSchemaBuild = [
  'actions_trello.txt',
  'actions_trello_full.txt',
  'board_lists.json',
  'boards_raw.json',
];

void main() {
  test('CT-036 schema_sdui_changelog_and_pubspec_declare_migration', () {
    final pubspec = File('${schemaSduiRoot.path}/pubspec.yaml');
    final changelog = File('${schemaSduiRoot.path}/CHANGELOG.md');
    expect(pubspec.existsSync(), isTrue);
    expect(changelog.existsSync(), isTrue);

    final pubspecText = pubspec.readAsStringSync();
    expect(pubspecText, contains('sdk: ^3.13.0'));
    expect(pubspecText, contains('>=3.47.0'));

    final changelogText = changelog.readAsStringSync();
    expect(changelogText, contains('0.2.0'));
    expect(changelogText, contains('schema_build'));
    expect(changelogText, contains('schema_sdui'));
    expect(changelogText.toLowerCase(), contains('migra'));
  });

  test('CT-037 no_dump_files_in_schema_build_root', () {
    final found = <String>[];
    for (final name in _forbiddenInSchemaBuild) {
      final file = File('${schemaBuildRoot.path}/$name');
      if (file.existsSync()) {
        found.add(file.path);
      }
    }
    expect(found, isEmpty, reason: 'Remover dumps: $found');
  });
}
