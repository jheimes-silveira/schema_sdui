# Catálogo de componentes (vitrine `example/`)

Fonte: [`custom_app_schema.dart`](../example/lib/components/custom_app_schema.dart).

## Paleta do Editor

| `type` | Nome (paleta) | Arquivo |
|---|---|---|
| `demo_container` | Container | `demo_simple_components.dart` |
| `demo_button` | Botão | idem |
| `demo_input` | Input | idem |
| `demo_tile` | Tile | idem |
| `demo_column` | Coluna | idem |
| `demo_row` | Linha | idem |

Teste na [live demo](https://schema-sdui-demo.web.app) → aba **Editor**.

## Loja (aba Eventos)

| `type` | Onde | Arquivo |
|---|---|---|
| `business_column` | Raiz / seções | `business_column_component.dart` |
| `store_hero` | Banner | `ecommerce_store_components.dart` |
| `section_title` | Títulos | idem |
| `product_card` | Produtos | idem |
| `cart_summary` | Carrinho | idem |

Layout JSON: [`ecommerce_layout.dart`](../example/lib/screens/events/ecommerce_layout.dart).

IDs estáveis úteis:

| `id` | `type` |
|---|---|
| `store_hero` | `store_hero` |
| `product_headphones` | `product_card` |
| `product_camera` | `product_card` |
| `cart_summary` | `cart_summary` |

## Registrados, fora da paleta / loja atual

| `type` | Uso | Arquivo |
|---|---|---|
| `action_card` | Cards com ações | `action_card_component.dart` |
| `loading_button` | Botão com loading | `loading_button_component.dart` |
| `info_list` | Lista informativa | `info_list_component.dart` |
| `stock_status` | `onInit` + push | `stock_status_component.dart` |
| `dynamic_product_card` | Card dinâmico | `dynamic_product_card_component.dart` |
| `input` | Input de negócio | `input_component.dart` |
| `counter` | Contador + emit | `counter_component.dart` |

Vários aparecem no layout simulado de [`SchemaRepository`](../lib/src/repository/schema_repository.dart) — integre numa tela de sample ou amplie a paleta do Editor conforme o roadmap.