import 'package:material_ui/material_ui.dart';

import '../../../components/device_frame.dart';
import '../../../drag_and_drop/device_canvas_stack.dart';
import '../../../drag_and_drop/editor_drop_acceptance.dart';
import '../schema_editor_state.dart';

/// Preview em formato de telefone com montagem por drag-and-drop.
///
/// O tamanho é calculado para aproveitar o máximo do espaço disponível
/// (altura E largura), mantendo a proporção de um smartphone moderno.
/// Reserva uma calha à direita para o botão de exclusão flutuante.
///
/// Usa o [DeviceFrame] compartilhado: a moldura e a status bar existem em um
/// único lugar no app.
class PhonePreview extends StatelessWidget {
  const PhonePreview({super.key, required this.state});

  final SchemaEditorState state;

  /// Proporção largura/altura de um smartphone moderno (~9:19,5).
  static const double deviceAspectRatio = 9 / 19.5;

  /// Espaço reservado à direita para o botão de exclusão.
  static const double rightGutter = 64.0;

  @override
  Widget build(BuildContext context) {
    return DeviceFrame(
      aspectRatio: deviceAspectRatio,
      borderWidth: 6,
      outerRadius: 32,
      innerRadius: 26,
      showHomeIndicator: false,
      child: LayoutBuilder(
        builder: (context, contentConstraints) {
          final contentSize = Size(
            contentConstraints.maxWidth,
            contentConstraints.maxHeight,
          );
          return EditorDeviceViewport(
            size: contentSize,
            child: DeviceCanvasStack(state: state),
          );
        },
      ),
    );
  }
}
