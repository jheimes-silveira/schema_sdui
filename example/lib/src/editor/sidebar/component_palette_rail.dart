import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../../theme/app_tokens.dart';
import '../../../widgets/menu_lateral_one_header.dart';
import '../palette_help.dart';
import '../schema_editor_state.dart';
import 'widget_palette.dart';

/// Menu lateral 1 — componentes para arrastar/soltar no device.
///
/// Pode ser recolhido: quando [collapsed] é true, exibe apenas a coluna de
/// ícones (os itens continuam arrastáveis, com tooltip descritivo).
class ComponentPaletteRail extends StatelessWidget {
  const ComponentPaletteRail({
    super.key,
    required this.state,
    this.collapsed = false,
    this.onToggle,
  });

  final SchemaEditorState state;
  final bool collapsed;
  final VoidCallback? onToggle;

  static const width = 260.0;
  static const collapsedWidth = 56.0;

  static const collapseTooltip = 'Recolher painel de componentes';
  static const expandTooltip = 'Expandir painel de componentes';

  @override
  Widget build(BuildContext context) {
    final targetWidth = collapsed ? collapsedWidth : width;
    final ds = TrTheme.of(context);
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.base),
      curve: Curves.easeOutCubic,
      width: targetWidth,
      decoration: BoxDecoration(
        color: ds.colors.surface,
        border: Border(right: BorderSide(color: ds.colors.outlineVariant)),
      ),
      // Durante a animação de largura o conteúdo é layoutado na largura-alvo
      // e recortado, evitando overflows transitórios de RenderFlex.
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: targetWidth,
          maxWidth: targetWidth,
          child: SizedBox(width: targetWidth, child: _buildContent(context)),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (collapsed)
          MenuLateralOneHeader(
            compact: true,
            trailing: IconButton(
              tooltip: expandTooltip,
              icon: const Icon(Icons.chevron_right),
              onPressed: onToggle,
            ),
          )
        else ...[
          const MenuLateralOneHeader(subtitle: 'Menu 1 · Design System'),
          _RailHeader(
            icon: Icons.widgets_outlined,
            title: 'Componentes',
            subtitle: 'Menu 1 · arraste para montar',
            color: TrTheme.of(context).colors.primary,
            onInfo: () => showPaletteHelpDialog(context),
            onToggle: onToggle,
            toggleTooltip: collapseTooltip,
            toggleIcon: Icons.chevron_left,
          ),
        ],
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: collapsed ? 0 : 12),
            child: WidgetPalette(state: state, collapsed: collapsed),
          ),
        ),
      ],
    );
  }
}

class PaletteDrawerHeader extends StatelessWidget {
  const PaletteDrawerHeader({super.key, required this.onInfo});

  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const MenuLateralOneHeader(subtitle: 'Menu 1 · Design System'),
        ListTile(
          title: const Text('Componentes'),
          subtitle: const Text('Menu 1 · arraste para montar'),
          trailing: IconButton(
            tooltip: 'Como montar a tela',
            icon: const Icon(Icons.info_outline),
            onPressed: onInfo,
          ),
        ),
      ],
    );
  }
}

class _RailHeader extends StatelessWidget {
  const _RailHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onInfo,
    this.onToggle,
    this.toggleTooltip,
    this.toggleIcon,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onInfo;
  final VoidCallback? onToggle;
  final String? toggleTooltip;
  final IconData? toggleIcon;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 0, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: ds.colors.outlineVariant)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: ds.colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Como montar a tela',
            icon: const Icon(Icons.info_outline),
            color: color,
            onPressed: onInfo,
          ),
          if (onToggle != null)
            IconButton(
              tooltip: toggleTooltip ?? 'Recolher painel',
              icon: Icon(toggleIcon ?? Icons.chevron_left),
              color: ds.colors.onSurfaceVariant,
              onPressed: onToggle,
            ),
        ],
      ),
    );
  }
}
