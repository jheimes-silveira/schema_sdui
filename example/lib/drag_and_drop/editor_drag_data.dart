/// Payload unificado para arrastar da paleta ou reordenar no canvas.
///
/// Inspirado no modelo de sessão do `super_drag_and_drop` (item + metadados),
/// implementado só com APIs nativas (`Draggable` / `DragTarget`).
sealed class EditorDragData {
  const EditorDragData();
}

/// Novo componente vindo da paleta lateral.
final class PaletteDragData extends EditorDragData {
  const PaletteDragData(this.componentType);

  final String componentType;
}

/// Nó existente no canvas sendo reordenado.
final class CanvasReorderDragData extends EditorDragData {
  const CanvasReorderDragData({
    required this.nodeId,
    required this.fromIndex,
    this.fromParentId,
  });

  final String nodeId;
  final int fromIndex;

  /// `null` = lista raiz do device.
  final String? fromParentId;
}
