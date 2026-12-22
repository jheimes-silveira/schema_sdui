import 'package:example/components/custom_app_schema.dart';
import 'package:example/drag_and_drop/editor_drag_data.dart';
import 'package:example/drag_and_drop/editor_drop_acceptance.dart';
import 'package:example/src/editor/canvas/phone_preview.dart';
import 'package:example/src/editor/schema_editor.dart';
import 'package:example/src/editor/schema_editor_state.dart';
import 'package:example/src/editor/sidebar/component_palette_rail.dart';
import 'package:example/src/editor/sidebar/inspector_rail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schema_sdui/schema_sdui.dart';

class _OverflowComponent extends ComponentDefinition {
  @override
  String get type => 'test_overflow';
  @override
  String get name => 'Explosão de layout';
  @override
  String get description => 'Simula overflow para testar a rejeição.';
  @override
  bool get acceptsChildren => false;
  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    throw FlutterError('A RenderFlex overflowed by 120 pixels on the right.');
  };
}

class _CountingComponent extends ComponentDefinition {
  static final Map<String, int> builds = {};

  @override
  String get type => 'test_counting';
  @override
  String get name => 'Contador de builds';
  @override
  String get description => 'Conta quantas vezes cada nó foi reconstruído.';
  @override
  bool get acceptsChildren => false;
  @override
  Map<String, dynamic> get properties => {'value': 0};
  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    builds[node.id] = (builds[node.id] ?? 0) + 1;
    return SizedBox(height: 8, child: Text('cnt-${node.id}'));
  };
}

