import 'package:material_ui/material_ui.dart';

import '../src/editor/schema_editor_state.dart';
import 'device_canvas_list.dart';

/// Área scrollável do device (lixeira fica no layout do editor, fora do phone).
class DeviceCanvasStack extends StatelessWidget {
  const DeviceCanvasStack({super.key, required this.state, this.emptyHint});

  final SchemaEditorState state;
  final String? emptyHint;

  @override
  Widget build(BuildContext context) {
    return DeviceCanvasList(
      state: state,
      emptyHint: emptyHint ?? DeviceCanvasList.kDefaultEmptyHint,
    );
  }
}
