# Vitrine schema_sdui

Demonstração interativa do motor **schema_sdui** (Server-Driven UI em Flutter):
a interface é descrita por um schema JSON e renderizada por componentes
registrados em tempo de execução.

O app tem três telas:

- **Editor** — monta a tela por arrastar-e-soltar (ou pelo botão `+`), edita as
  propriedades do componente selecionado e mostra o JSON ao vivo.
- **Eventos** — catálogo de eventos testáveis, uma loja de demonstração
  (carrinho, lista de produtos, incluir/remover) e o log do que acontece.
- **Preview** — o device e o JSON gerado pelo Editor, lado a lado.

![GIF navegando entre as abas Editor, Eventos e Preview](docs/images/navegacao.gif)

## Rodando o projeto

Requisitos (do `pubspec.yaml`): Flutter `>= 3.47.0` e Dart SDK `^3.13.0`.

```bash
flutter pub get
flutter run -d chrome
```

Durante a produção deste README o app foi executado com:

```bash
flutter build web --release
# servindo build/web em um servidor estático local
```

## Telas

### Editor

Três áreas: **paleta** (menu 1), **device** no centro e **inspector** (menu 2).
Os painéis laterais recolhem para a largura de ícones. Arraste um componente da
paleta até o celular ou use o `+` para inserir no fim da lista.

![Editor no desktop com a paleta à esquerda, o device no centro e o inspector à direita](docs/images/editor-desktop-light.png)

Em telas estreitas o device ocupa o espaço e a paleta/inspector abrem por dois
botões flutuantes:

![Editor no mobile com os botões flutuantes de paleta e inspector sobre o device](docs/images/editor-mobile-light.png)

### Eventos

O catálogo lista cada evento com o **nome amigável** e, abaixo, o **nome real de
uso no código**. O ícone de informação abre o que o evento faz no projeto, como
usar e onde está. O device da loja permite incluir e remover produtos do
carrinho, e o log registra cada evento.

![Tela de Eventos no desktop, tema claro, com catálogo, loja de demonstração e log](docs/images/eventos-desktop-light.png)

O tema escuro é suportado pelo chrome do app (a loja dentro do device é clara de
propósito):

![Tela de Eventos no desktop no tema escuro](docs/images/eventos-desktop-dark.png)

Em telas menores, catálogo e log ficam em abas e o device fica acima:

![Tela de Eventos no mobile com as abas Catálogo e Log](docs/images/eventos-mobile-light.png)

![Tela de Eventos no mobile no tema escuro](docs/images/eventos-mobile-dark.png)

### Preview

Mostra o device e o JSON do schema atual. Sem componentes no editor, exibe o
estado vazio com atalho para voltar ao Editor:

![Preview no desktop no estado vazio, com o botão Abrir no Editor](docs/images/preview-desktop-light.png)

## Estrutura

```
example/
├── lib/
│   ├── main.dart, app.dart, app_strings.dart
│   ├── shell/              navegação e abas do app
│   ├── screens/
│   │   ├── events/         catálogo, loja de demonstração, carrinho e log
│   │   └── preview/        device + JSON
│   ├── src/editor/         motor do editor visual (canvas, inspector, paleta)
│   ├── drag_and_drop/      drag-and-drop do editor
│   ├── components/         componentes de negócio do SDUI
│   ├── theme/              breakpoints, motion e medidas compartilhadas
│   ├── state/              controladores (tema, idioma, schema)
│   ├── support/            utilitários (ex.: delays canceláveis)
│   └── widgets/            widgets compartilhados
├── assets/                 imagens da loja de demonstração (geradas)
├── tool/                   script que gera os assets
├── test/                   testes unitários, de widget e de integração
└── docs/images/            mídias deste README
```

## Design System

O app usa o [`trama_ui`](https://pub.dev/packages/trama_ui) como Design System
(com `material_ui` como base de componentes Material):

- **Espaçamento:** escala de 4 a 64 (`TrSpacing`).
- **Raios:** de 4 a 100 (`TrBorderRadius`).
- **Breakpoints:** 600, 900 e 1200 (`TrBreakpoints`), centralizados no app em
  `lib/theme/app_tokens.dart` (`AppBreakpoints`, `AppMotion`, `AppSizes`).
- **Tipografia e cores:** tokens do `TrTheme`, com suporte a tema claro e escuro.

## Testes

```bash
flutter test
flutter test test/integration/build_web_release_audit_test.dart
```

Na última execução: 72 testes passando e 1 skip, além de
`flutter analyze` sem erros ou warnings.

## Assets da loja de demonstração

As ilustrações em `assets/products/` e `assets/banners/` são geradas por script
(reproduzível):

```bash
python tool/generate_product_assets.py
```

O script exige Python com a biblioteca Pillow.

## Hosting

- **Produção (CI):** merge na branch `main` dispara o workflow `Deploy to Firebase Hosting on merge`, que faz `flutter build web` em `example/` e publica em [schema-sdui-demo.web.app](https://schema-sdui-demo.web.app). O secret `FIREBASE_SERVICE_ACCOUNT_SCHEMA_SDUI_DEMO` precisa estar configurado no GitHub.
- **Local:** `firebase.json` e `.firebaserc` nesta pasta (`public: build/web`). Na raiz do repo há um `firebase.json` espelhado (`public: example/build/web`) usado pelo CI.

```bash
flutter build web --release --pwa-strategy=none
firebase deploy --only hosting
```

Ou, a partir da raiz do repositório:

```bash
cd example && flutter build web --release --pwa-strategy=none
cd .. && firebase deploy --only hosting
```
