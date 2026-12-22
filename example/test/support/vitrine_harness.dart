import 'package:example/app.dart';
import 'package:example/components/custom_app_schema.dart';
import 'package:flutter/material.dart' as fm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:example/theme/editorial_papel_theme.dart';
import 'package:trama_ui/trama_ui.dart';

/// Ajusta a superfície do teste de forma que `MediaQuery` e o render view
/// vejam o MESMO tamanho (o `setSurfaceSize` não atualiza o `MediaQuery`).
void _setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Registra componentes e monta o app da vitrine para testes de widget.
Future<void> pumpVitrineApp(
  WidgetTester tester, {
  Size surfaceSize = const Size(1280, 800),
  Widget? appRoot,
}) async {
  Schemas.load(CustomAppSchema());
  _setViewSize(tester, surfaceSize);
  GoogleFonts.config.allowRuntimeFetching = false;

  await tester.pumpWidget(appRoot ?? const ProviderScope(child: App()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

const _shellTabLabels = ['Editor', 'Eventos', 'Preview'];

/// Navega para uma aba do shell (0 = Editor, 1 = Eventos, 2 = Preview).
Future<void> openShellTab(WidgetTester tester, int tabIndex) async {
  final bar = find.byType(TrBottomNavigationBar);
  if (bar.evaluate().isNotEmpty) {
    final labelFinder = find.descendant(
      of: bar,
      matching: find.text(_shellTabLabels[tabIndex]),
    );
    if (labelFinder.evaluate().isNotEmpty) {
      await tester.tap(labelFinder);
    } else {
      final tabs = find.descendant(
        of: bar,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString().contains('InkWell'),
        ),
      );
      await tester.tap(tabs.at(tabIndex));
    }
  } else {
    final destinations = find.byType(NavigationDestination);
    if (destinations.evaluate().isNotEmpty) {
      await tester.tap(destinations.at(tabIndex));
    } else {
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ListTile).at(tabIndex));
    }
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  // Telas com carregamento assíncrono (ex.: Eventos) resolvem em ~500 ms.
  await tester.pump(const Duration(milliseconds: 600));
}

/// Monta um widget isolado com o tema da Trama UI (para telas fora do shell).
Future<void> pumpThemedWidget(
  WidgetTester tester,
  Widget child, {
  Size surfaceSize = const Size(1280, 800),
  ProviderContainer? container,
}) async {
  _setViewSize(tester, surfaceSize);
  GoogleFonts.config.allowRuntimeFetching = false;

  final app = fm.MaterialApp(
    theme: fm.ThemeData(brightness: Brightness.light, useMaterial3: true),
    supportedLocales: const [Locale('pt', 'BR'), Locale('en')],
    localizationsDelegates: [
      TrLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    builder: (context, navChild) => fm.Theme(
      // ignore: deprecated_member_use — injeção TrTheme via API Flutter legada
      data: EditorialPapelTheme.light,
      child: MaterialUiCompatibilityBridge(
        child: navChild ?? const fm.SizedBox.shrink(),
      ),
    ),
    home: fm.Scaffold(body: child),
  );

  await tester.pumpWidget(
    container == null
        ? ProviderScope(child: app)
        : UncontrolledProviderScope(container: container, child: app),
  );
  await tester.pump();
}
