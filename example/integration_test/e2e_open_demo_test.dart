import 'package:example/app.dart';
import 'package:example/components/custom_app_schema.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CT-039 e2e_demo_opens_without_login', (tester) async {
    Schemas.load(CustomAppSchema());
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    expect(find.textContaining('SDUI'), findsWidgets);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Abrir no Editor'), findsOneWidget);
  });
}