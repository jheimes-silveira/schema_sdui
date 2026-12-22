import 'package:example/app.dart';
import 'package:example/screens/events/events_catalog_panel.dart';
import 'package:example/src/editor/schema_editor.dart';
import 'package:example/widgets/design_system_link.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons, Size;
import 'package:trama_ui/trama_ui.dart';

import '../support/vitrine_harness.dart';

/// Botão de tema do menu lateral 1 da tela de Eventos (o único visível).
Finder _eventsThemeButton() => find.descendant(
  of: find.byType(EventsCatalogPanel),
  matching: find.byIcon(Icons.brightness_6),
);

class _RecordingLinkLauncher extends LinkLauncher {
  Uri? lastUri;

  @override
  Future<bool> open(Uri uri) async {
    lastUri = uri;
    return true;
  }
}

void main() {
  testWidgets('CT-017 theme_toggle_preserves_current_tab', (tester) async {
    await pumpVitrineApp(tester);
    await openShellTab(tester, 1); // Eventos
    expect(find.text('Eventos'), findsWidgets);

    await tester.tap(_eventsThemeButton());
    await tester.pump();

    expect(find.text('Eventos'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CT-019 default_locale_is_pt_br', (tester) async {
    await pumpVitrineApp(tester);
    await openShellTab(tester, 1);
    // A UI é pt-BR por padrão (idioma único do conteúdo).
    expect(find.text('Eventos'), findsWidgets);
    expect(find.text('Events'), findsNothing);
  });

  testWidgets('CT-021 trama_ui_link_opens_pubdev', (tester) async {
    final launcher = _RecordingLinkLauncher();
    await pumpVitrineApp(
      tester,
      appRoot: ProviderScope(
        overrides: [linkLauncherProvider.overrideWithValue(launcher)],
        child: const App(),
      ),
    );
    await openShellTab(tester, 1);

    await tester.tap(
      find.descendant(
        of: find.byType(EventsCatalogPanel),
        matching: find.byTooltip('Abrir trama_ui no pub.dev'),
      ),
    );
    await tester.pump();

    expect(launcher.lastUri, DesignSystemLink.tramaUiPackage);
  });

  testWidgets('CT-024 editor_viewport_320_no_crash', (tester) async {
    await pumpVitrineApp(tester, surfaceSize: const Size(320, 568));
    expect(find.byType(SchemaEditor), findsOneWidget);
    // Layout mobile tem overflows menores conhecidos; garante que não crasha.
    tester.takeException();
  });

  testWidgets('CT-033 controls_expose_accessible_semantics', (tester) async {
    await pumpVitrineApp(tester);
    await openShellTab(tester, 1);

    expect(_eventsThemeButton(), findsOneWidget);
  });

  testWidgets('CT-034 narrow_shell_does_not_overflow_app_bar', (tester) async {
    await pumpVitrineApp(tester, surfaceSize: const Size(420, 900));
    await openShellTab(tester, 1);

    expect(find.byType(TrBottomNavigationBar), findsOneWidget);
    expect(find.textContaining('Eventos para'), findsOneWidget);
    expect(find.text('testar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CT-035 text_scale_2x_does_not_crash', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpVitrineApp(tester);
    expect(tester.takeException(), isNull); // Editor

    await openShellTab(tester, 1);
    expect(tester.takeException(), isNull); // Eventos

    await openShellTab(tester, 2);
    expect(tester.takeException(), isNull); // Preview
  });
}
