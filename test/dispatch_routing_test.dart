import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schema_sdui/schema_sdui.dart';

import 'perf_limits.dart';

class _Leaf extends ComponentDefinition {
  @override
  String get type => 'leaf';

  @override
  String get name => 'Leaf';

  @override
  String get description => '';

  @override
  bool get acceptsChildren => false;

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    return Text('leaf:${node.id}', textDirection: TextDirection.ltr);
  };
}

class _Column extends ComponentDefinition {
  @override
  String get type => 'column';

  @override
  String get name => 'Column';

  @override
  String get description => '';

  @override
  bool get acceptsChildren => true;

  @override
  ComponentBuilder get builder => (context, node, children, {data}) {
    return Column(children: children);
  };
}

WidgetNode _chain(int count) {
  WidgetNode? current;
  for (var i = count - 1; i >= 0; i--) {
    current = WidgetNode(
      id: 'n$i',
      type: i == count - 1 ? 'leaf' : 'column',
      children: current == null ? const [] : [current],
    );
  }
  return current!;
}

void main() {
  setUpAll(() {
    Schemas.manager.registerComponent(_Leaf());
    Schemas.manager.registerComponent(_Column());
  });

  testWidgets('dispatchUpdate byId refreshes target subtree', (tester) async {
    final root = WidgetNode(
      id: 'root',
      type: 'column',
      children: [
        WidgetNode(id: 'a', type: 'leaf'),
        WidgetNode(id: 'b', type: 'leaf'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SchemaWidget(node: root)),
      ),
    );

    SchemaComponentController.dispatchUpdate(SchemaUpdateEvent.byId('a'));
    await tester.pump();
    expect(find.text('leaf:a'), findsOneWidget);
    expect(find.text('leaf:b'), findsOneWidget);
  });

  testWidgets('dispatchUpdate all on deep tree completes quickly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SchemaWidget(node: _chain(80))),
      ),
    );
    await tester.pump();

    final stopwatch = Stopwatch()..start();
    SchemaComponentController.dispatchUpdate(SchemaUpdateEvent.byId('n40'));
    await tester.pump();
    stopwatch.stop();

    expect(stopwatch.elapsedMilliseconds, lessThan(500));
    expect(find.text('leaf:n79'), findsOneWidget);
  });

  testWidgets('PERF-GATE dispatchUpdate byId on N=200', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SchemaWidget(node: _chain(200))),
      ),
    );
    await tester.pump();

    final stopwatch = Stopwatch()..start();
    SchemaComponentController.dispatchUpdate(SchemaUpdateEvent.byId('n100'));
    await tester.pump();
    stopwatch.stop();

    final limit = perfLimitMs('SDUI_PERF_BYID_MS', 200);
    expect(
      stopwatch.elapsedMilliseconds,
      lessThan(limit),
      reason: 'byId N=200 excedeu ${limit}ms (ajuste SDUI_PERF_BYID_MS)',
    );
  });

  testWidgets('PERF-GATE dispatchUpdate all on N=200 stress', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SchemaWidget(node: _chain(200))),
      ),
    );
    await tester.pump();

    final stopwatch = Stopwatch()..start();
    SchemaComponentController.dispatchUpdate(SchemaUpdateEvent.all());
    await tester.pump();
    stopwatch.stop();

    final limit = perfLimitMs('SDUI_PERF_ALL_MS', 2000);
    expect(
      stopwatch.elapsedMilliseconds,
      lessThan(limit),
      reason: 'all() N=200 excedeu ${limit}ms (ajuste SDUI_PERF_ALL_MS)',
    );
    expect(find.text('leaf:n199'), findsOneWidget);
  });

  test('emitPublicEvents suppresses public stream', () async {
    SchemaEngineConfig.emitPublicEvents = false;
    addTearDown(() => SchemaEngineConfig.emitPublicEvents = true);

    Object? received;
    final sub = SchemaComponentController.events.listen((e) {
      received = e;
    });

    SchemaComponentController.dispatchUpdate(SchemaUpdateEvent.byId('x'));
    await Future<void>.delayed(Duration.zero);

    expect(received, isNull);
    await sub.cancel();
  });
}
