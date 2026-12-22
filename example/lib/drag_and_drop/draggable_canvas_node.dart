import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'editor_drag_data.dart';
import 'editor_drag_scope.dart';

/// Envolve um nó do canvas para reordenar com long-press (toque) ou arrastar (mouse).
class DraggableCanvasNode extends StatelessWidget {
  const DraggableCanvasNode({
    super.key,
    required this.nodeId,
    required this.listIndex,
    required this.child,
    this.parentId,
  });

  final String nodeId;
  final int listIndex;
  final Widget child;
  final String? parentId;

  bool get _preferLongPress {
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = EditorDragScope.maybeOf(context);
    final data = CanvasReorderDragData(
      nodeId: nodeId,
      fromIndex: listIndex,
      fromParentId: parentId,
    );
    final feedback = Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(8),
      color: Colors.white,
      child: Opacity(opacity: 0.92, child: child),
    );

    void onStart() => session?.beginDrag(canvasNodeId: nodeId);
    void onEnd(DraggableDetails _) => session?.endDrag();

    if (_preferLongPress) {
      return LongPressDraggable<EditorDragData>(
        data: data,
        feedback: feedback,
        dragAnchorStrategy: childDragAnchorStrategy,
        onDragStarted: onStart,
        onDragEnd: onEnd,
        childWhenDragging: Opacity(opacity: 0.25, child: child),
        child: child,
      );
    }

    return Draggable<EditorDragData>(
      data: data,
      feedback: feedback,
      dragAnchorStrategy: childDragAnchorStrategy,
      onDragStarted: onStart,
      onDragEnd: onEnd,
      childWhenDragging: Opacity(opacity: 0.25, child: child),
      child: child,
    );
  }
}
