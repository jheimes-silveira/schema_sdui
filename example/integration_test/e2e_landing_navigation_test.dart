import 'package:example/app.dart';
import 'package:example/components/custom_app_schema.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';

import '../test/support/vitrine_harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CT-038 e2e_landing_reaches_demos_in_two_clicks', (tester) async {
    Schemas.load(CustomAppSchema());
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();

    final destinations = [
      ('Ver Reatividade', 'Controller'),
      ('Ver Produção', 'Produção (SDUI)'),
      ('Ver Preview', 'Smartphone Ultra Pro'),
    ];

    for (final (cta, marker) in destinations) {
      await openShellTab(tester, 0);
      await tester.tap(find.text(cta));
      await tester.pumpAndSettle();
      expect(find.textContaining(marker.split(' ').first), findsWidgets);
    }

    await openShellTab(tester, 0);
    await tester.tap(find.text('Abrir no Editor'));
    await tester.pumpAndSettle();
    expect(find.text('Componentes'), findsOneWidget);
  });
}