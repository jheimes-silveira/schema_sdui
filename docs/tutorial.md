# Tutorial — schema_sdui

![Banner do schema_sdui com nome do projeto, frase de valor e um mock de celular renderizando um layout SDUI](images/banner.svg)

[![pub package](https://img.shields.io/pub/v/schema_sdui.svg)](https://pub.dev/packages/schema_sdui)
[![Flutter >= 3.47.0](https://img.shields.io/badge/Flutter-%3E%3D3.47.0-02569B)](https://docs.flutter.dev/platform-integration/web/building)
[![Dart ^3.13.0](https://img.shields.io/badge/Dart-%5E3.13.0-0175C2)](https://dart.dev/tools/analysis)
[![Design System trama_ui](https://img.shields.io/badge/Design%20System-trama__ui-4C1D95)](https://pub.dev/packages/trama_ui)
[![Licença MIT](https://img.shields.io/badge/Licen%C3%A7a-MIT-yellow)](https://opensource.org/license/MIT)

**[schema_sdui](https://pub.dev/packages/schema_sdui)** é o motor **Server-Driven UI (SDUI)** e **editor visual** para Flutter, publicado no **pub.dev** (versão atual `0.2.0+2`). O pacote expõe o motor em `lib/`; a vitrine interativa fica no app `example/` do repositório e na [live demo](https://schema-sdui-demo.web.app).

> **Nota de verificação:** GIFs (`demo.gif`, `navegacao.gif`) são **Flutter Web desktop** (viewport **1440×900**, exportados a **720 px** de largura) — não há demonstração mobile nos GIFs. PNGs `*-mobile.png` cobrem o layout estreito separadamente. Regenerar: build web + `capture_docs_media.py` (`tool/README.md`). O `demo.gif` inclui faixa **Demo: schema-sdui-demo.web.app** no frame 1.

## Sumário

| | |
|---|---|
| **Teste agora** | **[Live demo](https://schema-sdui-demo.web.app)** · [§0 Roteiro 10 min](#0-teste-online-roteiro-de-10-minutos) |
| Capítulos curtos | [01 Conceitos](01-conceitos-sdui.md) · [02 Componente](02-primeiro-componente.md) · [03 JSON/IDs](03-arvore-json-ids.md) · [04 Eventos](04-eventos-e-estado.md) · [05 Backend](05-integracao-backend.md) · [06 Vitrine](06-vitrine-example.md) |
| Referência | [API](referencia-api.md) · [Componentes demo](referencia-componentes.md) |
| Índice | [docs/README.md](README.md) |

---

## 0. Teste online (roteiro de 10 minutos)

**URL:** [https://schema-sdui-demo.web.app](https://schema-sdui-demo.web.app) — vitrine `example/` no Firebase, sem instalar Flutter.

1. **Editor (~3 min)** — Paleta → **Coluna** + **Botão** + **Input** → selecione a coluna → ajuste propriedades → alterne inspector para **JSON**.  
2. **Eventos (~5 min)** — **+** em um produto → catálogo **Desconto 20%** → **Get Stock (Fone)** → **Update Carrinho (ID)** → acompanhe o **Log**.  
3. **Preview (~2 min)** — Device + JSON exportado do Editor.

Redimensione a janela (430px mobile / 1440px desktop). Detalhes de deploy e paridade local: [06-vitrine-example.md](06-vitrine-example.md).

---

## 1. O que é e para quem

**Problema que resolve:** em muitos apps, cada mudança de layout exige um novo build e um novo ciclo de publicação nas lojas. Com Server-Driven UI, o backend entrega uma **árvore de nós em JSON** (`WidgetNode`) e o app apenas renderiza essa árvore com os componentes que já conhece.

**O que schema_sdui entrega:**

- um **registro global de componentes** (`Schemas.load` + `ComponentDefinition`), onde cada tipo tem `type`, `name`, `description`, `builder` e metadados de propriedades (`PropertyMeta`);
- um **renderizador recursivo** (`SchemaWidget`) que transforma um `WidgetNode` em widgets Flutter;
- um **estado reativo push-based** em `SchemaComponentController` (`dispatchUpdate`, `dispatchDataById`, `dispatchDataByType`, `updateExternalState`, `dispatchAction` e um stream público de eventos);
- um **editor visual** na vitrine (`example/`) para montar a tela, editar propriedades, ver o JSON gerado e testar eventos.

**Público-alvo:** desenvolvedores Flutter que querem entender como o motor funciona, como registrar um componente e como usar a vitrine para experimentar antes de integrar o pacote num app real.

**Primeiro passo sugerido:** [live demo](https://schema-sdui-demo.web.app) e [§0](#0-teste-online-roteiro-de-10-minutos).

---

## 2. Demonstração visual

O GIF abaixo mostra um fluxo da vitrine em **Flutter Web desktop** (`1440×900`): editor com paleta e inspector laterais, inserção de botão, abas **Eventos** (claro e escuro) e **Preview**. Screenshots mobile ficam nas tabelas abaixo — não nos GIFs.

![GIF desktop da vitrine web: editor com paleta e inspector, Eventos claro/escuro e Preview](images/demo.gif)

> GIFs e PNGs canônicos: `tool/capture_docs_media.py` sobre `example/build/web` (ver nota no topo do tutorial).

### Mobile (`430×932`)

| Tema claro | Tema escuro |
|---|---|
| ![Editor no mobile, tema claro, com a coluna, o botão Confirmar, o input E-mail e o tile Item no device](images/home-light-mobile.png) | ![Editor no mobile, tema escuro, com os mesmos componentes em paleta escura](images/home-dark-mobile.png) |
| ![Aba Eventos no mobile, tema claro, com a loja Flux Store acima e as abas Catálogo e Log abaixo](images/events-light-mobile.png) | ![Aba Eventos no mobile, tema escuro, com a loja Flux Store e o catálogo de eventos abaixo](images/events-dark-mobile.png) |
| ![Inspector aberto no mobile, tema claro, editando a propriedade Título do agrupador e Espaçamento da Coluna](images/inspector-light-mobile.png) | ![Diálogo de detalhes do evento Desconto 20% no tema escuro, com as seções O que faz no projeto, Como usar e Onde está](images/dialog-dark-mobile.png) |
| — | ![Paleta de componentes aberta no tema escuro com Botão, Coluna, Container, Input, Linha e Tile](images/editor-palette-dark-mobile.png) |

### Desktop (`1440×900`)

| Tela | Alt text |
|---|---|
| ![Editor no desktop, tema claro, com paleta à esquerda, device no centro e inspector à direita](images/editor-desktop-light.png) | Editor com os três painéis lado a lado, tema claro. |
| ![Editor no desktop, tema escuro, com paleta, device e inspector em superfícies escuras](images/editor-desktop-dark.png) | O mesmo editor no tema escuro. |
| ![Editor no desktop com a coluna selecionada e o inspector preenchido com título e controle de espaçamento](images/inspector-desktop-light.png) | Coluna selecionada no canvas; o inspector mostra as propriedades. |
| ![Aba Eventos no desktop com três painéis redimensionáveis: catálogo de eventos, device da loja Flux Store e log de eventos](images/events-desktop-light.png) | Eventos com catálogo, device e log em três painéis. |
| ![Aba Preview no desktop com o device renderizado à esquerda e o JSON gerado pelo Editor à direita](images/preview-desktop-light.png) | Preview com device e JSON lado a lado. |

---

## 3. O que você aprende

| Conceito | Por que importa |
|---|---|
| `WidgetNode` (árvore JSON) | É o contrato de dados entre backend e app: `id`, `type`, `properties`, `children`. |
| `ComponentDefinition` | Define um tipo de componente registrável; `propertySchema` informa ao editor qual controle usar. |
| `Schemas` / `SchemaManager` | Registro global consultado em tempo de renderização (`Schemas.manager.getDefinition(type)`). |
| `SchemaWidget` | Renderiza a árvore recursivamente e injeta o `SchemaActionScope` para escutar ações. |
| `SchemaComponentController` | Gerencia ciclo de vida (`onInit`, `onDispose`), dados empurrados (`dispatchDataById`) e overrides (`dataOverrides`). |
| `PropertyMeta` | Tipa (`string`, `number`, `boolean`, `choice`) e valida propriedades editáveis no inspector. |
| Editor visual (`example/`) | Permite experimentar o motor sem escrever JSON à mão e exportar o schema gerado. |

---

## 4. Funcionalidades

A vitrine tem **três abas** (confirmadas por código em `example/lib/shell/shell_destination.dart` e pela navegação no navegador):

1. **Editor**
   - Paleta de componentes da demo: **Botão**, **Coluna**, **Container**, **Input**, **Linha** e **Tile**.
   - Inserção por arrastar-e-soltar (desktop) ou pelo botão **`+`** de cada item da paleta.
   - Seleção de um nó no device; o toggle do inspector alterna entre **Componente** (formulário de propriedades) e **JSON**.
   - Edição de propriedades tipadas (ex.: **Título do agrupador** e slider **Espaçamento** de 4 a 24 px na Coluna) e ações **Subir**, **Descer**, **Remover do device**.
   - Em telas estreitas a paleta e o inspector abrem como dois botões flutuantes sobre o device; em desktop ficam como painéis laterais.
2. **Eventos**
   - Catálogo de eventos testáveis dividido em **Overrides (estado global)**, **Triggers (eventos granulares)** e **Comunicação bidirecional (ações)**; cada item mostra o nome amigável e o nome real usado no código.
   - O botão de informação abre um diálogo com **O que faz no projeto**, **Como usar** e **Onde está** (arquivo e linha).
   - Device com a loja de demonstração **Flux Store**: 6 produtos, carrinho e botão **Finalizar**.
   - **Log de eventos** ao vivo, registrando ações, pushes, updates, respostas e observações emitidos pelo motor.
   - No desktop, três painéis redimensionáveis; em mobile, o device fica em cima e **Catálogo** / **Log** viram abas.
3. **Preview**
   - Mostra o **device** e o **JSON gerado pelo Editor** lado a lado (no desktop) ou empilhados (no mobile).
   - Exibe contagem de nós (ex.: `Device: 5 nó(s) raiz · 5 nó(s) no total`).

Além da vitrine, o pacote expõe (em `lib/schema_sdui.dart`): `SchemaConfig`, `WidgetNode`, `ComponentDefinition`/`PropertyMeta`, `Schema`, `SchemaManager`/`Schemas`, `SchemaWidget`, `SchemaComponentController`, eventos (`schema_events.dart`), `ActionHandler`, `SchemaActionScope` e `SchemaRepository`.

---

## 5. Tecnologias

### Pacote ([`schema_sdui` no pub.dev](https://pub.dev/packages/schema_sdui) — versão `0.2.0+2`)

Dependências declaradas no `pubspec.yaml` do pacote:

| Dependência | Versão no manifest | Papel | Link oficial verificado |
|---|---|---|---|
| Flutter SDK | `>=3.47.0` | Plataforma e widgets base | [docs.flutter.dev](https://docs.flutter.dev/get-started/web) |
| Dart SDK | `^3.13.0` | Linguagem e ferramentas | [dart.dev/tools/analysis](https://dart.dev/tools/analysis) |
| `material_ui` | `^1.14.0` | Base de componentes Material substituindo `flutter/material.dart` | [pub.dev/packages/material_ui](https://pub.dev/packages/material_ui) |
| `uuid` | `^4.5.3` | Geração de IDs únicos de nós no editor | [pub.dev/packages/uuid](https://pub.dev/packages/uuid) |
| `flutter_test` | SDK | Testes | [docs.flutter.dev/testing](https://docs.flutter.dev/testing) |
| `flutter_lints` | `^6.0.0` | Conjunto de lints | [pub.dev/packages/flutter_lints](https://pub.dev/packages/flutter_lints) |

### Vitrine (`example/pubspec.yaml` — versão `1.0.0+1`)

| Dependência | Versão no manifest | Papel | Link oficial verificado |
|---|---|---|---|
| `schema_sdui` | `path: ../` | Dependência local (só desenvolvimento no repo) | [pub.dev](https://pub.dev/packages/schema_sdui) |
| `material_ui` | `^1.14.0` | Base Material | [pub.dev/packages/material_ui](https://pub.dev/packages/material_ui) |
| `trama_ui` | `^0.1.1` | Design System (tokens `TrTheme`, `TrSpacing`, `TrBorderRadius`, `TrBreakpoints`, `TrScaffold`, `TrResizable`) | [pub.dev/packages/trama_ui](https://pub.dev/packages/trama_ui) |
| `flutter_riverpod` | `^3.5.0` | Estado do app (tema, idioma, aba atual, schema do editor) | [pub.dev/packages/flutter_riverpod](https://pub.dev/packages/flutter_riverpod) |
| `url_launcher` | `^6.3.2` | Abrir o `trama_ui` no pub.dev a partir do menu | [pub.dev/packages/url_launcher](https://pub.dev/packages/url_launcher) |
| `cupertino_icons` | `^1.0.8` | Ícones Cupertino | [pub.dev/packages/cupertino_icons](https://pub.dev/packages/cupertino_icons) |
| `flutter_localizations` | SDK | Delegações de localização (`en`, `pt_BR`) | [api.flutter.dev — flutter_localizations](https://api.flutter.dev/flutter/flutter_localizations/flutter_localizations-library.html) |
| `integration_test` | SDK | Testes de integração | [docs.flutter.dev/testing](https://docs.flutter.dev/testing) |

> **Instalação em apps:** `flutter pub add schema_sdui material_ui` — ver [README](../README.md#instalação). O `example/` deste repositório usa `path: ../` para testar o motor antes de publicar uma nova versão no pub.dev.

---

## 6. Pré-requisitos

| Ferramenta | Mínimo | Verificado nesta máquina | Como conferir |
|---|---|---|---|
| Flutter | `>=3.47.0` (pubspec) | **3.50.2** (stable, engine `30b324ad2b`) | `flutter --version` |
| Dart | `^3.13.0` (pubspec) | **3.14.2** | `dart --version` |
| Python (opcional, só assets/GIF) | 3.x com Pillow | **3.11.9**, Pillow **12.2.0** | `python --version` e `python -c "import PIL; print(PIL.__version__)"` |
| Navegador | Chrome/Chromium/Edge | usado para as capturas | — |
| Playwright (opcional, só capturas/GIF) | — | usado nesta rodada | — |

Para gerar os assets da loja e o GIF de demonstração é necessário Pillow: `pip install pillow`.

---

## 7. Rodando do zero

**Consumir o motor num app novo (pub.dev):**

```bash
flutter create meu_app_sdui
cd meu_app_sdui
flutter pub add schema_sdui material_ui
```

Siga [`docs/02-primeiro-componente.md`](02-primeiro-componente.md) para registrar componentes e renderizar um `SchemaWidget`.

**Desenvolver o pacote e a vitrine** — a partir da pasta do repositório (`schema_sdui/`):

```bash
# 1) Dependências do pacote e análise/testes do motor
flutter pub get
flutter analyze
flutter test

# 2) Dependências da vitrine
cd example
flutter pub get
flutter analyze
flutter test
```

Resultados reais observados nesta rodada (19/12/2026):

- `flutter pub get` (raiz e `example/`): dependências resolvidas; `pub` avisou que 2 pacotes têm versões novas incompatíveis com as restrições.
- `flutter analyze` na raiz: **23 issues**, todas de nível **`info`** (nenhum `error` ou `warning`). A maioria é do aviso de depreciação de `package:flutter/material.dart` em favor de `package:material_ui/material_ui.dart`, além de avisos de estilo (`unnecessary_brace_in_string_interps`, `curly_braces_in_flow_control_structures`, `dangling_library_doc_comments`).
- `flutter test` na raiz: **8 testes passando** (`test/schema_sdui_test.dart`, `test/reactive_architecture_test.dart`, `test/stage_9_test.dart`).
- `flutter analyze` em `example/`: **8 issues**, todas `info` (depreciação de `material.dart`/`MaterialUiCompatibilityBridge` e `dangling_library_doc_comments`).
- `flutter test` em `example/`: **72 testes passando e 1 skip** em ~2m39s, cobrindo `test/unit`, `test/widget` e `test/integration` (inclusive o `build_web_release_audit_test.dart`, que executa `flutter build web --release` e valida o `firebase.json`).

> O `flutter analyze` retorna código de saída diferente de zero quando encontra qualquer issue, inclusive `info`; por isso os scripts podem reportar "23 issues found" mesmo sem erros. Trate os `info` como débito de limpeza, não como falha de compilação.

Configuração de ambiente: o app não usa `.env` nem exige credenciais para rodar localmente. Para **demo pública**, o repositório inclui Firebase Hosting (`firebase.json` na raiz e em `example/`, `.firebaserc`, workflows `.github/workflows/firebase-hosting-*.yml`). A URL de produção é **[https://schema-sdui-demo.web.app](https://schema-sdui-demo.web.app)** após o projeto Firebase e o secret `FIREBASE_SERVICE_ACCOUNT_SCHEMA_SDUI_DEMO` estarem configurados no GitHub.

---

## 8. Rodando a demo no navegador

**Online:** abra a vitrine em [schema-sdui-demo.web.app](https://schema-sdui-demo.web.app) (sem instalar Flutter).

**Local:** o fluxo validado foi **build web + servidor estático** (o `flutter build web --release` é executado também pelo teste `example/test/integration/build_web_release_audit_test.dart`):

```bash
cd example
flutter pub get
flutter build web --release
# sirva example/build/web em qualquer servidor estático, por exemplo:
python -m http.server 8125 --directory build/web
```

1. **Confirme HTTP 200** antes de abrir o navegador (PowerShell):

   ```powershell
   (Invoke-WebRequest -Uri 'http://localhost:8125' -UseBasicParsing).StatusCode
   # 200
   ```

   A porta `8123` estava ocupada nesta máquina por outro projeto (`kanbanflow`); por isso a vitrine foi servida na **`8125`**. Escolha qualquer porta livre.

2. Abra `http://localhost:8125` no navegador com viewport **mobile `430×932`** ou **desktop `1440×900`**.

3. Aguarde a renderização (~5–6 s no primeiro carregamento web). O título da página passa a ser **"Schema SDUI Vitrine"**.

4. Em automação (Playwright), ative a semântica acessível antes de localizar botões por rótulo:

   ```js
   await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
   await page.waitForTimeout(1200);
   ```

   Sem esse passo o snapshot acessível mostra apenas `button "Enable accessibility"`.

5. `flutter run -d chrome` também está documentado em [`example/README.md`](../example/README.md), mas **não foi executado nesta rodada** — o fluxo acima é o que foi verificado.

> **Não verificado neste ambiente (Windows):** builds nativos para Android, iOS, macOS, Linux e Windows, e os testes em `example/integration_test/` (E2E que dependem de dispositivo/emulador). O deploy Firebase em produção depende do CI na `main` ou de `firebase deploy` com credenciais locais.

---

## 9. Estrutura do projeto

```text
schema_sdui/
├── lib/
│   ├── schema_sdui.dart          # ponto de entrada do pacote (exports)
│   └── src/
│       ├── models/               # WidgetNode, SchemaConfig
│       ├── repository/           # SchemaRepository (exemplo dynamic_home_page)
│       └── schema/
│           ├── schema_base.dart              # interface Schema
│           ├── schema_manager.dart           # SchemaManager + Schemas (registro global)
│           ├── component_definition.dart     # ComponentDefinition + PropertyMeta
│           ├── schema_widget.dart            # renderizador recursivo da árvore
│           ├── schema_component_controller.dart # estado, eventos, dispatch, overrides
│           ├── schema_action_scope.dart      # bus de ações (InheritedWidget)
│           ├── schema_events.dart            # eventos tipados
│           └── action_handler.dart
├── test/                         # 3 arquivos (8 testes) do motor
├── tool/
│   ├── build_demo_gif.py         # monta o GIF a partir de frames PNG/JPEG (usa Pillow)
│   └── generate_product_assets.py# gera os assets da loja (usa Pillow)
├── docs/
│   ├── tutorial.md               # este documento
│   └── images/                   # screenshots, banner.svg e demo.gif (capturados neste repo)
├── example/
│   ├── lib/
│   │   ├── main.dart             # Schemas.load(CustomAppSchema()) + ProviderScope(App)
│   │   ├── app.dart              # MaterialApp + TrTheme + MaterialUiCompatibilityBridge
│   │   ├── app_strings.dart      # textos pt-BR/en
│   │   ├── components/           # custom_app_schema.dart + 12 componentes de negócio
│   │   ├── shell/                # ShowcaseShell (3 abas) e EditorTab
│   │   ├── screens/
│   │   │   ├── events/           # catálogo, loja/carrinho, log, overrides
│   │   │   └── preview/          # device + JSON
│   │   ├── src/editor/           # editor: canvas, inspector, paleta, serializer, estado
│   │   ├── drag_and_drop/        # drag-and-drop do editor
│   │   ├── state/                # controladores (tema, idioma, navegação, schema)
│   │   ├── theme/app_tokens.dart # AppBreakpoints, AppMotion, AppSizes
│   │   └── widgets/              # JSON schema view, frames, etc.
│   ├── assets/products/          # 6 imagens de produtos da loja
│   ├── assets/banners/           # hero.png
│   ├── test/                     # unit, widget e integration (72 testes + 1 skip)
│   ├── integration_test/         # 2 E2E (não executados nesta rodada)
│   ├── web/                      # index.html da vitrine
│   ├── firebase.json / .firebaserc  # deploy a partir de example/
│   └── README.md                 # README didático da vitrine (com imagens próprias)
├── firebase.json / .firebaserc # Hosting CI (public: example/build/web)
├── .github/workflows/            # firebase-hosting-merge + pull-request
└── pubspec.yaml
```

**Por onde começar a ler:**

1. `lib/schema_sdui.dart` — lista tudo que o pacote exporta.
2. `lib/src/schema/schema_widget.dart` — o coração da renderização (recursão + escopo de ações).
3. `lib/src/schema/schema_component_controller.dart` — ciclo de vida e estado reativo.
4. `example/lib/main.dart` e `example/lib/components/custom_app_schema.dart` — como registrar e usar componentes.
5. `example/lib/src/editor/schema_editor.dart` e `schema_editor_state.dart` — como o editor manipula a árvore.

---

## 10. Destaques de implementação

### 10.1 Registrar componentes num schema

`example/lib/main.dart` carrega um `Schema` no registro global antes de subir o app; `CustomAppSchema` registra cada componente:

```dart
// example/lib/main.dart
void main() {
  Schemas.load(CustomAppSchema());
  runApp(const ProviderScope(child: App()));
}
```

```dart
// example/lib/components/custom_app_schema.dart (trecho)
class CustomAppSchema implements Schema {
  @override
  void components(SchemaManager schemaManager) {
    schemaManager.registerComponent(DemoContainerComponent());
    schemaManager.registerComponent(DemoButtonComponent());
    // ... componentes da paleta, de negócio e da loja de demonstração
  }
}
```

O `SchemaManager` é apenas um `Map<String, ComponentDefinition>` indexado por `component.type` (`lib/src/schema/schema_manager.dart`). **Por quê:** o renderizador só precisa do `type` do nó para achar o builder — o backend pode introduzir novos nós de tipos já registrados sem alterar o código do app.

### 10.2 Renderização recursiva com `SchemaWidget`

```dart
// lib/src/schema/schema_widget.dart (trecho)
final definition = Schemas.manager.getDefinition(node.type);
if (definition == null) {
  // Debug: placeholder âmbar; release: SizedBox.shrink()
  return const SizedBox.shrink();
}
return SchemaActionScope(
  bus: _SchemaActionBusDelegate(onAction),
  child: SchemaComponentController(
    key: ValueKey(node.id),
    node: node,
    definition: definition,
    dataOverrides: dataOverrides,
    builder: (context, effectiveData) {
      return definition.builder(
        context, node,
        node.children.map((child) => SchemaWidget(node: child, /* ... */)).toList(),
        data: effectiveData,
      );
    },
  ),
);
```

**Por quê:** cada nó ganha seu próprio `SchemaComponentController` (chaveado por `node.id`), então o estado e os dados empurrados são isolados por nó; um tipo desconhecido não quebra a tela — em **debug** mostra placeholder com o `type`; em **release** não ocupa espaço. Ver [referencia-api.md](referencia-api.md).

### 10.3 Componentes com metadados para o editor

```dart
// example/lib/components/demo_simple_components.dart (trecho)
class DemoButtonComponent extends ComponentDefinition {
  @override
  String get type => 'demo_button';
  @override
  String get name => 'Botão';
  @override
  String get description => 'Botão de ação';
  @override
  bool get acceptsChildren => false;
  @override
  Map<String, dynamic> get properties => {'label': 'Confirmar'};
  @override
  List<PropertyMeta> get propertySchema => const [
    PropertyMeta(key: 'label', label: 'Texto do botão'),
  ];
  // builder retorna um FilledButton com o texto da propriedade
}
```

`PropertyMeta` (`lib/src/schema/component_definition.dart`) declara `type` (`string`, `number`, `boolean`, `choice`), `min`/`max`, `options`, `defaultValue` e `help`. O método `coerce` converte e valida com `FormatException` amigável (ex.: `"Altura" deve ser no máximo 120.`). **Por quê:** o inspector do editor decide o controle a partir desse metadado, sem heurísticas por nome de chave — é o que faz o slider de **Espaçamento** (4 a 24) e o dropdown de cor funcionarem na vitrine.

### 10.4 Estado reativo push-based

```dart
// lib/src/schema/schema_component_controller.dart (trecho)
static void dispatchDataById(String id, Object? data) {
  _stateCache[id] = data;
  _emit(SchemaEventCategory.push, targetId: id, data: data);
  final target = _activeById[id];
  if (target != null) {
    scheduleMicrotask(() => target._applyPushedData(data));
    return;
  }
  _pushController.add(SchemaPushDataEvent(targetId: id, data: data));
}
```

Há ainda `dispatchUpdate(SchemaUpdateEvent)` (por `id`, `type` ou `all`), `dispatchDataByType`, `updateExternalState` (observação sem rebuild), `onObserveDataById`/`onObserveDataByType` e `dispatchAction<T>` (ação com resposta e timeout de 10 s). O stream público `SchemaComponentController.events` emite `SchemaEventRecord` com categoria, alvo, ação, dados, erro e timestamp — é exatamente o que a tela **Eventos** da vitrine escuta para preencher o log.

```dart
// example/lib/screens/events/events_page.dart (trecho)
_engineSub = SchemaComponentController.events.listen(_onEngineEvent);
```

Os `dataOverrides` passados ao `SchemaWidget` têm precedência sobre o dado interno (primeiro por `node.id`, depois por `node.type`) — é assim que a tela de Eventos sobrescreve o carrinho (`cart_summary`, `store_hero`) sem reconstruir o layout.

### 10.5 Ações de componentes para o host

```dart
// example/lib/components/action_card_component.dart (trecho)
TextButton(
  onPressed: () {
    SchemaComponentController.updateExternalState(
      node.id, type, {'event': 'cancel'},
    );
    bus.emit(node, 'card_cancel', {'id': node.id});
  },
  child: const Text('CANCELAR'),
),
```

`bus` vem de `SchemaActionScope.of(context)` (`lib/src/schema/schema_action_scope.dart`), um `InheritedWidget` que entrega o `SchemaActionBus` do `SchemaWidget` mais próximo. A vitrine usa esse caminho (`onAction` em `events_page.dart`) para tratar `add_to_cart`, `remove_from_cart`, `checkout`, entre outras ações da loja.

### 10.6 Serialização e o Design System

```dart
// example/lib/src/editor/schema_serializer.dart
static Map<String, dynamic> toJson(SchemaEditorState state) => state.toSchema();

static SchemaEditorState fromJson(Map<String, dynamic> json) {
  final rawConfig = json['config'];
  if (rawConfig != null && rawConfig is! Map<String, dynamic>) {
    throw FormatException('config must be a Map');
  }
  // ... valida rootNodes e reconstrói SchemaConfig + List<WidgetNode>
}
```

No `example/lib/app.dart`, o `MaterialApp` usa um `ColorScheme` semeado com `0xFF1565C0` e um `builder` que envolve a árvore com o tema do `trama_ui` e o `MaterialUiCompatibilityBridge`:

```dart
final trTheme = isDark ? TrTheme.dark() : TrTheme.light();
return fm.Theme(
  data: trTheme,
  child: MaterialUiCompatibilityBridge(child: child!),
);
```

Os breakpoints e medidas compartilhadas ficam em `example/lib/theme/app_tokens.dart` (`AppBreakpoints`, `AppMotion`, `AppSizes`), todos derivados dos tokens do `trama_ui` — nenhum widget declara breakpoint próprio.

---

## 11. Testes e análise estática

| Comando (em `schema_sdui/`) | Resultado nesta rodada |
|---|---|
| `flutter analyze` | 23 `info`, 0 erros, 0 warnings |
| `flutter test` | **8 testes passando** |
| `cd example && flutter analyze` | 8 `info`, 0 erros, 0 warnings |
| `cd example && flutter test` | **72 passando, 1 skip** (~2m39s) |
| `cd example && flutter test test/integration/build_web_release_audit_test.dart` | passou dentro da suíte; executa `flutter build web --release` e valida os artefatos de publicação |

Cobertura da suíte de `example/` (pelos nomes de arquivos/testes):

- **Unitários** (`example/test/unit/`): `theme_controller`, `locale_controller`, `schema_serializer`, `editor_drop_acceptance`, `editor_palette_components`, `editor_audit_plan`, `event_log_cart`, `app_strings`.
- **Widget** (`example/test/widget/`): `three_screens_test` (exatamente 3 abas; diálogo de info), `showcase_shell_test` (troca de tema preserva a aba), `responsive_editor_test`, `events_ecommerce_test` (adicionar/incrementar/remover do carrinho, checkout, tema escuro, texto ampliado 2×), `drag_and_drop_editor_test`, `editor_audit_plan_widget_test`.
- **Integração** (`example/test/integration/`): `build_web_release_audit_test`, `repo_hygiene_test`, `release_readiness_audit_test`, `e2e_smoke_widget_test`, `schema_serializer_filesystem_test`.

Ferramenta de GIF: `tool/build_demo_gif.py` (mesmo usado para gerar `docs/images/demo.gif`) recebe pasta de frames, saída, largura e duração do quadro:

```bash
python tool/build_demo_gif.py docs/images/demo-frames docs/images/demo.gif 720 500
```

Os testes em `example/integration_test/` (`e2e_open_demo_test.dart`, `e2e_landing_navigation_test.dart`) **não foram executados** nesta rodada — exigem `integration_test` rodando em dispositivo/emulador ou Chrome com `flutter drive`/`flutter test integration_test`.

---

## 12. Problemas comuns

| Sintoma | Causa observada / solução |
|---|---|
| A página em `localhost:8123` não é a vitrine | Nesta máquina a porta `8123` já estava em uso por outro projeto. Sirva o build em outra porta (`--directory example/build/web`, ex.: `8125`) e confirme com `Invoke-WebRequest`. |
| Playwright só encontra `button "Enable accessibility"` | No Flutter web a semântica só é exposta após clicar em `flt-semantics-placeholder`. Clique via `page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click())` antes de buscar elementos. |
| `flutter analyze` diz "23 issues found" e o script falha | O comando retorna saída diferente de zero com qualquer issue, inclusive `info`. Verifique no log se há `error` ou `warning`; os `info` aqui são depreciações/estilo. |
| O canvas do editor aparece vazio ao mudar para desktop | Observado nesta rodada: ao redimensionar de `430×932` para `1440×900` o editor reconstruiu o device vazio. Adicione os componentes novamente pela paleta (ou use o `+`). |
| `flutter test` em `example/` leva mais de 2 minutos | Normal: a suíte inclui o `build_web_release_audit_test.dart`, que roda `flutter build web --release` completo. Para um ciclo rápido, rode um arquivo específico, ex.: `flutter test test/widget/three_screens_test.dart`. |
| `python tool/generate_product_assets.py` falha com `ModuleNotFoundError: PIL` | Instale o Pillow: `pip install pillow`. Nesta máquina foi usado Python 3.11.9 com Pillow 12.2.0. |
| `pub get` não resolve `schema_sdui` | Confira a versão mínima (`^0.2.0`), Flutter `>=3.47.0` e Dart `^3.13.0`. Veja a aba **Versions** em [pub.dev/packages/schema_sdui](https://pub.dev/packages/schema_sdui). |

---

## 13. Roadmap

Ideias de evolução (não são promessas nem funcionalidades existentes):

- persistir o schema editado no editor (salvar/carregar JSON) para além do Preview;
- ampliar a paleta da demo com listas e outros componentes já registrados no `CustomAppSchema`;
- mais exemplos de aplicação de `dispatchAction<T>` (comunicação bidirecional) na vitrine;
- limpar os avisos `info` do `flutter analyze` (migração completa de `flutter/material.dart` para `material_ui`).

---

## 14. Como contribuir

1. Faça um fork do repositório no GitHub ou crie uma branch no seu clone local.
2. Instale as dependências e rode a suíte antes de mudar qualquer coisa (`flutter pub get` e `flutter test` na raiz e em `example/`).
3. Mantenha o padrão do projeto: componentes em `example/lib/components/` implementando `ComponentDefinition`, testes em `example/test/unit|widget|integration`, e textos de UI via `AppStrings` quando aplicável.
4. Ao adicionar/alterar algo visual, capture as telas de novo a partir do app rodando (não reaproveite imagens antigas) e atualize este tutorial.
5. Descreva no Pull Request o que mudou e como verificou (comandos e resultados).
6. Seja gentil em revisões — o projeto é mantido por uma pessoa só.

---

## 15. Autor, créditos e licença

- **Autor:** Jheime Silveira — [github.com/jheimes-silveira](https://github.com/jheimes-silveira)
- **Pacote:** [`schema_sdui`](https://pub.dev/packages/schema_sdui) no pub.dev
- **Design System da vitrine:** [`trama_ui`](https://pub.dev/packages/trama_ui) · **Base Material:** [`material_ui`](https://pub.dev/packages/material_ui)
- **Licença:** MIT — `Copyright (c) 2026 Jheime Silveira`. O texto completo está em [LICENSE](../LICENSE) e pode ser consultado também em [opensource.org/license/MIT](https://opensource.org/license/MIT).

---

*Tutorial gerado em 19/12/2026 a partir do estado real do repositório `schema_sdui` (pacote `0.2.0+2`, vitrine `1.0.0+1`). Mídias capturadas do app local em `http://localhost:8125`.*
