import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schema_sdui/schema_sdui.dart';

class _PerfLeaf extends ComponentDefinition {
  @override
  String get type => 'perf_leaf';

  @override
  String get name => 'Perf Leaf';

  @override
  String get description => '';

  @override
  bool get acceptsChildren => false;

  @override
  ComponentBuilder get builder =>
      (context, node, children, {data}) => Text('${node.id}:${data ?? 0}');
}

class _PerfColumn extends ComponentDefinition {
  @override
  String get type => 'perf_column';

  @override
  String get name => 'Perf Column';

  @override
  String get description => '';

  @override
  bool get acceptsChildren => true;

  @override
  ComponentBuilder get builder =>
      (context, node, children, {data}) => Column(children: children);
}

WidgetNode _buildTree(int breadth, int depth, {String prefix = 'n'}) {
  if (depth <= 1) {
    return WidgetNode(id: prefix, type: 'perf_leaf');
  }
  return WidgetNode(
    id: prefix,
    type: 'perf_column',
    children: [
      for (var i = 0; i < breadth; i++)
        _buildTree(breadth, depth - 1, prefix: '${prefix}_$i'),
    ],
  );
}

void main() {
  setUpAll(() {
    Schemas.manager.registerComponent(_PerfLeaf());
    Schemas.manager.registerComponent(_PerfColumn());
  });

  testWidgets('dispatchDataById atualiza alvo na árvore', (tester) async {
    final root = _buildTree(3, 3);
    const targetId = 'n_0_0';

    await tester.pumpWidget(MaterialApp(home: SchemaWidget(node: root)));

    SchemaComponentController.dispatchDataById(targetId, 7);
    await tester.pump();

    expect(find.text('$targetId:7'), findsOneWidget);
  });

  testWidgets('dispatchUpdate(byId) mantém árvore montada', (tester) async {
    final left = WidgetNode(id: 'left', type: 'perf_leaf');
    final right = WidgetNode(id: 'right', type: 'perf_leaf');
    final root = WidgetNode(
      id: 'root',
      type: 'perf_column',
      children: [left, right],
    );

    await tester.pumpWidget(MaterialApp(home: SchemaWidget(node: root)));

    SchemaComponentController.dispatchUpdate(SchemaUpdateEvent.byId('left'));
    await tester.pump();

    expect(find.text('left:0'), findsOneWidget);
    expect(find.text('right:0'), findsOneWidget);
  });
}
