import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../state/theme_controller.dart';
import 'design_system_link.dart';

/// Cabeçalho canônico do "menu lateral 1".
///
/// Mantém a identidade do Design System em todos os menus laterais 1: a logo,
/// o nome do DS (`trama_ui`), o botão que abre o pacote no pub.dev e o atalho
/// de tema. Widgets que hospedam o menu lateral 1 (rail de componentes,
/// drawer compacto, catálogo de eventos) reutilizam este cabeçalho em vez de
/// repetir a identidade.
class MenuLateralOneHeader extends StatelessWidget {
  const MenuLateralOneHeader({
    super.key,
    this.subtitle,
    this.onInfo,
    this.trailing,
    this.compact = false,
  });

  /// Linha secundária opcional (ex.: "Menu 1 · arraste para montar").
  final String? subtitle;

  /// Ação opcional de ajuda exibida como ícone de informação.
  final VoidCallback? onInfo;

  /// Ação extra opcional (ex.: botão de recolher/expandir o painel).
  final Widget? trailing;

  /// Modo vertical de ícones, usado quando o painel está recolhido.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final info = onInfo;
    final extra = trailing;
    return Container(
      padding: compact
          ? EdgeInsets.symmetric(vertical: ds.spacing.xs)
          : EdgeInsets.fromLTRB(
              ds.spacing.sm,
              ds.spacing.sm,
              ds.spacing.xxs,
              ds.spacing.xs,
            ),
      decoration: BoxDecoration(
        color: ds.colors.surface,
        border: Border(bottom: BorderSide(color: ds.colors.outlineVariant)),
      ),
      child: compact
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _DesignSystemLogo(size: 28),
                const DesignSystemLink(compact: true),
                const ThemeModeButton(),
                if (info != null)
                  _HeaderIconButton(
                    tooltip: 'Como montar a tela',
                    icon: Icons.info_outline,
                    onPressed: info,
                  ),
                ?extra,
              ],
            )
          : Row(
              children: [
                const _DesignSystemLogo(),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'trama_ui',
                        style: ds.typography.titleSmall.copyWith(
                          color: ds.colors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: ds.typography.labelSmall.copyWith(
                            color: ds.colors.onSurfaceVariant,
                            letterSpacing: 0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const DesignSystemLink(compact: true),
                const ThemeModeButton(),
                if (info != null)
                  _HeaderIconButton(
                    tooltip: 'Como montar a tela',
                    icon: Icons.info_outline,
                    onPressed: info,
                  ),
                ?extra,
              ],
            ),
    );
  }
}

/// Marca visual do Design System (logo da identidade do `trama_ui`).
class _DesignSystemLogo extends StatelessWidget {
  const _DesignSystemLogo({this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ds.colors.primaryContainer,
        borderRadius: ds.borderRadius.sm,
        border: Border.all(color: ds.colors.onSurface, width: ds.borderWidth),
        boxShadow: [ds.shadows.sm],
      ),
      child: Icon(
        Icons.auto_awesome_mosaic,
        size: size * 0.58,
        color: ds.colors.onPrimaryContainer,
      ),
    );
  }
}

/// Atalho de alternância claro/escuro usado no cabeçalho do menu lateral 1.
class ThemeModeButton extends ConsumerWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _HeaderIconButton(
      tooltip: 'Alternar tema claro/escuro',
      icon: Icons.brightness_6,
      onPressed: () => ref.read(themeControllerProvider.notifier).toggleTheme(),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      color: TrTheme.of(context).colors.onSurfaceVariant,
      icon: Icon(icon),
      onPressed: onPressed,
    );
  }
}
