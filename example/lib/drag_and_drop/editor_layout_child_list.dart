import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

import '../src/editor/schema_editor_state.dart';
import 'draggable_canvas_node.dart';
import 'editor_drop_slot.dart';

typedef EditorLayoutNodeBuilder = Widget Function(WidgetNode node, int index);

/// Monta filhos de um agrupador com faixas de drop entre eles (editor).
class EditorLayoutChildList extends StatelessWidget {
  const EditorLayoutChildList({
    super.key,
    required this.parentId,
    required this.childNodes,
    required this.state,
    required this.axis,
    required this.nodeBuilder,
  });

  final String parentId;
  final List<WidgetNode> childNodes;
  final SchemaEditorState state;
  final Axis axis;
  final EditorLayoutNodeBuilder nodeBuilder;

  @override
  Widget build(BuildContext context) {
    final nodes = childNodes;
    final children = <Widget>[
      for (var i = 0; i <= nodes.length; i++) ...[
        EditorDropSlot(
          insertIndex: i,
          parentId: parentId,
          state: state,
          axis: axis,
        ),
        if (i < nodes.length)
          _wrapChild(
            DraggableCanvasNode(
              nodeId: nodes[i].id,
              listIndex: i,
              parentId: parentId,
              child: nodeBuilder(nodes[i], i),
            ),
          ),
      ],
    ];

    if (axis == Axis.horizontal) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Widget _wrapChild(Widget child) {
    if (axis == Axis.horizontal) {
      return Expanded(child: child);
    }
    return child;
  }
}
