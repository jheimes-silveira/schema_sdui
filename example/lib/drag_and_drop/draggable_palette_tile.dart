import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import 'editor_drag_data.dart';
import 'editor_drag_scope.dart';

/// Item da paleta — arrastar insere no canvas.
///
/// Quando [onAdd] é fornecido, um botão "adicionar ao device" aparece ao lado:
/// é a alternativa acessível por teclado/toque ao arrasto (WCAG 2.5.7).
class DraggablePaletteTile extends StatelessWidget {
  const DraggablePaletteTile({
    super.key,
    required this.componentType,
    required this.label,
    required this.icon,
    this.feedbackBuilder,
    this.iconOnly = false,
    this.onAdd,
  });

  final String componentType;
  final String label;
  final IconData icon;
  final Widget Function(BuildContext context, String label)? feedbackBuilder;

  /// Modo recolhido do painel: mostra apenas o ícone (com tooltip e arrastável).
  final bool iconOnly;

  /// Inserção acessível no fim do device (sem arrasto).
  final VoidCallback? onAdd;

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
    final data = PaletteDragData(componentType);
    final feedback =
        feedbackBuilder?.call(context, label) ?? _DragFeedback(label: label);

    void onStart() => session?.beginDrag();
    void onEnd(DraggableDetails _) => session?.endDrag();

    Widget draggable(Widget child) {
      if (_preferLongPress) {
        return LongPressDraggable<EditorDragData>(
          data: data,
          feedback: feedback,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          onDragStarted: onStart,
          onDragEnd: onEnd,
          childWhenDragging: Opacity(opacity: 0.35, child: child),
          child: child,
        );
      }
      return Draggable<EditorDragData>(
        data: data,
        feedback: feedback,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: onStart,
        onDragEnd: onEnd,
        childWhenDragging: Opacity(opacity: 0.35, child: child),
        child: child,
      );
    }

    if (iconOnly) {
      return Tooltip(
        message: 'Arrastar $label',
        child: draggable(_PaletteIconBody(icon: icon)),
      );
    }

    final body = draggable(_PaletteTileBody(icon: icon, label: label));
    if (onAdd == null) return body;

    return Row(
      children: [
        Expanded(child: body),
        IconButton(
          tooltip: 'Adicionar $label ao device',
          iconSize: 18,
          visualDensity: VisualDensity.compact,
          onPressed: onAdd,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}

class _PaletteIconBody extends StatelessWidget {
  const _PaletteIconBody({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Center(
          child: Icon(icon, size: 20, color: ds.colors.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _PaletteTileBody extends StatelessWidget {
  const _PaletteTileBody({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ds = TrTheme.of(context);
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Row(
          children: [
            Icon(
              Icons.drag_indicator,
              size: 14,
              color: ds.colors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Icon(icon, size: 16, color: ds.colors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: ds.colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(8),
      color: const Color(0xFFE3F2FD),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.widgets_outlined,
              size: 18,
              color: Color(0xFF1565C0),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1565C0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
