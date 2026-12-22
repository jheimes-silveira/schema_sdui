# schema_sdui

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Live Demo](https://img.shields.io/badge/Live%20Demo-Try%20now-6366F1?style=flat&logo=flutter&logoColor=white)](https://schema-sdui-demo.web.app)

**schema_sdui** é o motor **Server-Driven UI (SDUI)** e editor visual para Flutter — sucessor do pacote [`schema_build`](https://pub.dev/packages/schema_build). Layouts e telas podem ser entregues via JSON, com estado reativo *push-based* e registro extensível de componentes.

> **Quer ver antes de clonar?** Abra a **[vitrine interativa](https://schema-sdui-demo.web.app)** no navegador (Editor, Eventos e Preview).

> Versão atual do pacote: `0.2.0+2`. Requer Flutter `>=3.47.0` e Dart `^3.13.0`. Ainda não publicado no pub.dev — use dependência local (`path:`).

![GIF da vitrine schema_sdui: paleta do editor, inserção de componente, inspector, aba Eventos, tema escuro e Preview](docs/images/demo.gif)

## Documentação

- **[Tutorial completo (`docs/tutorial.md`)](docs/tutorial.md)** — o que é, screenshots reais (claro/escuro, mobile/desktop), GIF de demonstração, tecnologias, como rodar a vitrine no navegador, estrutura, destaques do código, testes, problemas comuns e licença.
- **[README da vitrine (`example/README.md`)](example/README.md)** — telas do app de demonstração e design system.
- [`CHANGELOG.md`](CHANGELOG.md) e [`LICENSE`](LICENSE) (MIT).

## Vitrine web (`example/`)

O app de demonstração fica neste repositório em **`example/`** (três abas: Editor, Eventos e Preview). A versão pública é publicada no **Firebase Hosting** a cada merge na `main` (workflows em `.github/workflows/firebase-hosting-*.yml`).

Local:

```bash
cd example
flutter pub get
flutter build web --release
python -m http.server 8125 --directory build/web
# abra http://localhost:8125
```

Deploy manual (requer [Firebase CLI](https://firebase.google.com/docs/cli) e projeto `schema-sdui-demo`):

```bash
cd example && flutter build web --release --pwa-strategy=none
cd .. && firebase deploy --only hosting
```

`flutter run -d chrome` também funciona para desenvolvimento (documentado em [`example/README.md`](example/README.md)).

## Início rápido

```dart
import 'package:schema_sdui/schema_sdui.dart';

void main() {
  Schemas.load(MyAppSchema());
  runApp(const MyApp());
}
```

Registre `ComponentDefinition`s, monte um `WidgetNode` a partir do JSON do backend e renderize com `SchemaWidget`. Detalhes em [`docs/tutorial.md`](docs/tutorial.md).

## Migração desde `schema_build`

| Antes | Depois |
| --- | --- |
| `package:schema_build/schema_build.dart` | `package:schema_sdui/schema_sdui.dart` |
| `flutter/material.dart` (no pacote) | `material_ui` + bridge no app host |

Consulte o [CHANGELOG](CHANGELOG.md) e o aviso no README do pacote legado.

---

Desenvolvido por **Jheime Silveira** — [github.com/jheimes-silveira](https://github.com/jheimes-silveira)
