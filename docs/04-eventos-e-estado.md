# 04 — Eventos e estado

Teste cada mecanismo na aba **Eventos** da [live demo](https://schema-sdui-demo.web.app) ou em `example/`. Catálogo clicável: [`event_catalog.dart`](../example/lib/screens/events/event_catalog.dart).

## Visão geral

| Direção | API | Rebuild na UI? |
|---|---|---|
| Host força refresh | `dispatchUpdate(SchemaUpdateEvent.*)` | Sim |
| Host empurra dados | `dispatchDataById` / `dispatchDataByType` | Sim |
| Host injeta na renderização | `SchemaWidget(dataOverrides: …)` | Sim (dado efetivo) |
| Componente notifica sem rebuild | `updateExternalState` + `onObserve*` | Não |
| UI → host | `SchemaActionScope.emit` → `onAction` | Callback |
| Host → componente | `dispatchAction<T>(id, action)` | Depende do handler |
| Telemetria | `SchemaComponentController.events` | — |

**Precedência do dado efetivo:** `dataOverrides[id]` → `dataOverrides[type]` → estado interno; maps são **mesclados**.

## Push após async (`onInit`)

```dart
@override
Future<void> onInit(BuildContext context, WidgetNode node) async {
  final stock = await fetchStock();
  SchemaComponentController.dispatchDataById(node.id, {
    'stock': stock,
  });
}
```

Exemplo: [`stock_status_component.dart`](../example/lib/components/stock_status_component.dart).

## Componente emite ação

```dart
final bus = SchemaActionScope.of(context);
bus.emit(node, 'add_to_cart', {
  'id': productId,
  'name': name,
  'price': price,
});
```

Host:

```dart
SchemaWidget(
  node: root,
  dataOverrides: overrides,
  onAction: (node, action, data) {
    if (action == 'add_to_cart') { /* atualizar carrinho */ }
  },
);
```

Implementação da loja: [`events_page.dart`](../example/lib/screens/events/events_page.dart).

## Host pergunta ao componente

```dart
final stock = await SchemaComponentController.dispatchAction<int>(
  'product_headphones',
  'get_stock',
);
```

No componente: `onReceiveAction` com `switch (action)` — [`ProductCardComponent`](../example/lib/components/ecommerce_store_components.dart).

## Overrides (estado de sessão)

```dart
SchemaWidget(
  node: root,
  dataOverrides: {
    'store_hero': {'titleColor': '#FFD54F'},
    'cart_summary': cart.toJson(),
  },
);
```

Na demo: cards **Desconto 20%** e **Destaque no herói** no catálogo.

## `ActionHandler` vs `SchemaActionScope.emit`

| | `ActionHandler.execute` | `emit` + `onAction` |
|---|---|---|
| Formato | Mapa JSON `{ "type": "snack_bar", "params": {} }` | String `action` + payload livre |
| Onde | [`action_handler.dart`](../lib/src/schema/action_handler.dart) | Vitrine / apps custom |
| Quando usar | Ações genéricas declaradas no JSON do backend | Lógica de negócio tipada no host |

A vitrine usa **`emit`**; `ActionHandler` é opcional para protótipos com ações embutidas no schema.

## Desempenho

- Prefira **`dispatchDataById`** e **`dispatchUpdate(byId)`**; trate **`SchemaUpdateEvent.all()`** como stress test (ver card *Global Refresh (stress)* na demo).
- Detalhes e matriz de prioridades: [desempenho-motor.md](desempenho-motor.md).

Próximo: [05 — Integração backend](05-integracao-backend.md).