Future<void> _pumpDesktopEditor(
  WidgetTester tester, {
  SchemaEditorState? state,
}) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(body: SchemaEditor(initialState: state)),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() {
    Schemas.load(CustomAppSchema());
    Schemas.manager.registerComponent(_OverflowComponent());
    Schemas.manager.registerComponent(_CountingComponent());
  });

  group('Ponto 1 — device grande e sem AppBar', () {
    testWidgets('device ocupa a maior parte da altura e nao ha AppBar', (
      tester,
    ) async {
      await _pumpDesktopEditor(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(AppBar), findsNothing);

      final phoneSize = tester.getSize(find.byType(PhonePreview));
      expect(phoneSize.height, greaterThan(700));
      expect(phoneSize.width, greaterThan(320));
    });
  });

  group('Ponto 2 — rails recolhiveis (apenas icones)', () {
    testWidgets('paleta recolhe e expande', (tester) async {
      await _pumpDesktopEditor(tester);
      expect(find.text('Componentes'), findsOneWidget);
      expect(
        tester.getSize(find.byType(ComponentPaletteRail)).width,
        ComponentPaletteRail.width,
      );

      await tester.tap(find.byTooltip(ComponentPaletteRail.collapseTooltip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Componentes'), findsNothing);
      expect(
        find.byTooltip(ComponentPaletteRail.expandTooltip),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byType(ComponentPaletteRail)).width,
        ComponentPaletteRail.collapsedWidth,
      );
      // Os itens continuam presentes como ícones (com tooltip de arraste).
      expect(find.byTooltip('Arrastar Coluna'), findsOneWidget);

      await tester.tap(find.byTooltip(ComponentPaletteRail.expandTooltip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Componentes'), findsOneWidget);
      expect(
        tester.getSize(find.byType(ComponentPaletteRail)).width,
        ComponentPaletteRail.width,
      );
    });

    testWidgets('inspector recolhe e expande', (tester) async {
      await _pumpDesktopEditor(tester);
      expect(find.text('Inspector'), findsOneWidget);

      await tester.tap(find.byTooltip(InspectorRail.collapseTooltip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Inspector'), findsNothing);
      expect(find.byTooltip(InspectorRail.expandTooltip), findsOneWidget);
      expect(
        tester.getSize(find.byType(InspectorRail)).width,
        InspectorRail.collapsedWidth,
      );
      expect(find.byTooltip('Limpar seleção'), findsOneWidget);

      await tester.tap(find.byTooltip(InspectorRail.expandTooltip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Inspector'), findsOneWidget);
      expect(
        tester.getSize(find.byType(InspectorRail)).width,
        InspectorRail.width,
      );
    });
  });

  group('Ponto 3 — inspector tipado reflete no componente', () {
    testWidgets('Coluna: spacing (slider) e title (texto) editaveis', (
      tester,
    ) async {
      final state = SchemaEditorState();
      state.insertRootWidget('demo_column', 0);
      final id = state.rootNodes.first.id;
      state.selectWidget(id);

      await _pumpDesktopEditor(tester, state: state);

      // spacing usa Slider (min/max do PropertyMeta).
      final sliderFinder = find.byType(Slider);
      expect(sliderFinder, findsOneWidget);
      // Durante o arraste só o estado local muda…
      tester.widget<Slider>(sliderFinder).onChanged!(16);
      await tester.pump();
      expect(state.selectedWidget!.properties['spacing'], 8.0);
      // …e o valor é aplicado no commit (soltar).
      tester.widget<Slider>(sliderFinder).onChangeEnd!(16);
      await tester.pump();

      expect(state.selectedWidget!.properties['spacing'], 16);

      // title usa TextField rotulado (commit com debounce).
      final titleField = find.byWidgetPredicate(
        (w) =>
            w is TextField && w.decoration?.labelText == 'Título do agrupador',
      );
      expect(titleField, findsOneWidget);
      await tester.enterText(titleField, 'Minha coluna');
      await tester.pump(const Duration(milliseconds: 250));
      expect(state.selectedWidget!.properties['title'], 'Minha coluna');
    });

    testWidgets('Container: cor (dropdown) e altura (slider) editaveis', (
      tester,
    ) async {
      final state = SchemaEditorState();
      state.insertRootWidget('demo_container', 0);
      final id = state.rootNodes.first.id;
      state.selectWidget(id);

      await _pumpDesktopEditor(tester, state: state);

      final dropdownFinder = find.byType(DropdownButton<String>);
      expect(dropdownFinder, findsOneWidget);
      tester.widget<DropdownButton<String>>(dropdownFinder).onChanged!('red');
      await tester.pump();
      expect(state.selectedWidget!.properties['color'], 'red');

      final sliderFinder = find.byType(Slider);
      expect(sliderFinder, findsOneWidget);
      tester.widget<Slider>(sliderFinder).onChangeEnd!(100);
      await tester.pump();
      expect(state.selectedWidget!.properties['height'], 100);
    });
  });

  group('Desempenho — rebuild localizado', () {
    testWidgets('editar/selecionar um nó não reconstrói os irmãos', (
      tester,
    ) async {
      final state = SchemaEditorState();
      state.insertRootWidget('test_counting', 0);
      state.insertRootWidget('test_counting', 1);
      final a = state.rootNodes[0].id;
      final b = state.rootNodes[1].id;

      await _pumpDesktopEditor(tester, state: state);

      _CountingComponent.builds.clear();
      state.updateWidgetProperties(a, {'value': 1});
      await tester.pump();

      expect(_CountingComponent.builds[a] ?? 0, greaterThan(0));
      expect(_CountingComponent.builds[b] ?? 0, 0);

      _CountingComponent.builds.clear();
      state.selectWidget(a);
      await tester.pump();

      expect(_CountingComponent.builds[a] ?? 0, greaterThan(0));
      expect(_CountingComponent.builds[b] ?? 0, 0);
    });

    testWidgets('drop valida sem mutar a árvore e sem vazar exceção', (
      tester,
    ) async {
      final state = SchemaEditorState();
      state.insertRootWidget('demo_column', 0);
      final columnId = state.rootNodes.first.id;

      await _pumpDesktopEditor(tester, state: state);

      final context = tester.element(find.byType(PhonePreview));
      final future = EditorDropAcceptance.evaluatePaletteDrop(
        context,
        state,
        const PaletteDragData('demo_button'),
        0,
        parentId: columnId,
      );
      await tester.pump();
      await tester.pump();
      final result = await future;

      expect(result, isA<EditorDropAccepted>());
      expect(tester.takeException(), isNull);
    });
  });

  group('Pontos 4 e 5 — validacao e mensagem amigavel', () {
    testWidgets('drop que quebra o layout e rejeitado sem mutar a arvore', (
      tester,
    ) async {
      final state = SchemaEditorState();
      await _pumpDesktopEditor(tester, state: state);

      final context = tester.element(find.byType(PhonePreview));
      final future = EditorDropAcceptance.evaluatePaletteDrop(
        context,
        state,
        const PaletteDragData('test_overflow'),
        0,
      );
      await tester.pump();
      await tester.pump();
      final result = await future;

      expect(result, isA<EditorDropRejected>());
      final rejection = result as EditorDropRejected;
      expect(rejection.kind, EditorDropRejectionKind.overflow);
      expect(rejection.title, contains('Conteúdo maior'));
      expect(rejection.message, contains('não cabe'));
      expect(rejection.suggestion, isNotNull);
      // Nada foi adicionado à árvore viva.
      expect(state.rootNodes, isEmpty);
      // O erro esperado do probe não vazou para o tester.
      expect(tester.takeException(), isNull);
    });

    testWidgets('feedback exibe titulo, motivo e sugestao', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => EditorDropAcceptance.showRejectedSnackBar(
                  context,
                  'O componente excede o espaço disponível.',
                  title: 'Conteúdo maior que o espaço disponível',
                  suggestion: 'Reduza o espaçamento e tente novamente.',
                  kind: EditorDropRejectionKind.overflow,
                ),
                child: const Text('Disparar'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Disparar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('Conteúdo maior que o espaço disponível'),
        findsOneWidget,
      );
      expect(
        find.text('O componente excede o espaço disponível.'),
        findsOneWidget,
      );
      expect(
        find.text('Reduza o espaçamento e tente novamente.'),
        findsOneWidget,
      );
      // Drena o timer do SnackBar para não deixar pendências no teste.
      await tester.pump(const Duration(seconds: 8));
    });
  });

  group('Ponto 6 — botao de exclusao a direita do device', () {
    testWidgets('FAB fica a direita e centralizado verticalmente', (
      tester,
    ) async {
      final state = SchemaEditorState();
      state.insertRootWidget('demo_column', 0);
      state.selectWidget(state.rootNodes.first.id);

      await _pumpDesktopEditor(tester, state: state);
      await tester.pump(const Duration(milliseconds: 350));

      final phoneRect = tester.getRect(find.byType(PhonePreview));
      final fabFinder = find.byType(FloatingActionButton);
      expect(fabFinder, findsOneWidget);
      final fabRect = tester.getRect(fabFinder);

      expect(fabRect.left, greaterThanOrEqualTo(phoneRect.right));
      expect((fabRect.center.dy - phoneRect.center.dy).abs(), lessThan(2.0));
    });
  });
}
