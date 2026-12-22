import 'package:example/screens/events/ecommerce_cart.dart';
import 'package:example/screens/events/event_log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EventLogController', () {
    test(
      'coalesce notificações de uma rajada e respeita a capacidade',
      () async {
        final controller = EventLogController(capacity: 3);
        var notifications = 0;
        controller.addListener(() => notifications++);

        for (var i = 0; i < 10; i++) {
          controller.log(EventLogCategory.push, 'evento $i');
        }

        // Nada é notificado de forma síncrona: a rajada vira uma microtask.
        expect(notifications, 0);
        await Future<void>.delayed(Duration.zero);

        expect(notifications, 1);
        expect(controller.entries.length, 3);
        expect(controller.entries.first.title, 'evento 9');
        controller.dispose();
      },
    );

    test('filtro por categoria invalida o cache de visíveis', () {
      final controller = EventLogController();
      controller.log(EventLogCategory.push, 'push');
      controller.log(EventLogCategory.action, 'ação');

      expect(controller.visibleEntries.length, 2);
      expect(controller.presentCategories, {
        EventLogCategory.push,
        EventLogCategory.action,
      });

      controller.toggleCategory(EventLogCategory.push);
      expect(controller.visibleEntries.length, 1);
      expect(
        controller.visibleEntries.single.category,
        EventLogCategory.action,
      );

      controller.clear();
      expect(controller.visibleEntries, isEmpty);
      controller.dispose();
    });
  });

  group('CartController', () {
    test('calcula quantidade, subtotal, desconto e total', () {
      final cart = CartController();
      cart.add(id: 'a', name: 'A', price: 100, image: '');
      cart.add(id: 'a', name: 'A', price: 100, image: '');
      cart.add(id: 'b', name: 'B', price: 50, image: '');

      expect(cart.count, 3);
      expect(cart.subtotal, 250);
      expect(cart.items.length, 2);

      cart.applyDiscount(20);
      expect(cart.discount, 50);
      expect(cart.total, 200);

      cart.decrement('a');
      expect(cart.count, 2);

      cart.remove('a');
      expect(cart.items.length, 1);

      cart.clear();
      expect(cart.isEmpty, isTrue);
      expect(cart.discountPercent, 0);
      cart.dispose();
    });

    test('addFromPayload tolera payloads inválidos', () {
      final cart = CartController();
      expect(cart.addFromPayload(null), isFalse);
      expect(cart.addFromPayload({'id': 'x'}), isFalse);
      expect(
        cart.addFromPayload({
          'id': 'x',
          'name': 'Produto X',
          'price': 10.5,
          'image': 'img.png',
        }),
        isTrue,
      );
      expect(cart.count, 1);
      cart.dispose();
    });
  });
}
