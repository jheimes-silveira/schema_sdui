import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Último schema serializado gerado pelo editor.
///
/// Compartilhado entre a aba Editor (que publica via `onSchemaChanged`) e a
/// aba Preview (que consome para renderizar device + JSON em sincronia).
final editorSchemaProvider =
    NotifierProvider<EditorSchemaController, Map<String, dynamic>?>(
      EditorSchemaController.new,
    );

class EditorSchemaController extends Notifier<Map<String, dynamic>?> {
  @override
  Map<String, dynamic>? build() => null;

  void update(Map<String, dynamic> schema) {
    state = schema;
  }

  void clear() {
    state = null;
  }
}
