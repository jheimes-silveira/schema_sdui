import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'editor_drag_data.dart';

/// Destaque visual ao arrastar sobre a moldura do telefone (zona de drop geral).
class CanvasDropHighlight extends StatelessWidget {
  const CanvasDropHighlight({
    super.key,
    required this.child,
    this.borderRadius = 32,
  });

  final Widget child;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return DragTarget<EditorDragData>(
      onWillAcceptWithDetails: (_) => true,
      builder: (context, candidate, _) {
        final active = candidate.isNotEmpty;
        return AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: active ? const Color(0xFF2196F3) : Colors.grey.shade300,
              width: active ? 3 : 1,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: const Color(0xFF2196F3).withValues(alpha: 0.25),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
    );
  }
}
