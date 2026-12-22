import 'package:example/components/custom_app_schema.dart';
import 'package:example/components/demo_simple_components.dart';
import 'package:example/drag_and_drop/editor_drop_acceptance.dart';
import 'package:example/src/editor/schema_editor_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schema_sdui/schema_sdui.dart';

void main() {
  setUpAll(() {
    Schemas.load(CustomAppSchema());
  });

  group('PropertySchema', () {
    test('demo_column expõe spacing numérico com limites e coerção', () {
      final column = DemoColumnComponent();
      final spacingMeta = column.propertySchema.firstWhere(
        (m) => m.key == 'spacing',
      );
      expect(spacingMeta.type, PropertyType.number);
      expect(spacingMeta.min, 4);
      expect(spacingMeta.max, 24);

      expect(spacingMeta.coerce('12'), 12);
      expect(spacingMeta.coerce(16.0), 16.0);
      expect(spacingMeta.coerce('7,5'), 7.5);
      expect(() => spacingMeta.coerce('abc'), throwsA(isA<FormatException>()));
      expect(() => spacingMeta.coerce(30), throwsA(isA<FormatException>()));
    });

    test('demo_container expõe cor como choice com opções válidas', () {
      final container = DemoContainerComponent();
      final colorMeta = container.propertySchema.firstWhere(
        (m) => m.key == 'color',
      );
      expect(colorMeta.type, PropertyType.choice);
      expect(colorMeta.options, containsAll(['blue', 'green', 'red']));
      expect(colorMeta.coerce('red'), 'red');
      expect(
        () => colorMeta.coerce('rosa-choque'),
        throwsA(isA<FormatException>()),
      );
    });

    test('schema padrão é inferido das propriedades default', () {
      final schema = DemoButtonComponent().propertySchema;
      expect(schema.single.key, 'label');
      expect(schema.single.type, PropertyType.string);
    });
  });

  group('Notificações granulares do estado', () {
    test('updateWidgetProperties não notifica o estado inteiro', () {
      final state = SchemaEditorState()..insertRootWidget('demo_column', 0);
      final id = state.rootNodes.first.id;

      var stateNotifications = 0;
      var propertyNotifications = 0;
      state.addListener(() => stateNotifications++);
      state.propertiesChanged.addListener(() => propertyNotifications++);

      state.updateWidgetProperties(id, {'spacing': 12});

      expect(stateNotifications, 0);
      expect(propertyNotifications, 1);
      expect(state.propertiesChanged.lastNodeId, id);
      expect(state.selectedWidget, isNull);
      expect(state.findNodeById(id)!.properties['spacing'], 12);
    });

    test('índice e profundidade são cacheados e invalidados por mudança', () {
      final state = SchemaEditorState();
      state.insertRootWidget('demo_column', 0);
      final columnId = state.rootNodes.first.id;
      state.insertChildWidget(columnId, 'demo_column', 0);
      final innerId = state.findNodeById(columnId)!.children.first.id;

      final revision = state.structureRevision;
      expect(state.groupDepthOf(innerId), 2);
      // Sem mudança estrutural, a revisão e o cache permanecem.
      expect(state.groupDepthOf(innerId), 2);
      expect(state.structureRevision, revision);

      state.removeWidget(innerId);
      expect(state.structureRevision, greaterThan(revision));
      expect(state.groupDepthOf(innerId), 0);
      expect(state.findNodeById(innerId), isNull);
    });
  });

  group('WidgetNode.deepCopy', () {
    test('copia propriedades e subárvore sem compartilhar referências', () {
      final original = WidgetNode(
        id: 'col',
        type: 'demo_column',
        properties: {'spacing': 8.0},
        children: [
          WidgetNode(
            id: 'child',
            type: 'demo_button',
            properties: {'label': 'Confirmar'},
            parentId: 'col',
          ),
        ],
      );

      final clone = original.deepCopy();
      clone.properties['spacing'] = 20.0;
      clone.children.first.properties['label'] = 'Alterado';
      clone.children.add(WidgetNode(id: 'novo', type: 'demo_tile'));

      expect(original.properties['spacing'], 8.0);
      expect(original.children.length, 1);
      expect(original.children.first.properties['label'], 'Confirmar');
      expect(clone.children.first.parentId, 'col');
    });
  });

  group('Validação estrutural de drop', () {
    SchemaEditorState buildNestedColumns(int depth) {
      final state = SchemaEditorState();
      state.insertRootWidget('demo_column', 0);
      var parentId = state.rootNodes.first.id;
      for (var i = 1; i < depth; i++) {
        state.insertChildWidget(parentId, 'demo_column', 0);
        parentId = state.findNodeById(parentId)!.children.first.id;
      }
      return state;
    }

    test('rejeita agrupamento acima do limite de aninhamento', () {
      final state = buildNestedColumns(kMaxGroupNestingDepth);
      final deepestId = _deepestId(state.rootNodes.first);

      final message = EditorDropAcceptance.validateStructural(
        state,
        'demo_column',
        parentId: deepestId,
      );
      expect(message, contains('Limite de agrupamentos aninhados'));

      // Componente não-agrupador continua permitido no mesmo agrupador.
      expect(
        EditorDropAcceptance.validateStructural(
          state,
          'demo_button',
          parentId: deepestId,
        ),
        isNull,
      );
    });

    test('rejeita mover agrupador para dentro de um descendente', () {
      final state = buildNestedColumns(2);
      final rootId = state.rootNodes.first.id;
      final childId = state.rootNodes.first.children.first.id;

      final message = EditorDropAcceptance.validateReorder(
        state,
        rootId,
        parentId: childId,
      );
      expect(message, contains('próprios filhos'));

      final moved = state.moveWidget(rootId, 0, newParentId: childId);
      expect(moved, isFalse);
      // Árvore intacta.
      expect(state.rootNodes.first.id, rootId);
      expect(state.rootNodes.first.children.first.id, childId);
    });

    test('moveWidget atualiza parentId ao mover para a raiz', () {
      final state = buildNestedColumns(2);
      final rootId = state.rootNodes.first.id;
      final childId = state.rootNodes.first.children.first.id;

      final moved = state.moveWidget(childId, 0);
      expect(moved, isTrue);
      expect(state.rootNodes.length, 2);
      expect(state.rootNodes.first.children, isEmpty);
      expect(
        state.rootNodes.any((n) => n.id == childId && n.parentId == null),
        isTrue,
      );
      expect(state.findNodeById(rootId)!.id, rootId);
    });
  });
}

String _deepestId(WidgetNode node) {
  var current = node;
  while (current.children.isNotEmpty) {
    current = current.children.first;
  }
  return current.id;
}
