import 'package:schema_sdui/schema_sdui.dart';

import 'schema_editor_state.dart';

/// Utility class for serializing/deserializing the editor schema.
class SchemaSerializer {
  const SchemaSerializer._();

  /// Converts the current editor state into a JSON-compatible map.
  static Map<String, dynamic> toJson(SchemaEditorState state) {
    return state.toSchema();
  }

  /// Creates a new [SchemaEditorState] from a JSON map.
  static SchemaEditorState fromJson(Map<String, dynamic> json) {
    final rawConfig = json['config'];
    if (rawConfig != null && rawConfig is! Map<String, dynamic>) {
      throw FormatException('config must be a Map');
    }
    final rawNodes = json['rootNodes'];
    if (rawNodes != null && rawNodes is! List) {
      throw FormatException('rootNodes must be a List');
    }

    final config = rawConfig != null
        ? SchemaConfig.fromJson(rawConfig)
        : const SchemaConfig();

    final rootNodes =
        (rawNodes as List<dynamic>?)
            ?.map((e) => WidgetNode.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return SchemaEditorState(config: config, rootNodes: rootNodes);
  }
}
