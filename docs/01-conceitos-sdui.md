# 01 — Conceitos SDUI

## O problema

Mudanças de layout em apps nativos costumam exigir **novo build** e **publicação nas lojas**. Com **Server-Driven UI (SDUI)**, o servidor (ou um JSON estático) envia uma **árvore de nós**; o app só precisa conhecer os **tipos de componente** registrados e renderizá-los.

## O que o schema_sdui faz

| Papel | Classe / API |
|---|---|
| Contrato de dados | `WidgetNode` (`id`, `type`, `properties`, `children`) |
| Catálogo de UI | `Schemas.load` + `ComponentDefinition` |
| Renderização | `SchemaWidget` (recursivo) |
| Estado por nó | `SchemaComponentController` |
| Componente → app | `SchemaActionScope.emit` + `onAction` |
| App → componente | `dispatchDataById`, `dataOverrides`, `dispatchAction` |

## Glossário

| Termo | Significado |
|---|---|
| **type** | Identificador do componente no registro (`product_card`) |
| **id** | Identificador da **instância** na árvore (`cart_summary`) |
| **properties** | Config no JSON do nó |
| **data / effectiveData** | Estado dinâmico (push, override, `onInit`) |
| **action** | String de evento (`add_to_cart`, `checkout`) |

## Aprenda na prática

1. **[Live demo](https://schema-sdui-demo.web.app)** — vitrine completa no navegador.  
2. [`06-vitrine-example.md`](06-vitrine-example.md) — roteiro e paridade com `example/`.  
3. [`02-primeiro-componente.md`](02-primeiro-componente.md) — código mínimo no seu app.

## Motor vs vitrine

- **Motor:** `lib/` — pacote [`schema_sdui` no pub.dev](https://pub.dev/packages/schema_sdui).  
- **Vitrine:** `example/` no Git + [live demo](https://schema-sdui-demo.web.app) — editor, loja e log; não faz parte do tarball do pub, mas documenta o uso do motor.

Próximo: [02 — Primeiro componente](02-primeiro-componente.md).