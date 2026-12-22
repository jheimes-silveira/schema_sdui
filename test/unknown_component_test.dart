import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schema_sdui/schema_sdui.dart';

void main() {
  testWidgets('unknown component type shows debug placeholder', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SchemaWidget(
          node: WidgetNode(id: 'n1', type: 'not_registered'),
        ),
      ),
    );

    expect(find.textContaining('not_registered'), findsOneWidget);
    expect(find.textContaining('n1'), findsOneWidget);
  });
}
