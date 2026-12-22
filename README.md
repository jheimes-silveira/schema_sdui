# schema_sdui

[![pub package](https://img.shields.io/pub/v/schema_sdui.svg)](https://pub.dev/packages/schema_sdui)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Live Demo](https://img.shields.io/badge/Live%20Demo-Try%20now-6366F1?style=flat&logo=flutter&logoColor=white)](https://schema-sdui-demo.web.app)

Pacote no pub.dev: **[pub.dev/packages/schema_sdui](https://pub.dev/packages/schema_sdui)**

Biblioteca Flutter de **Server-Driven UI (SDUI)**: telas descritas em **JSON** (`WidgetNode`), renderizadas com componentes registrados em tempo de execução, estado **push-based** e comunicação por **eventos e ações**.

## Live demo — teste sem instalar Flutter

**[https://schema-sdui-demo.web.app](https://schema-sdui-demo.web.app)**

Vitrine publicada no Firebase (build do `example/`). Três abas: **Editor** (montar UI + JSON), **Eventos** (loja Flux Store, catálogo de APIs do motor, log ao vivo), **Preview** (device + JSON).

**Roteiro rápido (~10 min):** Editor → adicione Coluna/Botão e veja o JSON → Eventos → `+` em um produto → catálogo **Desconto 20%** e **Get Stock (Fone)** → confira o **Log** → Preview. Detalhes em [vitrine e live demo](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/06-vitrine-example.md) e no [tutorial §0](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/tutorial.md#0-teste-online-roteiro-de-10-minutos).

> A demo é **Flutter Web** responsivo (mobile/desktop no navegador). Builds Android/iOS usam o mesmo motor; capturas e hosting público focam na web.

![GIF desktop (Flutter Web): paleta, inspector, Eventos e Preview](https://raw.githubusercontent.com/jheimes-silveira/schema_sdui/main/docs/images/demo.gif)

## O que está no pacote e o que não está

| Incluído em `package:schema_sdui` | Fora do pacote (vitrine / demo) |
|---|---|
| `WidgetNode`, `SchemaWidget`, `ComponentDefinition` | Editor visual drag-and-drop |
| `SchemaComponentController` (push, update, ações) | App `example/` e **[live demo](https://schema-sdui-demo.web.app)** |
| `SchemaActionScope`, eventos, `ActionHandler` opcional | `trama_ui`, Riverpod (só no example) |

Versão **[0.3.1](https://pub.dev/packages/schema_sdui/versions/0.3.1)** · Flutter `>=3.47.0` · Dart `^3.13.0`.

## Instalação

No seu app Flutter:

```bash
flutter pub add schema_sdui material_ui
```

Ou em `pubspec.yaml`:

```yaml
dependencies:
  schema_sdui: ^0.3.0
  material_ui: ^1.14.0   # base Material no app host
```

Documentação da API no pub.dev: aba **Documentation** em [pub.dev/packages/schema_sdui](https://pub.dev/packages/schema_sdui). Guias longos no GitHub: [índice `docs/`](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/README.md).

**Contribuidores** do monorepo continuam usando `path: ../` no `example/`, como no fluxo de desenvolvimento local. Novas versões: [publicação no pub.dev](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/publicacao-pubdev.md).

## Início rápido

1. Implemente um `Schema` e registre componentes (`ComponentDefinition`).
2. Carregue o schema antes de `runApp`.
3. Renderize a árvore com `SchemaWidget`.

```dart
import 'package:schema_sdui/schema_sdui.dart';

class AppSchema implements Schema {
  @override
  void components(SchemaManager manager) {
    manager.registerComponent(HelloTextComponent());
  }
}

void main() {
  Schemas.load(AppSchema());
  runApp(const MyApp());
}
```

Componente mínimo, JSON e `MaterialApp` completos: **[primeiro componente](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/02-primeiro-componente.md)**. Referência da vitrine: [`custom_app_schema.dart`](https://github.com/jheimes-silveira/schema_sdui/blob/main/example/lib/components/custom_app_schema.dart).

## Documentação

| Documento | Conteúdo |
|---|---|
| [**Tutorial completo**](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/tutorial.md) | Guia longo, screenshots, testes, problemas comuns |
| [01 — Conceitos SDUI](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/01-conceitos-sdui.md) | Problema, fluxo, glossário |
| [02 — Primeiro componente](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/02-primeiro-componente.md) | Passo a passo + código executável |
| [03 — Árvore, IDs e chaves](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/03-arvore-json-ids.md) | `type`, `id`, `properties` |
| [04 — Eventos e estado](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/04-eventos-e-estado.md) | Push, overrides, `emit`, `dispatchAction` |
| [05 — Integração backend](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/05-integracao-backend.md) | `SchemaRepository`, contrato JSON |
| [06 — Vitrine e live demo](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/06-vitrine-example.md) | `example/`, Firebase, roteiro online |
| [Referência da API](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/referencia-api.md) | Exports e mecanismos |
| [Desempenho do motor](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/desempenho-motor.md) | Contrato de updates e stress tests |
| [Catálogo de componentes (demo)](https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/referencia-componentes.md) | Todos os `type` do example |
| [README da vitrine](https://github.com/jheimes-silveira/schema_sdui/blob/main/example/README.md) | Rodar local, estrutura, testes |

[`CHANGELOG.md`](CHANGELOG.md) · [`LICENSE`](LICENSE) (MIT)

## Vitrine local (`example/`)

Paridade com a live demo após `flutter build web --release`:

```bash
cd example
flutter pub get
flutter build web --release
python -m http.server 8125 --directory build/web
```

CI na branch `main` publica em [schema-sdui-demo.web.app](https://schema-sdui-demo.web.app) ([workflow Firebase](https://github.com/jheimes-silveira/schema_sdui/blob/main/.github/workflows/firebase-hosting-merge.yml)).

---

Desenvolvido por **Jheime Silveira** — [github.com/jheimes-silveira](https://github.com/jheimes-silveira)