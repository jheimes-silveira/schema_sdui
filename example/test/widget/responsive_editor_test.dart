import 'package:example/src/editor/schema_editor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpEditor(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    const ProviderScope(
      child: MaterialApp(home: Scaffold(body: SchemaEditor())),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('CT-023 mobile_viewports_render_without_overflow', (
    tester,
  ) async {
    for (final size in [const Size(360, 800), const Size(390, 844)]) {
      await _pumpEditor(tester, size);

      expect(tester.takeException(), isNull);
      // Sem AppBar acima do device: o canvas vazio mostra a dica.
      expect(
        find.textContaining('Arraste componentes da paleta'),
        findsOneWidget,
      );
      expect(find.byTooltip('Menu 1 — Componentes'), findsOneWidget);
      expect(find.byTooltip('Menu 2 — Inspector'), findsOneWidget);
    }
  });

  testWidgets('CT-026 width_1023_uses_collapsed_rails', (tester) async {
    await _pumpEditor(tester, const Size(1023, 768));

    expect(tester.takeException(), isNull);
    // Entre mobile e desktop do DS os rails existem, mas colapsados (ícones).
    expect(find.text('Componentes'), findsNothing);
    expect(find.byTooltip('Expandir painel de componentes'), findsOneWidget);
    expect(find.byTooltip('Expandir painel do inspector'), findsOneWidget);
    // Sem os overlays do layout mobile.
    expect(find.byTooltip('Menu 1 — Componentes'), findsNothing);
    expect(find.byTooltip('Menu 2 — Inspector'), findsNothing);
  });

  testWidgets('CT-025 desktop_viewport_keeps_three_panel_editor', (
    tester,
  ) async {
    await _pumpEditor(tester, const Size(1280, 800));

    final exception = tester.takeException();
    expect(exception, isNull);
    expect(find.text('Componentes'), findsOneWidget);
    expect(find.text('Inspector'), findsOneWidget);
  });
}
