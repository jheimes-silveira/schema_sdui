# Referência da API pública

Pacote: [pub.dev/packages/schema_sdui](https://pub.dev/packages/schema_sdui) · documentação gerada: [pub.dev/documentation/schema_sdui](https://pub.dev/documentation/schema_sdui/latest/).

Exportada por [`lib/schema_sdui.dart`](../lib/schema_sdui.dart).

## Modelos

| Tipo | Descrição |
|---|---|
| `WidgetNode` | Árvore: `id`, `type`, `properties`, `children`, `fromJson` / `toJson` |
| `SchemaConfig` | Metadados de schema (editor) |

## Registro

| Tipo | Descrição |
|---|---|
| `Schema` | `void components(SchemaManager)` |
| `SchemaManager` | `registerComponent`, `getDefinition`, `getAllDefinitions` |
| `Schemas` | `Schemas.load(schema)`, `Schemas.manager` |

## Renderização

| Tipo | Descrição |
|---|---|
| `SchemaWidget` | `node`, `dataOverrides?`, `onAction?` |
| `ComponentDefinition` | Contrato do componente + ciclo de vida |
| `PropertyMeta` / `PropertyType` | Inspector / validação |

## Estado e eventos (`SchemaComponentController`)

| Método / getter | Função |
|---|---|
| `dispatchUpdate` | Refresh por id, type ou global |
| `dispatchDataById` / `dispatchDataByType` | Push de dados |
| `updateExternalState` | Observação sem rebuild |
| `onObserveDataById` / `onObserveDataByType` | Escutar observações |
| `dispatchAction<T>` | Ação com resposta (timeout 10 s) |
| `events` | Stream `SchemaEventRecord` |
| `clearStateCacheFor` | Limpar cache por ids |
| `SchemaEngineConfig.emitPublicEvents` | `false` em produção desliga telemetria do stream público |

## Comunicação

| Tipo | Descrição |
|---|---|
| `SchemaActionScope.of(context).emit` | Componente → host |
| `SchemaUpdateEvent`, `SchemaActionEvent`, … | Tipos em `schema_events.dart` |
| `ActionHandler.execute` | Ações JSON genéricas (opcional) |

## Tipo não registrado

Se `node.type` não estiver no `SchemaManager`:

- **Debug:** placeholder âmbar com `type` e `id`.  
- **Release:** `SizedBox.shrink()` (nó invisível).

Registre o componente ou trate o JSON no host antes de renderizar.

## Repositório de exemplo

`SchemaRepository` — layout remoto simulado ([`schema_repository.dart`](../lib/src/repository/schema_repository.dart)).