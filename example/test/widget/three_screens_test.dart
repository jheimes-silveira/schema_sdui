import 'package:example/screens/preview/preview_page.dart';
import 'package:example/state/editor_schema.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../support/vitrine_harness.dart';

void main() {
  group('R1/R2 — apenas 3 telas: Editor, Eventos, Preview', () {
    testWidgets('shell expõe exatamente 3 abas e abre no Editor', (
      tester,
    ) async {
      await pumpVitrineApp(tester);

      expect(find.byType(TrBottomNavigationBar), findsOneWidget);
      expect(find.text('Editor'), findsWidgets);
      expect(find.text('Eventos'), findsWidgets);
      expect(find.text('Preview'), findsWidgets);

      // Abre no Editor (aba 0).
      expect(find.text('Componentes'), findsOneWidget);
      expect(find.text('Inspector'), findsOneWidget);
    });
  });

  group('R4 — tela Eventos', () {
    testWidgets(
      '2 menus redimensionáveis (catálogo e log) + device não editável',
      (tester) async {
        await pumpVitrineApp(tester);
        await openShellTab(tester, 1);

        // Dois menus + device em um TrResizable horizontal.
        expect(find.byType(TrResizable), findsOneWidget);
        expect(find.textContaining('Eventos para'), findsOneWidget);
        expect(find.text('Log de eventos'), findsOneWidget);

        // Device com tela pronta (loja de demonstração), sem chrome de editor.
        expect(find.text('Componentes'), findsNothing);
        expect(find.text('Inspector'), findsNothing);
        expect(find.text('Flux Store'), findsOneWidget);
        expect(find.text('Fone UltraSound Pro'), findsOneWidget);

        // Log registra eventos ao interagir com o catálogo.
        expect(find.text('Log de eventos'), findsOneWidget);
        await tester.tap(find.text('Desconto 20%'));
        await tester.pump();
        expect(find.text('Desconto de 20% aplicado'), findsOneWidget);

        await tester.ensureVisible(find.text('Update Carrinho (ID)'));
        await tester.tap(find.text('Update Carrinho (ID)'));
        await tester.pump();
        expect(find.textContaining('Update disparado'), findsWidgets);
      },
    );

    testWidgets('log pode ser limpo', (tester) async {
      await pumpVitrineApp(tester);
      await openShellTab(tester, 1);

      await tester.tap(find.text('Destaque no herói'));
      await tester.pump();
      // Chip do catálogo + entrada do log com o mesmo título.
      expect(find.text('Destaque no herói'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Limpar log'));
      await tester.pump();
      // Sobra apenas o chip do catálogo.
      expect(find.text('Destaque no herói'), findsOneWidget);
    });

    testWidgets('ícone de info mostra o que faz, como usar e onde está', (
      tester,
    ) async {
      await pumpVitrineApp(tester);
      await openShellTab(tester, 1);

      await tester.tap(find.byKey(const ValueKey('info-override_discount')));
      await tester.pumpAndSettle();

      expect(find.text('O QUE FAZ NO PROJETO'), findsOneWidget);
      expect(find.text('COMO USAR'), findsOneWidget);
      expect(find.text('ONDE ESTÁ'), findsOneWidget);
      expect(find.text('cart.applyDiscount(20)'), findsWidgets);
      expect(find.textContaining('ecommerce_cart.dart'), findsOneWidget);

      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      expect(find.text('O QUE FAZ NO PROJETO'), findsNothing);
    });
  });

  group('R5 — tela Preview', () {
    testWidgets('device e JSON lado a lado em TrResizable', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(editorSchemaProvider.notifier).update({
        'config': <String, dynamic>{},
        'rootNodes': [
          {
            'id': 'col',
            'type': 'demo_column',
            'properties': {'title': 'Minha coluna', 'spacing': 8},
            'children': [],
          },
        ],
      });

      await pumpThemedWidget(tester, const PreviewPage(), container: container);

      expect(find.byType(TrResizable), findsOneWidget);
      expect(find.text('JSON gerado pelo Editor'), findsOneWidget);
      // Device renderiza o schema...
      expect(find.textContaining('Minha coluna'), findsWidgets);
      // ...e o JSON mostra o mesmo tipo.
      expect(find.textContaining('"type": "demo_column"'), findsWidgets);
    });

    testWidgets('sem schema mostra estado vazio', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await pumpThemedWidget(tester, const PreviewPage(), container: container);

      expect(find.textContaining('Nada para pré-visualizar'), findsOneWidget);
      expect(find.byType(TrResizable), findsNothing);
    });
  });
}
