import 'package:material_ui/material_ui.dart';

import '../src/editor/schema_editor_state.dart';
import '../theme/app_tokens.dart';
import 'editor_drag_data.dart';
import 'editor_drag_scope.dart';

/// FAB vermelho de exclusão — só quando há um bloco do device selecionado.
///
/// Posicionado à direita do device (centralizado na vertical pelo editor);
/// a animação entra/sai pela direita.
class AnimatedEditorDeleteButton extends StatelessWidget {
  const AnimatedEditorDeleteButton({super.key, required this.state});

  final SchemaEditorState state;

  @override
  Widget build(BuildContext context) {
    final session = EditorDragScope.maybeOf(context);

    return ListenableBuilder(
      listenable: state.selectionChanged,
      builder: (context, _) {
        final visible = state.selectedWidgetId != null;

        return AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0.6, 0),
          duration: AppMotion.of(context, AppMotion.slow),
          curve: visible ? Curves.easeOutCubic : Curves.easeInCubic,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: AppMotion.of(context, AppMotion.base),
            curve: Curves.easeInOut,
            child: IgnorePointer(
              ignoring: !visible,
              child: _DeleteFloatingButton(state: state, session: session),
            ),
          ),
        );
      },
    );
  }
}

class _DeleteFloatingButton extends StatelessWidget {
  const _DeleteFloatingButton({required this.state, required this.session});

  final SchemaEditorState state;
  final EditorDragSession? session;

  @override
  Widget build(BuildContext context) {
    final selected = state.selectedWidgetId;

    return DragTarget<EditorDragData>(
      onWillAcceptWithDetails: (d) => d.data is CanvasReorderDragData,
      onAcceptWithDetails: (details) {
        final data = details.data;
        if (data is CanvasReorderDragData) {
          state.removeWidget(data.nodeId);
        }
        session?.endDrag();
      },
      builder: (context, candidate, rejected) {
        final hover = candidate.isNotEmpty;
        return FloatingActionButton(
          heroTag: 'editor-delete-fab',
          tooltip: hover ? 'Solte para remover' : 'Remover componente',
          backgroundColor: hover
              ? const Color(0xFFB71C1C)
              : const Color(0xFFD32F2F),
          elevation: hover ? 8 : 4,
          onPressed: selected == null
              ? null
              : () {
                  state.removeWidget(selected);
                  session?.endDrag();
                },
          child: const Icon(Icons.delete_outline, color: Colors.white),
        );
      },
    );
  }
}
