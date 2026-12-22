# Vitrine schema_sdui

[![pub package](https://img.shields.io/pub/v/schema_sdui.svg)](https://pub.dev/packages/schema_sdui)
[![Live Demo](https://img.shields.io/badge/Live%20Demo-schema--sdui--demo.web.app-6366F1?style=flat&logo=flutter&logoColor=white)](https://schema-sdui-demo.web.app)

App de demonstração do pacote **[schema_sdui](https://pub.dev/packages/schema_sdui)**. Nos seus projetos: `flutter pub add schema_sdui material_ui`. Neste repo usamos `path: ../` para desenvolvimento.

## Teste online (sem clone)

Abra **[https://schema-sdui-demo.web.app](https://schema-sdui-demo.web.app)** — mesma vitrine deste folder, publicada no Firebase após merge na `main`.

**Roteiro rápido:** **Editor** (monte Coluna + Botão, veja JSON) → **Eventos** (adicione produto, use o catálogo e o **Log**) → **Preview**. Guia completo: [`../docs/06-vitrine-example.md`](../docs/06-vitrine-example.md).

Demonstração **Server-Driven UI**: interface por schema JSON e componentes registrados em runtime. Três abas:

- **Editor** — arrastar-e-soltar (ou `+`), inspector, JSON ao vivo.
- **Eventos** — catálogo testável, loja Flux Store, log do motor.
- **Preview** — device + JSON do Editor.

![GIF desktop — navegação entre Editor, Eventos e Preview na vitrine web](../docs/images/navegacao.gif)

> Capturas e GIFs ficam em [`../docs/images/`](../docs/images/) (pasta canônica). Esta pasta legada: [`docs/images/README.md`](docs/images/README.md).

## Rodando localmente

Requisitos: Flutter `>= 3.47.0`, Dart `^3.13.0`.

```bash
flutter pub get
flutter run -d chrome
```

Build igual ao da live demo:

```bash
flutter build web --release --pwa-strategy=none
python -m http.server 8125 --directory build/web
```

O app também roda em **Android/iOS** com `flutter run`; a demo pública e as screenshots documentadas são **Flutter Web** responsivo.

## Telas

### Editor

Paleta · device · inspector. Em telas estreitas, paleta/inspector em botões flutuantes.

![Editor desktop](../docs/images/editor-desktop-light.png)

![Editor mobile](../docs/images/editor-mobile-light.png)

### Eventos

Catálogo com nome amigável e **codeName**; loja com carrinho; log ao vivo.

![Eventos desktop claro](../docs/images/events-desktop-light.png)

![Eventos desktop escuro](../docs/images/events-desktop-dark.png)

![Eventos mobile claro](../docs/images/events-light-mobile.png)

![Eventos mobile escuro](../docs/images/events-dark-mobile.png)

### Preview

![Preview desktop](../docs/images/preview-desktop-light.png)

## Estrutura

```
example/
├── lib/
│   ├── main.dart, app.dart, app_strings.dart
│   ├── shell/
│   ├── screens/events/, screens/preview/
│   ├── src/editor/, drag_and_drop/
│   ├── components/
│   ├── theme/, state/, support/, widgets/
├── assets/
├── test/
└── web/
```

## Design System

[`trama_ui`](https://pub.dev/packages/trama_ui) + `material_ui`; tokens em `lib/theme/app_tokens.dart`.

## Testes

```bash
flutter test
flutter test test/integration/build_web_release_audit_test.dart
```

## Assets da loja

```bash
python tool/generate_product_assets.py
```

(Requer Pillow.)

## Hosting

| Ambiente | Como |
|---|---|
| **Produção** | CI `Deploy to Firebase Hosting on merge` → [schema-sdui-demo.web.app](https://schema-sdui-demo.web.app) |
| **Manual** | `flutter build web --release --pwa-strategy=none` + `firebase deploy --only hosting` (raiz ou `example/`) |

Secret: `FIREBASE_SERVICE_ACCOUNT_SCHEMA_SDUI_DEMO`.

Documentação do motor: [`../README.md`](../README.md) · [`../docs/`](../docs/README.md).