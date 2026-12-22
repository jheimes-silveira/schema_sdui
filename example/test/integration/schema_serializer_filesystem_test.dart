import 'dart:convert';
import 'dart:io';

import 'package:example/src/editor/schema_editor_state.dart';
import 'package:example/src/editor/schema_serializer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schema_sdui/schema_sdui.dart';

void main() {
  test('CT-007 schema_serializer_roundtrip_on_real_file', () async {
    final tempDir = Directory.systemTemp.createTempSync(
      'schema_serializer_ct007_',
    );
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final state = SchemaEditorState(
      rootNodes: [
        WidgetNode(
          id: 'col-1',
          type: 'text',
          properties: const {'text': 'hello'},
          children: [
            WidgetNode(
              id: 'child-1',
              type: 'text',
              properties: const {'text': 'c'},
            ),
          ],
        ),
      ],
    );

    final file = File('${tempDir.path}/schema.json');
    await file.writeAsString(jsonEncode(SchemaSerializer.toJson(state)));

    final readBack =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final restored = SchemaSerializer.fromJson(readBack);

    expect(restored.rootNodes, hasLength(1));
    expect(restored.rootNodes.first.children.first.id, 'child-1');
  });
}
