import 'package:material_ui/material_ui.dart';

import '../src/editor/schema_editor_state.dart';
import '../theme/app_tokens.dart';
import 'editor_drag_data.dart';
import 'editor_drag_scope.dart';
import 'editor_drop_acceptance.dart';

/// Faixa entre widgets (ou no topo) onde soltar insere ou reordena.
///
/// A sessão de arrasto é lida **sem** dependência ([EditorDragScope.readOf]);
/// somente o indicador visual escuta a sessão, evitando rebuild de todos os
/// slots a cada início/fim de drag.
class EditorDropSlot extends StatelessWidget {
  const EditorDropSlot({
    super.key,
    required this.insertIndex,
    required this.state,
    this.parentId,
    this.axis = Axis.vertical,
  });

  final int insertIndex;
  final SchemaEditorState state;
  final String? parentId;
  final Axis axis;

  void _onDrop(EditorDragData data) {
    switch (data) {
      case PaletteDragData(:final componentType):
        if (parentId == null) {
          state.insertRootWidget(componentType, insertIndex);
        } else {
          state.insertChildWidget(parentId!, componentType, insertIndex);
        }
      case CanvasReorderDragData(
        :final nodeId,
        :final fromIndex,
        :final fromParentId,
      ):
        final targetParent = parentId;
        if (fromParentId == targetParent) {
          state.reorderWidgets(fromIndex, insertIndex, parentId: targetParent);
          return;
        }
        state.moveWidget(nodeId, insertIndex, newParentId: targetParent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = EditorDragScope.readOf(context);

    return DragTarget<EditorDragData>(
      onWillAcceptWithDetails: (details) {
        final data = details.data;
        if (data is PaletteDragData) {
          return EditorDropAcceptance.willAcceptPaletteDrop(
            state,
            data,
            insertIndex,
            parentId: parentId,
          );
        }
        if (data is CanvasReorderDragData) {
          return EditorDropAcceptance.willAcceptCanvasReorder(
            state,
            data,
            parentId: parentId,
          );
        }
        return true;
      },
      onAcceptWithDetails: (details) async {
        final data = details.data;
        EditorDropAcceptanceResult result;
        try {
          result = await EditorDropAcceptance.evaluateDrop(
            context,
            state,
            data,
            insertIndex,
            parentId: parentId,
          );
        } catch (_) {
          result = const EditorDropRejected(
            'Não foi possível validar o componente antes de adicioná-lo.',
          );
        }
        session?.endDrag();
        switch (result) {
          case EditorDropAccepted():
            _onDrop(data);
          case EditorDropRejected():
            if (context.mounted) {
              EditorDropAcceptance.showRejection(context, result);
            }
        }
      },
      builder: (context, candidate, rejected) {
        final hover = candidate.isNotEmpty;
        if (session == null) {
          return _buildIndicator(dragging: false, hover: hover);
        }
        return ListenableBuilder(
          listenable: session,
          builder: (context, _) => _buildIndicator(
            dragging: session.isDragging,
            hover: hover,
          ),
        );
      },
    );
  }

  Widget _buildIndicator({required bool dragging, required bool hover}) {
    final showGuide = dragging || hover;
    final strong = hover;
    final vertical = axis == Axis.vertical;

    return AnimatedContainer(
      duration: AppMotion.fast,
      height: vertical ? (showGuide ? (strong ? 36 : 20) : 6) : null,
      width: vertical ? null : (showGuide ? (strong ? 36 : 20) : 8),
      constraints: vertical
          ? null
          : BoxConstraints(
              minHeight: 48,
              maxHeight: 120,
              minWidth: showGuide ? (strong ? 36 : 20) : 8,
            ),
      margin: vertical
          ? const EdgeInsets.symmetric(vertical: 2)
          : const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: strong
            ? const Color(0xFF42A5F5)
            : (dragging ? const Color(0xFFBBDEFB) : Colors.transparent),
        borderRadius: BorderRadius.circular(6),
        border: showGuide
            ? Border.all(
                color: strong
                    ? const Color(0xFF0D47A1)
                    : const Color(0xFF1976D2),
                width: strong ? 2.5 : 1.5,
              )
            : null,
      ),
      alignment: Alignment.center,
      child: strong
          ? const Text(
              'Soltar aqui',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            )
          : null,
    );
  }
}
