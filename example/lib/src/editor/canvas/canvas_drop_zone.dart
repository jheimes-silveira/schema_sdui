import 'package:material_ui/material_ui.dart';

import '../../../drag_and_drop/canvas_drop_highlight.dart';
import '../schema_editor_state.dart';
import 'phone_preview.dart';

/// Preview do device com destaque de arraste limitado à moldura do aparelho.
class CanvasDropZone extends StatelessWidget {
  const CanvasDropZone({super.key, required this.state});

  final SchemaEditorState state;

  @override
  Widget build(BuildContext context) {
    return PhonePreview(
      state: state,
      decorateShell: (shell) => CanvasDropHighlight(
        borderRadius: PhonePreview.outerShellRadius,
        child: shell,
      ),
    );
  }
}
