import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schema_sdui/schema_sdui.dart';

/// Snapshot do schema publicado pelo editor (mapa + árvore já parseada).
class EditorSchemaSnapshot {
  const EditorSchemaSnapshot({
    required this.raw,
    required this.config,
    required this.rootNodes,
  });

  final Map<String, dynamic> raw;
  final SchemaConfig config;
  final List<WidgetNode> rootNodes;
}

/// Último schema gerado pelo editor.
///
/// Compartilhado entre a aba Editor (que publica via `onSchemaChanged`) e a
/// aba Preview (que consome para renderizar device + JSON em sincronia).
final editorSchemaProvider =
    NotifierProvider<EditorSchemaController, EditorSchemaSnapshot?>(
      EditorSchemaController.new,
    );

class EditorSchemaController extends Notifier<EditorSchemaSnapshot?> {
  @override
  EditorSchemaSnapshot? build() => null;

  void update(Map<String, dynamic> schema) {
    final configMap = schema['config'] as Map<String, dynamic>? ?? const {};
    final rootNodesJson = schema['rootNodes'] as List<dynamic>? ?? const [];
    state = EditorSchemaSnapshot(
      raw: schema,
      config: SchemaConfig.fromJson(configMap),
      rootNodes: rootNodesJson
          .whereType<Map<String, dynamic>>()
          .map(WidgetNode.fromJson)
          .toList(),
    );
  }

  void clear() {
    state = null;
  }
}
