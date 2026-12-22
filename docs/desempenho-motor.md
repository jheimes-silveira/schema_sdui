# Desempenho do motor SDUI

Guia rápido para integradores. Auditoria completa no workspace: [`docs/audits/.../auditoria-schema-sdui-desempenho.md`](../../docs/audits/feature/document/v1/auditoria-schema-sdui-desempenho.md).

## Contrato recomendado (PERF-LIB-03)

| Prefira | Evite em árvores grandes (~100+ nós) |
|---|---|
| `SchemaComponentController.dispatchDataById` | `dispatchUpdate(SchemaUpdateEvent.all())` |
| `dispatchUpdate(SchemaUpdateEvent.byId(...))` | `dispatchUpdate(SchemaUpdateEvent.byType(...))` em massa |
| Overrides pontuais em `SchemaWidget(dataOverrides: …)` | Rajadas de `dispatchAction` concorrentes sem limite |
| Atualizar só o JSON/nós que mudaram no host | Reparse + rebuild da árvore inteira a cada tick |

Atualizações **globais** (`dispatchUpdate.all`) ainda percorrem todos os nós montados — use só em stress/demos. O catálogo da vitrine marca **Global Refresh** como *stress test*. Telemetria pública pode ser desligada com `SchemaEngineConfig.emitPublicEvents = false`.

## Vitrine `example/`

- **Preview:** schema parseado uma vez no `editorSchemaProvider` ao sair do debounce do editor; painel JSON usa cache de string formatada (`JsonSchemaView`).
- **Eventos:** layout indexado em `initState`; imagens de produto com `cacheWidth`; herói da loja com decodificação limitada à largura exibida.
- **Editor:** rebuild granular (estrutura vs propriedades vs seleção).

## Implementado no motor (22/12/2026)

- **Hub de roteamento** para `dispatchUpdate`, `dispatchDataByType` e `dispatchAction` por id/tipo (sem broadcast O(N) por listener em updates).
- **`dispatchAction`**: pendências em mapa `requestId → Completer` (PERF-LIB-02).
- **`SchemaActionScope`** apenas na raiz da árvore `SchemaWidget` (filhos reutilizam o ancestral).
- **Editor**: cache do probe de layout em `editor_drop_acceptance.dart` (PERF-EX-02, chave por `structureRevision`).

Benchmark leve: `test/dispatch_routing_test.dart` (inclui N=200, `byId` e stress `all`).

### Gate no CI

Workflow `.github/workflows/test.yml` roda testes `PERF-GATE` com limites via ambiente:

| Variável | Default local | CI (ubuntu) |
|---|---|---|
| `SDUI_PERF_BYID_MS` | 200 | 220 |
| `SDUI_PERF_ALL_MS` | 2000 | 4000 |

Local: `flutter test --plain-name PERF-GATE`

## Vitrine `example/` — shell

- Abas **Eventos** e **Preview** só montam quando ativas; **Editor** permanece na árvore (`showcase_shell.dart`).
- `main.dart` define `SchemaEngineConfig.emitPublicEvents = true` para o log da demo.