import 'package:example/components/custom_app_schema.dart';
import 'package:example/components/demo_simple_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schema_sdui/schema_sdui.dart';

void main() {
  setUpAll(() {
    Schemas.load(CustomAppSchema());
  });

  test('editor_palette_lists_only_simple_demo_components', () {
    final palette = definitionsForEditorPalette();
    expect(palette.length, editorPaletteTypes.length);
    for (final def in palette) {
      expect(editorPaletteTypes, contains(def.type));
      expect(def.type.startsWith('demo_'), isTrue);
    }
    expect(
      palette.map((e) => e.type),
      containsAll([
        'demo_container',
        'demo_button',
        'demo_input',
        'demo_tile',
        'demo_column',
        'demo_row',
      ]),
    );
    expect(palette.map((e) => e.type), isNot(contains('counter')));
    expect(palette.map((e) => e.type), isNot(contains('info_list')));
    expect(palette.map((e) => e.type), isNot(contains('action_card')));
  });
}
