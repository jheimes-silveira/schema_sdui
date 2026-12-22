import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Boundary injetável para abrir URLs (produção vs testes).
abstract class LinkLauncher {
  Future<bool> open(Uri uri);
}

class UrlLauncherLinkLauncher implements LinkLauncher {
  @override
  Future<bool> open(Uri uri) async {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

final linkLauncherProvider = Provider<LinkLauncher>((ref) {
  return UrlLauncherLinkLauncher();
});

/// Link canônico para o pacote [trama_ui] no pub.dev.
class DesignSystemLink extends ConsumerWidget {
  const DesignSystemLink({super.key, this.compact = false});

  final bool compact;

  static final Uri tramaUiPackage = Uri.parse(
    'https://pub.dev/packages/trama_ui',
  );

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(linkLauncherProvider).open(tramaUiPackage);
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Não foi possível abrir o link. Copie: $tramaUiPackage',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (compact) {
      return IconButton(
        tooltip: 'Abrir trama_ui no pub.dev',
        visualDensity: VisualDensity.compact,
        iconSize: 20,
        color: TrTheme.of(context).colors.onSurfaceVariant,
        icon: const Icon(Icons.open_in_new),
        onPressed: () => _open(context, ref),
      );
    }

    return TrButton(
      label: 'Design System (trama_ui)',
      variant: TrButtonVariant.text,
      onPressed: () => _open(context, ref),
    );
  }
}

/// Destaque do [trama_ui] como biblioteca de Design System no menu lateral 1.
class DesignSystemPromoCard extends ConsumerWidget {
  const DesignSystemPromoCard({super.key, this.dense = false});

  /// Versão mais baixa (drawers estreitos).
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ds = TrTheme.of(context);
    return Material(
      color: ds.colors.primaryContainer.withValues(alpha: 0.45),
      borderRadius: ds.borderRadius.md,
      child: InkWell(
        borderRadius: ds.borderRadius.md,
        onTap: () async {
          final ok = await ref
              .read(linkLauncherProvider)
              .open(DesignSystemLink.tramaUiPackage);
          if (!context.mounted || ok) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível abrir o pub.dev.'),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(dense ? ds.spacing.xs : ds.spacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: dense ? 36 : 40,
                height: dense ? 36 : 40,
                decoration: BoxDecoration(
                  color: ds.colors.primaryContainer,
                  borderRadius: ds.borderRadius.sm,
                  border: Border.all(
                    color: ds.colors.onSurface.withValues(alpha: 0.12),
                  ),
                ),
                child: Icon(
                  Icons.auto_awesome_mosaic,
                  size: dense ? 20 : 22,
                  color: ds.colors.onPrimaryContainer,
                ),
              ),
              SizedBox(width: ds.spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'trama_ui',
                      style: ds.typography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: ds.colors.onSurface,
                      ),
                    ),
                    SizedBox(height: ds.spacing.xxs),
                    Text(
                      'Lib de DS',
                      style: ds.typography.labelMedium.copyWith(
                        color: ds.colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (!dense) ...[
                      SizedBox(height: ds.spacing.xxs),
                      Text(
                        'Componentes, tokens e temas Flutter · pub.dev',
                        style: ds.typography.labelSmall.copyWith(
                          color: ds.colors.onSurfaceVariant,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.open_in_new,
                size: 18,
                color: ds.colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}