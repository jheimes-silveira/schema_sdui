import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../theme/app_tokens.dart';
import 'migration_config.dart';

/// Banner de migração `schema_build` → `schema_sdui`.
class MigrationBanner extends StatelessWidget {
  const MigrationBanner({
    this.config = MigrationBannerConfig.canonical,
    this.onDismiss,
    super.key,
  });

  final MigrationBannerConfig config;

  /// Quando fornecido, mostra o botão de fechar.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    if (!config.isValid) {
      return const SizedBox.shrink();
    }

    final ds = TrTheme.of(context);
    final compact = MediaQuery.sizeOf(context).width < AppBreakpoints.mobile;
    final message = compact
        ? '${config.oldName} → ${config.newName}'
        : 'Migração: ${config.oldName} → ${config.newName} 0.2.0. '
              'Publicado em: ${config.newPubUrl}';

    return Material(
      color: ds.colors.secondaryContainer,
      child: Padding(
        padding: EdgeInsets.only(
          left: ds.spacing.md,
          right: onDismiss == null ? ds.spacing.md : ds.spacing.xs,
          top: ds.spacing.sm,
          bottom: ds.spacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: ds.typography.bodySmall.copyWith(
                  color: ds.colors.onSecondaryContainer,
                ),
              ),
            ),
            if (onDismiss != null)
              IconButton(
                tooltip: 'Dispensar aviso de migração',
                iconSize: 16,
                visualDensity: VisualDensity.compact,
                color: ds.colors.onSecondaryContainer,
                onPressed: onDismiss,
                icon: const Icon(Icons.close),
              ),
          ],
        ),
      ),
    );
  }
}
