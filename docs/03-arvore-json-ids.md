# 03 — Árvore JSON, IDs e chaves

## Formato de um nó

```json
{
  "id": "cart_summary",
  "type": "cart_summary",
  "properties": { "shipping": 0.0 },
  "children": []
}
```

| Campo | Uso |
|---|---|
| `id` | `dispatchDataById`, `dispatchAction`, `dataOverrides`, cache |
| `type` | Lookup em `SchemaManager` |
| `properties` | Valores editáveis / vindos do backend |
| `children` | Subárvore (pai com `acceptsChildren: true`) |
| `parentId` | Opcional; editor mantém para DnD |

Exemplo real da loja: [`example/lib/screens/events/ecommerce_layout.dart`](../example/lib/screens/events/ecommerce_layout.dart).

## Regras de `type`

- **snake_case**, estável entre versões do app.  
- O backend só deve enviar tipos **já registrados** no cliente.  
- Tipo ausente: em **debug** aparece aviso âmbar; em **release** o nó não ocupa espaço (ver [`referencia-api.md`](referencia-api.md)).

## Regras de `id`

- **Único** em toda a árvore.  
- Layouts de produção: IDs **semânticos** (`product_headphones`, `store_hero`).  
- Editor visual: **UUID v4** ao inserir ([`schema_editor_state.dart`](../example/lib/src/editor/schema_editor_state.dart)).  
- Listas: padrão `product_${productId}`.

## Chaves em `properties`

- Chave = `PropertyMeta.key` (inspector da vitrine).  
- Label amigável só na UI do editor.  
- No builder, prefira helper que mescle `properties` + `data` (ex.: `_props` em `ecommerce_store_components.dart`).

## Anti-padrões

| Evitar | Motivo |
|---|---|
| Mesmo `id` em dois nós | Push/ações no nó errado |
| `id` == `type` com várias instâncias | Não dá para mirar uma instância |
| Mutar `node.properties` em runtime | Use push ou overrides |

Próximo: [04 — Eventos e estado](04-eventos-e-estado.md).