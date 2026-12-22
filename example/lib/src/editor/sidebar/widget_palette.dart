import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../../../components/demo_simple_components.dart';
import '../../../drag_and_drop/drag_and_drop.dart';
import '../schema_editor_state.dart';

/// Paleta do editor — arrastar somente ([editorPaletteTypes]).
///
/// Em [collapsed] exibe apenas os ícones (com tooltip), mantendo o arraste.
/// Cada item tem também "adicionar ao device" (teclado/toque), alternativa
/// acessível ao drag-and-drop.
class WidgetPalette extends StatelessWidget {
  const WidgetPalette({super.key, required this.state, this.collapsed = false});

  final SchemaEditorState state;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    final definitions = definitionsForEditorPalette();

    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (final def in definitions)
              DraggablePaletteTile(
                componentType: def.type,
                label: def.name,
                icon: _iconFor(def.type),
                iconOnly: true,
              ),
            const SizedBox(height: 12),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
          child: Text(
            'Arraste cada item até o celular ou use + para inserir no fim.',
            style: TextStyle(
              fontSize: 12,
              color: ds.colors.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
          child: Text(
            'COMPONENTES DA DEMO',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: ds.colors.onSurfaceVariant,
            ),
          ),
        ),
        ...definitions.map(
          (def) => DraggablePaletteTile(
            componentType: def.type,
            label: def.name,
            icon: _iconFor(def.type),
            onAdd: () => state.addWidgetToCanvas(def.type),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'demo_container':
        return Icons.crop_square_outlined;
      case 'demo_button':
        return Icons.smart_button_outlined;
      case 'demo_input':
        return Icons.text_fields_outlined;
      case 'demo_tile':
        return Icons.view_agenda_outlined;
      case 'demo_column':
        return Icons.view_stream_outlined;
      case 'demo_row':
        return Icons.view_week_outlined;
      default:
        return Icons.widgets_outlined;
    }
  }
}
