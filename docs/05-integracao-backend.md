# 05 — Integração com backend

O motor não impõe transporte: qualquer fonte que produza `Map<String, dynamic>` compatível com `WidgetNode.fromJson` serve.

## Fluxo típico

1. App inicia → `Schemas.load` registra componentes.  
2. App busca JSON (REST, GraphQL, cache).  
3. `WidgetNode root = WidgetNode.fromJson(response)`.  
4. `SchemaWidget(node: root, dataOverrides: sessionState, onAction: _handleAction)`.  
5. Host atualiza carrinho/sessão via `dataOverrides` ou `dispatchDataById` sem mudar a árvore.

## Exemplo no repositório: `SchemaRepository`

[`lib/src/repository/schema_repository.dart`](../lib/src/repository/schema_repository.dart) simula:

- `getRemoteLayout()` — árvore com `business_column`, `action_card`, `stock_status`, etc.  
- `getPropertiesForNode(String id)` — propriedades por nó (como um BFF separado).

Use como modelo de **dois endpoints** (estrutura + detalhe) ou de um único payload monolítico.

## Contrato sugerido para API

**GET /v1/screens/{screenId}**

```json
{
  "id": "store_root",
  "type": "business_column",
  "properties": { "spacing": 14 },
  "children": [
    {
      "id": "cart_summary",
      "type": "cart_summary",
      "properties": { "shipping": 0 },
      "children": []
    }
  ]
}
```

Regras:

- Todo `type` deve existir no app (versão mínima do cliente).  
- IDs estáveis para push/ações (`dispatchAction('cart_summary', 'checkout')`).  
- Estado volátil (carrinho, usuário) pode ficar só no host via `dataOverrides`, não no JSON de layout.

## Versionamento

- Novos **tipos** exigem atualização do app (registro de componente).  
- Novos **nós** de tipos já conhecidos podem vir só do backend.  
- Documente no backend a lista de `type` suportados por `appVersion` (ver [`referencia-componentes.md`](referencia-componentes.md)).

## Validação

- Testes: `WidgetNode.fromJson` round-trip ([`schema_sdui_test.dart`](../test/schema_sdui_test.dart)).  
- Na vitrine: aba Preview exporta o JSON gerado no Editor.

Próximo: [06 — Vitrine e live demo](06-vitrine-example.md).