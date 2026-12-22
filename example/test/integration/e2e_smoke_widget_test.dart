import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/vitrine_harness.dart';

/// Espelha CT-038/039 na suíte `flutter test` (sem `integration_test` + device).
void main() {
  testWidgets('CT-039 smoke_demo_opens_on_editor_without_login_fields', (
    tester,
  ) async {
    await pumpVitrineApp(tester);
    // A vitrine abre direto no Editor.
    expect(find.text('Componentes'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('CT-038 smoke_reaches_the_three_screens', (tester) async {
    await pumpVitrineApp(tester, surfaceSize: const Size(1280, 1200));

    // 1. Editor
    expect(find.text('Componentes'), findsOneWidget);

    // 2. Eventos
    await openShellTab(tester, 1);
    expect(find.textContaining('Eventos para'), findsOneWidget);
    expect(find.text('Log de eventos'), findsOneWidget);
    // Drena timers dos componentes da tela de teste antes de trocar de aba.
    await tester.pump(const Duration(seconds: 3));

    // 3. Preview
    await openShellTab(tester, 2);
    expect(find.textContaining('Nada para pré-visualizar'), findsOneWidget);
  });
}
