import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/repo_paths.dart';
import '../support/vitrine_harness.dart';

/// Auditoria ponta-a-ponta (artefatos T10 + smoke da app) sem depender de Chrome.
void main() {
  group('Release readiness audit', () {
    test('AUDIT-001 web_and_firebase_metadata_declare_schema_sdui_vitrine', () {
      final index = File('${exampleRoot.path}/web/index.html');
      final manifest = File('${exampleRoot.path}/web/manifest.json');
      final firebase = File('${exampleRoot.path}/firebase.json');
      final firebaserc = File('${exampleRoot.path}/.firebaserc');

      expect(index.readAsStringSync(), contains('schema_sdui'));
      expect(
        index.readAsStringSync(),
        isNot(contains('A new Flutter project')),
      );

      final manifestMap =
          jsonDecode(manifest.readAsStringSync()) as Map<String, dynamic>;
      expect(manifestMap['name'], contains('schema_sdui'));
      expect(manifestMap['description'], isNotEmpty);

      final hosting =
          jsonDecode(firebase.readAsStringSync()) as Map<String, dynamic>;
      expect(hosting['hosting']['public'], 'build/web');

      final rc =
          jsonDecode(firebaserc.readAsStringSync()) as Map<String, dynamic>;
      expect(rc['projects']['default'], 'schema-sdui-demo');

      final rootFirebase = File('${schemaSduiRoot.path}/firebase.json');
      final rootRc = File('${schemaSduiRoot.path}/.firebaserc');
      final rootHosting =
          jsonDecode(rootFirebase.readAsStringSync()) as Map<String, dynamic>;
      expect(rootHosting['hosting']['public'], 'example/build/web');
      final rootProjects =
          jsonDecode(rootRc.readAsStringSync()) as Map<String, dynamic>;
      expect(rootProjects['projects']['default'], rc['projects']['default']);

      final mergeWorkflow = File(
        '${schemaSduiRoot.path}/.github/workflows/firebase-hosting-merge.yml',
      );
      expect(mergeWorkflow.existsSync(), isTrue);
    });

    test('AUDIT-002 schema_sdui_package_and_example_ready_for_pub_dev', () {
      final pubspec = File('${schemaSduiRoot.path}/pubspec.yaml');
      final changelog = File('${schemaSduiRoot.path}/CHANGELOG.md');
      final readme = File('${schemaSduiRoot.path}/README.md');
      final license = File('${schemaSduiRoot.path}/LICENSE');
      final testDir = Directory('${schemaSduiRoot.path}/test');
      final examplePubspec = File('${exampleRoot.path}/pubspec.yaml');

      expect(pubspec.readAsStringSync(), contains('name: schema_sdui'));
      expect(pubspec.readAsStringSync(), contains('sdk: ^3.13.0'));
      expect(changelog.readAsStringSync(), contains('0.2.0'));
      expect(readme.readAsStringSync(), contains('schema_sdui'));
      expect(license.existsSync(), isTrue);
      expect(testDir.existsSync(), isTrue);
      expect(
        testDir.listSync().whereType<File>().length,
        greaterThanOrEqualTo(3),
      );

      expect(examplePubspec.readAsStringSync(), contains('schema_sdui:'));
      expect(examplePubspec.readAsStringSync(), contains('path: ../'));
    });

    testWidgets('AUDIT-003 vitrine_boots_on_editor_with_core_ui', (
      tester,
    ) async {
      await pumpVitrineApp(tester);
      // A vitrine abre no Editor com os dois menus laterais.
      expect(find.text('Componentes'), findsOneWidget);
      expect(find.text('Inspector'), findsOneWidget);
    });
  });
}
