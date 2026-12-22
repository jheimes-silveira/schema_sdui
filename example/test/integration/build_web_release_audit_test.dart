import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/repo_paths.dart';

/// Gera `flutter build web --release` e valida artefatos de publicação (Firebase).
void main() {
  test(
    'AUDIT-BUILD-001 release_web_build_succeeds_and_output_is_publishable',
    () async {
      final buildDir = Directory('${exampleRoot.path}/build/web');

      final result = await Process.run(
        'flutter',
        ['build', 'web', '--release', '--no-wasm-dry-run'],
        workingDirectory: exampleRoot.path,
        runInShell: true,
      );

      expect(
        result.exitCode,
        0,
        reason: 'flutter build web falhou:\n${result.stderr}\n${result.stdout}',
      );
      expect(buildDir.existsSync(), isTrue);

      final index = File('${buildDir.path}/index.html');
      final manifest = File('${buildDir.path}/manifest.json');
      final bootstrap = File('${buildDir.path}/flutter_bootstrap.js');

      expect(index.existsSync(), isTrue);
      expect(manifest.existsSync(), isTrue);
      expect(bootstrap.existsSync(), isTrue);

      final indexHtml = index.readAsStringSync();
      expect(indexHtml, contains('schema_sdui'));
      expect(indexHtml, contains('flutter_bootstrap.js'));

      final manifestMap =
          jsonDecode(manifest.readAsStringSync()) as Map<String, dynamic>;
      expect(manifestMap['name'], isNotNull);
      expect(manifestMap['description'], isNotEmpty);

      final jsBundle = buildDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.js') && f.lengthSync() > 100000)
          .toList();
      expect(
        jsBundle,
        isNotEmpty,
        reason: 'bundle JS principal ausente ou muito pequeno',
      );

      final firebase = File('${exampleRoot.path}/firebase.json');
      final hosting =
          jsonDecode(firebase.readAsStringSync()) as Map<String, dynamic>;
      expect(hosting['hosting']['public'], 'build/web');
    },
    timeout: const Timeout(Duration(minutes: 8)),
  );
}
