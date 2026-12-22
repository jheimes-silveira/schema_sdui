import 'package:example/widgets/migration_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CT-009 migration_config_contains_canonical_names_and_links', () {
    const config = MigrationBannerConfig.canonical;
    expect(config.oldName, 'schema_build');
    expect(config.newName, 'schema_sdui');
    expect(config.oldPubUrl, contains('schema_build'));
    expect(config.newPubUrl, contains('schema_sdui'));
    expect(config.oldRepoUrl, isNotEmpty);
    expect(config.newRepoUrl, isNotEmpty);
    expect(config.isValid, isTrue);
  });

  test('CT-010 migration_config_without_new_link_is_invalid', () {
    const config = MigrationBannerConfig(
      oldName: 'schema_build',
      newName: 'schema_sdui',
      oldPubUrl: 'https://pub.dev/packages/schema_build',
      newPubUrl: '',
      oldRepoUrl: 'https://github.com/jheimes-silveira/schema_build',
      newRepoUrl: '',
    );
    expect(config.isValid, isFalse);
  });
}
