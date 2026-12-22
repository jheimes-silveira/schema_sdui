import 'package:example/components/custom_app_schema.dart';
import 'package:example/src/editor/canvas/phone_preview.dart';
import 'package:example/src/editor/sidebar/widget_palette.dart';
import 'package:example/src/editor/schema_editor_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

import '../support/vitrine_harness.dart';

void main() {
  setUpAll(() {
    Schemas.load(CustomAppSchema());
  });

  testWidgets('palette_tap_does_not_add_without_drag', (tester) async {
    final state = SchemaEditorState();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              SizedBox(
                width: 240,
                child: SingleChildScrollView(
                  child: WidgetPalette(state: state),
                ),
              ),
              Expanded(
                child: Center(child: PhonePreview(state: state)),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Botão'));
    await tester.pump();
    expect(state.rootNodes, isEmpty);
  });

  testWidgets('demo_column_and_row_mount_without_layout_errors', (
    tester,
  ) async {
    final state = SchemaEditorState();
    state.insertRootWidget('demo_column', 0);
    final columnId = state.rootNodes.first.id;
    state.insertChildWidget(columnId, 'demo_container', 0);
    state.insertRootWidget('demo_row', 1);
    final rowId = state.rootNodes[1].id;
    state.insertChildWidget(rowId, 'demo_button', 0);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              height: 640,
              child: PhonePreview(state: state),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Coluna'), findsWidgets);
    expect(find.textContaining('Linha'), findsWidgets);
    expect(find.textContaining('agrupador'), findsWidgets);
  });

  testWidgets('editor_shell_exposes_palette_and_device_builder', (
    tester,
  ) async {
    await pumpVitrineApp(tester, surfaceSize: const Size(1280, 900));
    // A vitrine abre direto no Editor (aba 0).
    expect(find.text('Componentes'), findsOneWidget);
    expect(find.text('Inspector'), findsOneWidget);
    expect(find.textContaining('arraste'), findsWidgets);
    expect(find.byTooltip('Como montar a tela'), findsOneWidget);
  });
}
