import 'package:material_ui/material_ui.dart';

/// Sessão global de arrasto no editor (slots azuis + lixeira).
class EditorDragSession extends ChangeNotifier {
  bool _active = false;
  String? _canvasNodeId;

  bool get isDragging => _active;
  String? get draggingCanvasNodeId => _canvasNodeId;

  bool get showDeleteTarget =>
      _canvasNodeId != null; // arrasto de item já no device

  void beginDrag({String? canvasNodeId}) {
    _active = true;
    _canvasNodeId = canvasNodeId;
    notifyListeners();
  }

  void endDrag() {
    _active = false;
    _canvasNodeId = null;
    notifyListeners();
  }
}

class EditorDragScope extends InheritedNotifier<EditorDragSession> {
  const EditorDragScope({
    super.key,
    required EditorDragSession session,
    required super.child,
  }) : super(notifier: session);

  static EditorDragSession of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<EditorDragScope>();
    assert(scope != null, 'EditorDragScope ausente na árvore');
    return scope!.notifier!;
  }

  static EditorDragSession? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<EditorDragScope>()
        ?.notifier;
  }

  /// Lê a sessão **sem** registrar dependência (não rebuilda o chamador).
  ///
  /// Use quando o widget só precisa da sessão em callbacks ou para
  /// envolver uma parte pequena da UI num [ListenableBuilder].
  static EditorDragSession? readOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<EditorDragScope>()?.notifier;
  }
}
