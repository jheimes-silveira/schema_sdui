import 'package:example/components/custom_app_schema.dart';
import 'package:example/components/device_frame.dart';
import 'package:example/screens/events/events_catalog_panel.dart';
import 'package:example/screens/events/events_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:schema_sdui/schema_sdui.dart';
import 'package:trama_ui/trama_ui.dart';

import '../support/vitrine_harness.dart';

/// Rola a lista preguiçosa do device até o alvo ficar montado e visível.
Future<void> _scrollDeviceTo(WidgetTester tester, Finder target) async {
  final scrollable = find.descendant(
    of: find.byType(DeviceFrame),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(target, 300, scrollable: scrollable.first);
  await tester.ensureVisible(target);
  await tester.pump();
}

void main() {
  group('Eventos · loja de demonstração', () {
    testWidgets('adiciona, incrementa e remove produto do carrinho', (
      tester,
    ) async {
      await pumpVitrineApp(tester);
      await openShellTab(tester, 1);

      expect(find.text('Fone UltraSound Pro'), findsOneWidget);

      await _scrollDeviceTo(
        tester,
        find.byKey(const ValueKey('add-headphones')),
      );
      await tester.tap(find.byKey(const ValueKey('add-headphones')));
      await tester.pump();

      await _scrollDeviceTo(
        tester,
        find.byKey(const ValueKey('cart-item-headphones')),
      );
      expect(
        find.byKey(const ValueKey('cart-item-headphones')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('cart-empty')), findsNothing);
      expect(find.text('1 item(ns)'), findsWidgets);

      // Incrementa a quantidade.
      await tester.tap(find.byKey(const ValueKey('inc-headphones')));
      await tester.pump();
      expect(find.text('2 item(ns)'), findsWidgets);

      // Remove o item.
      await tester.tap(find.byKey(const ValueKey('remove-headphones')));
      await tester.pump();
      expect(find.byKey(const ValueKey('cart-empty')), findsOneWidget);
    });

    testWidgets('checkout limpa o carrinho e registra no log', (tester) async {
      await pumpVitrineApp(tester);
      await openShellTab(tester, 1);

      await _scrollDeviceTo(
        tester,
        find.byKey(const ValueKey('add-smartwatch')),
      );
      await tester.tap(find.byKey(const ValueKey('add-smartwatch')));
      await tester.pump();

      await _scrollDeviceTo(
        tester,
        find.byKey(const ValueKey('checkout-button')),
      );
      await tester.tap(find.byKey(const ValueKey('checkout-button')));
      await tester.pump();

      expect(find.byKey(const ValueKey('cart-empty')), findsOneWidget);
      expect(find.text('Pedido finalizado'), findsOneWidget);
    });

    testWidgets('layout compacto renderiza a loja sem estourar', (
      tester,
    ) async {
      Schemas.load(CustomAppSchema());
      await pumpThemedWidget(
        tester,
        const EventsPage(),
        surfaceSize: const Size(420, 800),
      );

      expect(find.text('Flux Store'), findsOneWidget);
      await _scrollDeviceTo(tester, find.text('Fone UltraSound Pro'));
      expect(find.text('Fone UltraSound Pro'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('botão de adicionar expõe nome acessível', (tester) async {
      Schemas.load(CustomAppSchema());
      await pumpThemedWidget(
        tester,
        const EventsPage(),
        surfaceSize: const Size(420, 800),
      );

      await _scrollDeviceTo(
        tester,
        find.byKey(const ValueKey('add-headphones')),
      );
      final labels = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .map((s) => s.properties.label)
          .whereType<String>();
      expect(labels, contains('Adicionar Fone UltraSound Pro ao carrinho'));
    });

    testWidgets('tema escuro aplica a superfície do DS nos painéis', (
      tester,
    ) async {
      await pumpVitrineApp(tester);
      await openShellTab(tester, 1);

      await tester.tap(
        find.descendant(
          of: find.byType(EventsCatalogPanel),
          matching: find.byIcon(Icons.brightness_6),
        ),
      );
      await tester.pump();
      // A troca de tema é animada (AnimatedTheme) — espera a transição.
      await tester.pump(const Duration(milliseconds: 400));

      final panelElement = tester.element(find.byType(EventsCatalogPanel));
      expect(Theme.of(panelElement).brightness, Brightness.dark);

      final ds = TrTheme.of(panelElement);
      final colors = tester
          .widgetList<Material>(
            find.descendant(
              of: find.byType(EventsCatalogPanel),
              matching: find.byType(Material),
            ),
          )
          .map((m) => m.color);
      expect(colors, contains(ds.colors.surface));
    });

    testWidgets('texto ampliado 2x não estoura', (tester) async {
      Schemas.load(CustomAppSchema());
      await pumpThemedWidget(
        tester,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: const EventsPage(),
          ),
        ),
        surfaceSize: const Size(420, 800),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
