import 'package:material_ui/material_ui.dart';

import '../../../drag_and_drop/drag_and_drop.dart';
import '../schema_editor_state.dart';

/// Moldura do preview com destaque quando um arraste passa sobre o device.
class CanvasDropZone extends StatelessWidget {
  const CanvasDropZone({super.key, required this.state, required this.child});

  final SchemaEditorState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CanvasDropHighlight(child: child);
  }
}
