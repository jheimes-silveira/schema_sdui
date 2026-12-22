import 'package:material_ui/material_ui.dart';

import '../src/editor/canvas/canvas_node_renderer.dart';
import '../src/editor/schema_editor_state.dart';
import 'draggable_canvas_node.dart';
import '../theme/app_tokens.dart';
import 'editor_drag_data.dart';
import 'editor_drag_scope.dart';
import 'editor_drop_acceptance.dart';
import 'editor_drop_slot.dart';

/// Lista do “device” com slots de drop entre componentes (demo intuitiva).
class DeviceCanvasList extends StatelessWidget {
  static const kDefaultEmptyHint =
      'Arraste componentes da paleta até aqui (toque não adiciona)';

  const DeviceCanvasList({
    super.key,
    required this.state,
    this.emptyHint = kDefaultEmptyHint,
  });

  final SchemaEditorState state;
  final String emptyHint;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // Só mudanças estruturais reconstroem a lista; propriedades e seleção
      // são tratadas por nó no CanvasNodeRenderer.
      listenable: state.structureChanged,
      builder: (context, _) {
        final nodes = state.rootNodes;
        if (nodes.isEmpty) {
          return _EmptyCanvasDrop(state: state, hint: emptyHint);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: nodes.length * 2 + 1,
          itemBuilder: (context, i) {
            if (i.isEven) {
              return EditorDropSlot(insertIndex: i ~/ 2, state: state);
            }
            final index = i ~/ 2;
            return DraggableCanvasNode(
              nodeId: nodes[index].id,
              listIndex: index,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: CanvasNodeRenderer(
                  node: nodes[index],
                  state: state,
                  index: index,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptyCanvasDrop extends StatelessWidget {
  const _EmptyCanvasDrop({required this.state, required this.hint});

  final SchemaEditorState state;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return DragTarget<EditorDragData>(
      onWillAcceptWithDetails: (d) {
        final data = d.data;
        if (data is! PaletteDragData) return false;
        return EditorDropAcceptance.willAcceptPaletteDrop(state, data, 0);
      },
      onAcceptWithDetails: (details) async {
        EditorDragScope.maybeOf(context)?.endDrag();
        final data = details.data;
        if (data is! PaletteDragData) return;

        final result = await EditorDropAcceptance.evaluatePaletteDrop(
          context,
          state,
          data,
          0,
        );
        switch (result) {
          case EditorDropAccepted():
            state.insertRootWidget(data.componentType, 0);
          case EditorDropRejected():
            if (context.mounted) {
              EditorDropAcceptance.showRejection(context, result);
            }
        }
      },
      builder: (context, candidate, _) {
        final session = EditorDragScope.maybeOf(context);
        final hover = candidate.isNotEmpty;
        return _buildEmptyDropBody(
          context,
          session: session,
          hover: hover,
        );
      },
    );
  }

  Widget _buildEmptyDropBody(
    BuildContext context, {
    required EditorDragSession? session,
    required bool hover,
  }) {
    Widget content(bool dragging) {
      final active = hover || dragging;
      return Padding(
          padding: const EdgeInsets.all(16),
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.fast),
            height: 160,
            decoration: BoxDecoration(
              color: hover
                  ? const Color(0xFF42A5F5)
                  : (dragging
                        ? const Color(0xFFBBDEFB)
                        : const Color(0xFFF5F5F5)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hover
                    ? const Color(0xFF0D47A1)
                    : (dragging
                          ? const Color(0xFF1976D2)
                          : Colors.grey.shade400),
                width: active ? 2.5 : 1.5,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  active ? Icons.download_done : Icons.touch_app_outlined,
                  size: 36,
                  color: hover
                      ? Colors.white
                      : (dragging
                            ? const Color(0xFF1565C0)
                            : Colors.grey.shade600),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    active ? 'Solte para montar a tela' : hint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: hover
                          ? Colors.white
                          : (dragging
                                ? const Color(0xFF0D47A1)
                                : Colors.grey.shade700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    }

    if (session == null) {
      return content(false);
    }
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => content(session.isDragging),
    );
  }
}
