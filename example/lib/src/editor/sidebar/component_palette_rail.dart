import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../../theme/app_tokens.dart';
import '../../../widgets/editorial/editorial_section_header.dart';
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
    final ds = TrTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (collapsed)
          MenuLateralOneHeader(
            compact: true,
            minimal: true,
            trailing: IconButton(
              tooltip: expandTooltip,
              icon: const Icon(Icons.chevron_right),
              onPressed: onToggle,
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: collapsed ? 0 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!collapsed) ...[
                  const MenuLateralOneHeader(
                    subtitle: 'Menu 1 · arraste componentes para o device',
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: ds.colors.outlineVariant),
                      ),
                    ),
                    child: EditorialSectionHeader(
                      eyebrow: '* COMPONENTES',
                      titleBefore: 'Componentes',
                      subtitle: 'Menu 1 · arraste para montar',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Como montar a tela',
                            icon: const Icon(Icons.info_outline),
                            color: ds.colors.onSurfaceVariant,
                            onPressed: () => showPaletteHelpDialog(context),
                          ),
                          if (onToggle != null)
                            IconButton(
                              tooltip: collapseTooltip,
                              icon: const Icon(Icons.chevron_left),
                              color: ds.colors.onSurfaceVariant,
                              onPressed: onToggle,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                WidgetPalette(state: state, collapsed: collapsed),
              ],
            ),
          ),
        ),
        MenuLateralOneFooter(compact: collapsed),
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
