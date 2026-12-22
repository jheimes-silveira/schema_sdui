/// Configuração canônica do banner de migração `schema_build` → `schema_sdui`.
class MigrationBannerConfig {
  const MigrationBannerConfig({
    required this.oldName,
    required this.newName,
    required this.oldPubUrl,
    required this.newPubUrl,
    required this.oldRepoUrl,
    required this.newRepoUrl,
  });

  final String oldName;
  final String newName;
  final String oldPubUrl;
  final String newPubUrl;
  final String oldRepoUrl;
  final String newRepoUrl;

  bool get isValid =>
      oldName.isNotEmpty &&
      newName.isNotEmpty &&
      oldPubUrl.isNotEmpty &&
      newPubUrl.isNotEmpty &&
      oldRepoUrl.isNotEmpty &&
      newRepoUrl.isNotEmpty;

  static const MigrationBannerConfig canonical = MigrationBannerConfig(
    oldName: 'schema_build',
    newName: 'schema_sdui',
    oldPubUrl: 'https://pub.dev/packages/schema_build',
    newPubUrl: 'https://pub.dev/packages/schema_sdui',
    oldRepoUrl: 'https://github.com/jheimes-silveira/schema_build',
    newRepoUrl: 'https://github.com/jheimes-silveira/schema_sdui',
  );
}
