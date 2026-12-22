# Changelog

## Unreleased

## 0.3.1 - 2026-12-22

- README no pub.dev: links da documentação e GIF da demo apontam para URLs absolutas no GitHub (`docs/` não entra no tarball).

## 0.3.0 - 2026-12-22

- Motor: roteamento direto de updates/push por tipo/ações por id; `dispatchAction` com completadores por `requestId`; `SchemaActionScope` só na raiz; teste `dispatch_routing_test.dart`.
- Mídia `docs/images/` recapturada na **live demo** (`regenerate_docs_media_live.ps1`); removidas cópias legadas em `example/docs/images/`.
- PERF-GATE no CI (`SDUI_PERF_BYID_MS` / `SDUI_PERF_ALL_MS`); `demo.gif` com faixa *Demo: schema-sdui-demo.web.app* no frame 1 (`build_demo_gif.py`).
- CI `test.yml` (pacote + vitrine shell/responsive); fix overflow menu lateral 400–600 px (`MenuLateralOneHeader`).
- Vitrine: shell monta Editor + aba ativa; `SchemaEngineConfig` na demo; benchmark N=200 nos testes.
- Vitrine: cache do probe de drop no editor (PERF-EX-02).
- Ferramentas de documentação: `tool/requirements.txt`, `tool/README.md`, `tool/regenerate_docs_media.ps1`.
- Guia [docs/desempenho-motor.md](docs/desempenho-motor.md); Preview com parse único no `editorSchemaProvider`; cache JSON em `JsonSchemaView`; `cacheWidth` no herói da loja; catálogo *Global Refresh (stress)*.
- Mídia da documentação recapturada da vitrine **Flutter Web** (`tool/capture_docs_media.py`): PNGs e GIFs em `docs/images/`.
- Documentação alinhada ao pacote no [pub.dev](https://pub.dev/packages/schema_sdui) (instalação, badges, guias).
- Documentação: capítulos `docs/01`–`06`, referência API/componentes, README com live demo e quick start; mídia unificada em `docs/images/`.
- `SchemaWidget`: placeholder em debug para `type` não registrado; release mantém `SizedBox.shrink()`.
- Vitrine: removido banner de migração no shell; documentação sem referências a pacotes legados.

## 0.2.0+2

- App **vitrine** completo em `example/` dependendo de `package:schema_sdui`.
- Testes de integração, auditoria de release com `flutter build web --release`, Firebase Hosting e hygiene CT-036/037.

## 0.2.0+1

- Metadados de publicação: README, LICENSE e suíte `test/` do motor.
- Sem alterações de API em relação a 0.2.0.

## 0.2.0

- Pacote `schema_sdui` com motor SDUI em `lib/`.
- Bump de SDK Dart para `^3.13.0` e Flutter `>=3.47.0`.
- Base Material migrada para `material_ui`; bridge no app host.
- Vitrine SDUI no app `example/` com editor responsivo e telas de demonstração.