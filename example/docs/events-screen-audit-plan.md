# Tela de Eventos — Auditoria, Plano e Execução

> Alvo: `schema_sdui/example` (app vitrine do pacote `schema_sdui`).
> Data: 2026-12-19

## 1. Auditoria (estado encontrado)

### 1.1 Performance / travamentos

| # | Achado | Onde | Impacto |
|---|--------|------|---------|
| A1 | `_indexDeviceTree(rootNode)` é chamado dentro de `build()` e só **adiciona** aos sets, sem limpar | `events_page.dart:120-126,179` | Crescimento ilimitado de memória e trabalho O(árvore) a cada rebuild |
| A2 | `WidgetNode.fromJson(...)` reparseia o JSON do layout a cada rebuild do `FutureBuilder` | `events_page.dart:178` | Custo desnecessário e recriação da árvore |
| A3 | Cada evento do motor chama `notifyListeners()` imediatamente no log | `event_log.dart:66-72` | Rajadas de eventos (Global Refresh, onInit dos cards) causam N rebuilds do painel |
| A4 | `visibleEntries` e `presentCategories` recalculam listas/sets a cada build | `event_log.dart:55-64` | O(n) por frame; com capacidade 500 é desperdício |
| A5 | `SchemaDataController.updateNodeData` notifica a cada nó atualizado | `overrides_controller.dart:15-22` | Sincronizar carrinho + herói gera 2 rebuilds completos do device |
| A6 | `Image.network` sem cache de decodificação nos cards | componentes antigos | Decodificação em tamanho cheio; flicker/offline |

### 1.2 Funcional

| # | Achado | Impacto |
|---|--------|---------|
| F1 | O layout do device vem do `SchemaRepository` (layout demo: action_card, stock_status, input, counter, product cards) — não é e-commerce | Tela não representa um e-commerce real |
| F2 | O catálogo de eventos referencia IDs do layout antigo (`user_greeting`, `btn_cart`, `dynamic_prod_a`, `demo_input`…) | Ao trocar o layout, vários eventos deixam de fazer efeito |
| F3 | `_handleDeviceAction` só trata `counter` | Ações de carrinho (adicionar/remover) não têm tratamento no host |
| F4 | `three_screens_test` espera textos do layout antigo ("Smartphone Ultra Pro") | Quebra ao trocar o layout |
| F5 | Reset global de overrides apagaria o estado visual do carrinho | Carrinho "sumiria" após limpar overrides |
| F6 | Nenhum asset local; imagens via `picsum.photos` | Tela depende de rede; testes instáveis |

## 2. Plano de ação

1. **Performance**
   - Carregar o layout uma única vez, cachear o `WidgetNode` e indexar a árvore do device no carregamento (nunca em `build`).
   - Coalescer notificações do log em microtask (uma notificação por rajada).
   - Cachear `visibleEntries`/`presentCategories` invalidando por revisão.
   - Adicionar `updateNodes(...)` no `SchemaDataController` (um único `notifyListeners`).
   - Usar `Image.asset` com `cacheWidth` e `errorBuilder` (decodificação no tamanho exibido).
2. **Layout de e-commerce**
   - Layout SDUI próprio da tela de Eventos (`ecommerce_layout.dart`) com herói, lista de produtos, seção do carrinho e catálogo de produtos em JSON.
   - Componentes novos: `store_hero`, `section_title`, `product_card`, `cart_summary`.
   - `CartController` (ChangeNotifier) no host: adicionar, remover, quantidade, desconto, total.
   - Host trata as ações do device (`add_to_cart`, `remove_from_cart`, `increment_qty`, `decrement_qty`, `checkout`, `clear_cart`).
   - Barra fixa de carrinho no rodapé do device (contador + total + finalizar).
3. **Catálogo de eventos**
   - Reescrever entradas para os novos IDs/ações; cada entrada produz efeito visível + log.
4. **Imagens**
   - Como a geração por IA está bloqueada por billing, desenhar ilustrações flat em PNG com Pillow (`tool/generate_product_assets.py`), versionadas em `assets/`.
5. **Validação**
   - `flutter analyze`, `flutter test` (atualizar teste que dependia do layout antigo, criar testes de carrinho e do log).

## 3. Execução

### Entregue

- **Layout de e-commerce** no device: herói da loja (`store_hero`), lista com 6 produtos
  (`product_card`), seções (`section_title`), resumo do carrinho (`cart_summary`) e barra
  fixa de carrinho no rodapé do device. Layout definido em JSON em
  `lib/screens/events/ecommerce_layout.dart` (SDUI de verdade, sem hardcode de árvore).
- **Carrinho funcional**: adicionar produto, incrementar/decrementar quantidade, remover,
  aplicar desconto, limpar e finalizar. Estado em `CartController`
  (`lib/screens/events/ecommerce_cart.dart`), sincronizado ao device por overrides.
- **Catálogo de eventos reescrito** para os novos IDs: overrides (desconto, destaque do
  herói), triggers (por ID, por tipo, global), ações bidirecionais (estoque, nome do
  produto, checkout, limpar) e manipulação direta do carrinho.
- **Performance**:
  - layout parseado/indexado uma única vez (fora de `build`);
  - notificações do log coalescidas em microtask e listas cacheadas;
  - `SchemaDataController.updateNodes(...)` para um único rebuild ao sincronizar carrinho;
  - imagens com `cacheWidth` (decodificação no tamanho exibido) e `errorBuilder`.
- **Responsividade**: componentes ajustados para ~190 px de largura útil; `DeviceFrame`
  ganhou `fillWidth` para o modo compacto (evita device ilegível em telas estreitas).
- **Imagens**: `tool/generate_product_assets.py` (Pillow) gera os 6 produtos + banner em
  `assets/products/` e `assets/banners/` (declarados no `pubspec.yaml`).

### Validação

- `flutter analyze` (example): 0 erros / 0 warnings (só os `info` de deprecação já existentes).
- `flutter test` (example): **73 testes passando**, 1 skip.
- `flutter test` (pacote `schema_sdui`): **8 testes passando**.
- Novos testes: `test/widget/events_ecommerce_test.dart` (adicionar/incrementar/remover,
  checkout, layout compacto) e `test/unit/event_log_cart_test.dart` (coalescência do log,
  filtros e cálculos do carrinho).

### Observações

- A geração de imagem por IA estava indisponível (erro de billing da conta do provedor).
  As imagens foram desenhadas localmente com Pillow e ficam versionadas; o script é
  reproduzível e pode ser trocado por fotos reais depois.
- Fora do escopo: em larguras ~420 px o AppBar do **Editor** (montado no `IndexedStack`)
  estoura horizontalmente. É pré-existente e independente da tela de Eventos.

