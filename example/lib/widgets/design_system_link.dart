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
///
/// Em [compact] vira um botão de ícone, usado no cabeçalho dos menus laterais;
/// sem [compact] mantém o botão de texto completo.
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
