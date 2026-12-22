import 'package:example/components/custom_app_schema.dart';
import 'package:example/drag_and_drop/editor_drop_acceptance.dart';
import 'package:example/drag_and_drop/editor_drag_data.dart';
import 'package:example/src/editor/schema_editor_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schema_sdui/schema_sdui.dart';

void main() {
  setUpAll(() {
    Schemas.load(CustomAppSchema());
  });

  test('validateStructural rejects unknown component type', () {
    final state = SchemaEditorState();
    expect(
      EditorDropAcceptance.validateStructural(state, 'tipo_inexistente'),
      isNotNull,
    );
  });

  test('validateStructural rejects drop inside non-container', () {
    final state = SchemaEditorState();
    state.insertRootWidget('demo_button', 0);
    final buttonId = state.rootNodes.first.id;

    expect(
      EditorDropAcceptance.validateStructural(
        state,
        'demo_container',
        parentId: buttonId,
      ),
      contains('não aceita'),
    );
  });

  test('willAcceptPaletteDrop accepts known root insert', () {
    final state = SchemaEditorState();
    expect(
      EditorDropAcceptance.willAcceptPaletteDrop(
        state,
        const PaletteDragData('demo_column'),
        0,
      ),
      isTrue,
    );
  });
}
