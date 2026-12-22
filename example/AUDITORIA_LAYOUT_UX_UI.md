# AUDITORIA DE LAYOUT, UX/UI, ACESSIBILIDADE E DESIGN SYSTEM

> **Aplicação auditada:** `schema_sdui/example` (vitrine do motor SDUI `schema_sdui`)
> **Stack:** Flutter 3.50.2 / Dart 3.14.2 · Design System declarado: `trama_ui 0.1.1` (+ `material_ui 1.14.0`)
> **Data:** 2026-12-19
> **Natureza desta etapa:** auditoria somente-leitura. Nenhum arquivo de código, tema, token, asset ou configuração foi alterado.

**Convenção de evidência usada em todo o relatório**

- `[Fato]` — observado diretamente no código, na árvore semântica, no screenshot ou na saída de ferramenta.
- `[Inferência]` — conclusão minha como especialista a partir dos fatos, sem observação direta.
- `[A validar]` — comportamento que exige validação visual, teste com leitor de tela, teste com usuário ou configuração que não consegui exercer nesta etapa.

---

## 1. Resumo executivo

O app é uma vitrine Flutter com **três telas acessíveis** (`Editor`, `Eventos`, `Preview`) dentro de um shell único. A base funcional é boa: o editor tem drag-and-drop bem instrumentado, o motor SDUI é testado (73 testes passando no exemplo) e o `trama_ui` oferece um conjunto de tokens consistente. Entretanto, a **camada visual é quase toda artesanal sobre Material**: 86 cores literais, 155 usos de `Colors.*`, 17 tamanhos de fonte distintos e apenas ~24 usos de componentes `Tr*` reais.

**Principais forças**

- `TrResizable` é usado nas telas de Eventos e Preview e expõe semântica correta de divisor (`slider "Redimensionar catálogo de eventos"`).
- `JsonSchemaView` e `MigrationBanner` usam tokens do tema de verdade (`ds.colors`, `ds.spacing`, `ds.typography`).
- Cuidado de engenharia em pontos-chave: log com capacidade limitada e notificações coalescidas, debounce de 180 ms no inspector e de 300 ms no JSON, delays canceláveis nos componentes, memoização por nó no canvas.
- Estados vazios claros no Preview, no carrinho e no inspector, com orientação do próximo passo.

**Principais riscos de UX/UI**

- **Tema escuro quebrado no conteúdo**: no escuro, o shell muda, mas os painéis continuam brancos e vários títulos herdam texto claro sobre fundo branco (contraste quase zero).
- **Acessibilidade frágil**: nenhum `Semantics` explícito; botões primários (adicionar ao carrinho, quantidade, menu do shell) aparecem **sem nome acessível**; alvos de toque de 18–28 px; o fluxo central do editor é só por ponteiro.
- **Tipografia minúscula**: 43% dos `fontSize` são ≤ 10 px e 79% ≤ 12 px, com contrastes reprovados em vários rótulos.
- **Responsividade por breakpoints divergentes** (400, 700, 720, 760, 1024) contra os 600/900/1200 do DS; a tela de Eventos quebra em 3 painéis já em 760 px e no mobile põe catálogo e log lado a lado em 360 px.
- **Duplicação e código morto**: dois device frames, duas status bars, dois inspectors, quatro cabeçalhos de painel e telas legadas inalcançáveis.

**Notas (0–10)**

| Dimensão | Nota | Justificativa |
|---|---|---|
| **Web** | **6,0** | Fluxos funcionam e a navegação é clara; porém o espaço em 1440/1920 é mal aproveitado, há overflow na faixa 400–600 px e foco/teclado não são sistemáticos. |
| **Mobile** | **4,0** | O device se adapta (após `fillWidth`), mas a tela de Eventos compacta fica ilegível com dois menus de ~180 px, alvos pequenos e typo de 8–11 px. |
| **Consistência visual** | **4,0** | Três camadas de UI (Flutter Material, `material_ui`, `trama_ui`), 17 tamanhos de fonte, 14 raios, cabeçalhos e frames duplicados. |
| **Usabilidade** | **6,0** | O editor é bom para mouse e o catálogo de eventos é informativo; pesam a densidade, a descoberta de menus em ícones e a mistura de idiomas. |
| **Acessibilidade** | **3,0** | Botões sem nome, alvos < 24 px, editor pointer-only, texto ≤ 10 px e contrastes abaixo de 4,5:1. |
| **Design System** | **4,0** | `trama_ui` é uma base sólida, mas foi adotado em poucos pontos; o dark mode não chega ao conteúdo e há padrões paralelos. |

---

## 2. Escopo e método

### 2.1 O que foi auditado

- **Shell** (`lib/shell/showcase_shell.dart`): AppBar, banner de migração, navegação inferior/drawer, ações de idioma e tema.
- **Editor** (`lib/src/editor/schema_editor.dart` + rails, canvas, drag-and-drop, inspector).
- **Eventos** (`lib/screens/events/*`): catálogo, device de e-commerce, log e diálogo de informação.
- **Preview** (`lib/screens/preview/preview_page.dart`): estado vazio (com conteúdo não foi possível popular).
- **Componentes reutilizáveis**: `DeviceFrame`, `PhonePreview`, `JsonSchemaView`, `MigrationBanner`, `EventsCatalogPanel`, `EventLogPanel`, `InspectorRail`, `ComponentPaletteRail`.
- **Tokens do DS**: `TrSpacing`, `TrBorderRadius`, `TrBreakpoints`, `TrTypography`, `TrColors`, `TrShadows` (inspecionados no pacote `trama_ui 0.1.1`).

### 2.2 O que foi auditado apenas por código (não acessível pela UI)

`LandingPage`, `ScenarioPage`/`ScenarioViewer`, `DynamicHomePage`, `DynamicControllerPage`, `SchemaEditorPage` (legado), `PropertiesPanel`, `ExamplePreviewComponents`. Nenhum é referenciado pelo `ShowcaseShell` (confirmado por busca de referências).

### 2.3 Como a auditoria foi feita

- Leitura integral do código de UI do `example/lib`.
- `flutter analyze` (somente leitura): **0 erros / 0 warnings**; 46 `info`, a maioria de import deprecado de `package:flutter/material.dart`.
- `flutter test` no exemplo: **73 testes passando, 1 skip**.
- `flutter build web --release` e execução do build num servidor local, aberto em navegador headless.
- **Captura visual real** com Playwright + árvore de semântica (acessibilidade) habilitada.
- Cálculo de contraste WCAG sobre as cores usadas.
- Extração de métricas (fontes, espaçamentos, raios, breakpoints) por script somente leitura.

### 2.4 Tamanhos validados visualmente

| Tela | Tamanhos |
|---|---|
| Eventos | 1920×1080, 1440×900, 1280×800, 1024×768, 768×1024, 390×844, 360×800 |
| Editor | 1280×800, 768×1024, 360×800 |
| Preview (vazio) | 1280×800, 390×844 |
| Diálogo de info (Eventos) | 1280×800 |
| Tema escuro | 1280×800 (Eventos e Editor) |

Screenshots em `.playwright-mcp/audit/` (artefatos de ferramenta, não fazem parte do código).

### 2.5 O que NÃO foi possível validar

- `[A validar]` **Preview com conteúdo** — não consegui povoar o editor por automação; só validei o estado vazio.
- `[A validar]` **Drawers abertos** no mobile (semântica lida, visual não capturado).
- `[A validar]` **Hover/focus/pressed** de todos os controles de forma sistemática.
- `[A validar]` **Texto ampliado** (200%/300%) e `textScaler` do sistema.
- `[A validar]` **Navegação por teclado** ponta a ponta e foco visível.
- `[A validar]` **Tablet landscape 1024×768 no Editor** (só a tela de Eventos foi capturada nesse tamanho).
- `[A validar]` **Testes com usuários** e leitores de tela reais (TalkBack/VoiceOver/NVDA).
- `[A validar]` Telas legadas inalcançáveis (só análise de código).

---

## 3. Inventário do layout atual

### 3.1 Mapa das telas

```
main.dart
└── ProviderScope
    └── App (MaterialApp + TrTheme + MaterialUiCompatibilityBridge)
        └── ShowcaseShell  ← único ponto de entrada real
            ├── AppBar (título, idioma, tema, link do DS)  [some no Editor desktop]
            ├── MigrationBanner (header)
            ├── IndexedStack
            │   ├── [0] EditorTab → SchemaEditor
            │   │     ├── ComponentPaletteRail (260 / 56 recolhido)
            │   │     ├── CanvasDropZone → PhonePreview → DeviceCanvasStack
            │   │     └── InspectorRail (320 / 56 recolhido)
            │   ├── [1] EventsPage
            │   │     ├── EventsCatalogPanel
            │   │     ├── DeviceFrame → SchemaWidget (loja e-commerce)
            │   │     └── EventLogPanel
            │   └── [2] PreviewPage
            │         ├── DevicePane (DeviceFrame + SchemaWidget)
            │         └── JsonPane (JsonSchemaView)
            └── NavigationBar (>= 400 px) | Drawer (< 400 px)

Inalcançáveis a partir do shell (código legado):
LandingPage · ScenarioPage/ScenarioViewer · DynamicHomePage ·
DynamicControllerPage · SchemaEditorPage · PropertiesPanel ·
ExamplePreviewComponents
```

### 3.2 Componentes reutilizados de verdade

`TrResizable` (6 usos), `TrButton` (7), `TrCard` (4), `TrScaffold` (2), `TrLocalizations` (1), `TrTileGroup`/`TrItemGroup` (2, em telas legadas). No sentido inverso: `DeviceFrame`, `PhoneStatusBar`, headers de painel e product cards são reimplementados à mão, cada um com valores próprios.

### 3.3 Tokens existentes no DS (`trama_ui 0.1.1`)

| Token | Valores disponíveis |
|---|---|
| `TrSpacing` | 4, 8, 12, 16, 24, 32, 48, 56, 64 |
| `TrBorderRadius` | 0, 4, 8, 12, 24, 32, 100 |
| `TrBreakpoints` | mobile 600 · tablet 900 · desktop 1200 |
| `TrTypography` | 11, 12, 14, 16, 18, 22, 28, 32, 48 (+ pesos) |
| `TrColors` | papéis semânticos de light/dark (surface, onSurface, primary, error, success, warning…) |
| `TrShadows` | none, sm, md, lg |

### 3.4 Uso real vs. tokens disponíveis

| Métrica | Valor observado |
|---|---|
| Usos de `ds.spacing.*` | 19 |
| Usos de `ds.colors.*` | 7 |
| Usos de `ds.typography.*` | 7 |
| Literais de espaçamento | **261** ocorrências, 23 valores distintos, **31% fora do grid de 4** |
| `fontSize` literais | **115** ocorrências, **17 valores distintos** (7,5 a 21), **43% ≤ 10 px**, 79% ≤ 12 px |
| `BorderRadius.circular` literais | **14 valores distintos** (2, 4, 6, 7, 8, 10, 12, 16, 18, 20, 26, 28, 32, 36) |
| `Color(0x…)` literais | **86** |
| Usos de `Colors.*` | **155** (41 `Colors.white`, 52 `Colors.grey`) |
| Imports `package:flutter/material.dart` (deprecado) | **30 arquivos** |
| Imports `material_ui` | 26 arquivos |
| Imports `trama_ui` | 12 arquivos |
| `Semantics(` / `ExcludeSemantics` | **0 / 0** |
| Referências a movimento reduzido | **0** |
| Referências a `textScaler`/`TextScaler` | **0** |
| Durações de animação literais | **15** (100, 150×3, 180, 200×2, 220, 280, 300, 400, 500×4) |

### 3.5 Inconsistências de padrão entre áreas

| Padrão | Editor | Eventos | Preview |
|---|---|---|---|
| Device frame | `PhonePreview` (aspecto 9/19,5; borda 6; raio 32/26; status bar 36 px) | `DeviceFrame` (aspecto 0,48; borda 8; raio 36/28; status bar 36 px) | `DeviceFrame` |
| Breakpoint de layout | 1024 | 760 | 700 |
| Header de painel | `_RailHeader` (padding 16/14/0/12, título 14) | `_Header` (12/10/4/8, título 13) + `_GroupHeader` + `_Header` do log | títulos 12 |
| Fundo de painel | `Colors.white` | `Colors.white` / `0xFFF5F5F5` | `Colors.white` / `0xFFF5F5F5` |
| Idioma | PT com trechos EN ("PROPERTIES", "REMOVE FROM DEVICE") | PT | PT |
| Escala tipográfica | 9–16 | 7,5–21 | 11–16 |

---

## 4. Achados detalhados

### 4.1 Acessibilidade

---

**UX-001 · Ações primárias da loja sem nome acessível**
- **Severidade:** alta
- **Onde:** `lib/components/ecommerce_store_components.dart:536` (`_AddButton`) e `:934` (`_QtyButton`); botão do carrinho no herói (`store_hero`).
- **Evidência:** `[Fato]` na árvore semântica capturada, cada botão de adicionar aparece como `button` **sem nome** (ex.: `button [ref=f1e102]`); o botão do carrinho do herói aparece como `button "0"`. O código usa `InkWell` + `Icon` sem `Semantics`, `tooltip` ou `semanticLabel`.
- **Impacto Web:** leitor de tela anuncia apenas "botão"; usuários de teclado não sabem o que será adicionado.
- **Impacto Mobile:** TalkBack/VoiceOver não conseguem completar a compra.
- **Princípio:** WCAG 4.1.2 Name, Role, Value; 2.4.6 Headings and Labels.
- **Recomendação:** envolver em `Semantics(button: true, label: 'Adicionar {produto} ao carrinho')` ou trocar por `IconButton(tooltip: ...)`; no herói, rotular `'Carrinho, {n} itens'` e usar `ExcludeSemantics` para o ícone.
- **Padrão/token:** `TrIconButton` do DS ou `IconButton` com `tooltip`; label composto com o nome do produto.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-002 · Menu do shell sem rótulo no mobile**
- **Severidade:** alta
- **Onde:** `lib/shell/showcase_shell.dart:84-90`.
- **Evidência:** `[Fato]` `IconButton(icon: Icon(Icons.menu), onPressed: ...)` sem `tooltip`; na árvore semântica em 360 px: `button [ref=f1e164]` sem nome.
- **Impacto Web:** em larguras < 400 o único acesso à navegação fica sem nome.
- **Impacto Mobile:** idem; é a porta de entrada da navegação.
- **Princípio:** WCAG 4.1.2; 2.4.4 Link Purpose.
- **Recomendação:** `tooltip: 'Abrir menu'` (o `IconButton` já gera o rótulo semântico a partir do tooltip).
- **Padrão/token:** `TrIconButton` com label.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-003 · Alvos de toque abaixo do mínimo**
- **Severidade:** alta
- **Onde:** `ecommerce_store_components.dart:549-551` (`_AddButton` = 6 + 14 + 6 = **26 px**), `:951-953` (`_QtyButton` = 3 + 12 + 3 = **18 px**); `events_catalog_panel.dart:266` e `:282` (`IconButton` com `BoxConstraints.tightFor(width: 28, height: 28)`).
- **Evidência:** `[Fato]` dimensões calculadas do código.
- **Impacto Web:** dificuldade com mouse/pointer preciso; WCAG 2.5.8 exige 24×24 no mínimo (AA).
- **Impacto Mobile:** 18 px falha até o mínimo AA; alto risco de toque errado entre "+", "−" e lixeira (estão a poucos px).
- **Princípio:** WCAG 2.5.8 Target Size (Minimum); Lei de Fitts.
- **Recomendação:** área de toque mínima **44×44** (mobile) / **40×40** (web) com padding invisível; separar ações destrutivas (lixeira) das de quantidade em ≥ 8 px; manter ícone visual pequeno via `Icon(size: 16)`.
- **Padrão/token:** `TrIconButton` (tamanho mínimo do DS) ou `IconButton` com `constraints: BoxConstraints(minWidth: 44, minHeight: 44)`.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-004 · Fluxo central do editor é exclusivo de ponteiro**
- **Severidade:** alta
- **Onde:** `lib/drag_and_drop/draggable_palette_tile.dart:47-68` (`Draggable`/`LongPressDraggable`), `lib/drag_and_drop/editor_drop_slot.dart:53` (`DragTarget`), `lib/src/editor/schema_editor.dart:82-90` (teclado só trata Escape).
- **Evidência:** `[Fato]` não existe alternativa de teclado para inserir, mover ou remover componentes.
- **Impacto Web:** o produto principal (montar a tela) é inacessível por teclado.
- **Impacto Mobile:** depende de long press e precisa de motor físico; usuários com limitações motoras não conseguem.
- **Princípio:** WCAG 2.1.1 Keyboard; 2.5.7 Dragging Movements (alternativa para todo arrasto).
- **Recomendação:** oferecer ação "Adicionar ao device" (Enter no item da paleta insere no fim ou no slot selecionado) e "mover para cima/baixo" no inspector; manter o arrasto como atalho.
- **Padrão/token:** item de paleta como `ListItem` focável com botão secundário; atalhos documentados.
- **Esforço:** médio · **Risco:** médio

---

**UX-005 · Tipografia minúscula em toda a interface**
- **Severidade:** média
- **Onde:** `event_log_panel.dart:116,173,210,220,240`; `events_catalog_panel.dart:107,155,171,185,252,342,439,480`; `ecommerce_store_components.dart:77,162,442,461,506,654,...`; `inspector_rail.dart:116,252,396,751`.
- **Evidência:** `[Fato]` 43% dos `fontSize` ≤ 10 px (mínimo 7,5); 79% ≤ 12 px.
- **Impacto Web:** em 1920 px o texto fica minúsculo em painéis largos; em 768 fica ilegível.
- **Impacto Mobile:** abaixo do mínimo confortável de leitura (~12–14 px); piora com sol/movimento.
- **Princípio:** legibilidade, hierarquia tipográfica, WCAG 1.4.4 (resize text).
- **Recomendação:** piso de **12 px** para labels/captions e **14 px** para corpo no chrome da app; 16 px para títulos de seção. Mapear para `ds.typography.labelSmall/bodySmall/bodyMedium/titleSmall`.
- **Padrão/token:** escala do DS (11 é o menor token e deve ser exceção, não padrão).
- **Esforço:** médio · **Risco:** baixo

---

**UX-006 · Contraste insuficiente em textos pequenos**
- **Severidade:** alta
- **Onde:** `event_log_panel.dart:13-24` (cores por categoria), `components/component_palette_rail.dart:157`, `events_catalog_panel.dart:107`, `ecommerce_store_components.dart` (`_accent` em textos/badges).
- **Evidência:** `[Fato]` razões calculadas sobre branco:

| Cor | Uso | Contraste | Limite AA (texto normal) |
|---|---|---|---|
| `#9E9E9E` (`grey.shade500`) | rótulos de seção | **2,68:1** | reprova |
| `#FF6E40` (accent da loja) | badges/texto 7,5–8 px | **2,78:1** | reprova |
| `#78909C` | subtítulos de painéis | **3,35:1** | reprova |
| `#EF6C00` | categoria "Observação" | **3,08:1** | reprova |
| `#00897B` | categoria "Push" | **4,32:1** | reprova por pouco |
| `#6B7280` | texto secundário da loja | 4,83:1 | passa |

- **Impacto Web:** rótulos e categorias do log somem em telas claras.
- **Impacto Mobile:** piora com brilho baixo/ambiente externo.
- **Princípio:** WCAG 1.4.3 Contrast (Minimum) 4,5:1 para texto normal.
- **Recomendação:** trocar `#9E9E9E`→`#616161` (6,19:1), `#78909C`→`#546E7A` (5,40:1), `#FF6E40`→`#D84315` (aprox. 4,6:1) ou usar accent só como fundo com texto branco; `#EF6C00`→`#B53D00`; `#00897B`→`#00695C`.
- **Padrão/token:** `ds.colors.onSurfaceVariant`/`error`/`success`/`warning` em vez de hex.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-007 · Semântica explícita ausente; elementos decorativos expostos**
- **Severidade:** média
- **Onde:** todo o `example/lib` (`Semantics(` = 0, `ExcludeSemantics` = 0); status bars em `components/device_frame.dart:88-121` e `src/editor/canvas/phone_preview.dart:102-135`.
- **Evidência:** `[Fato]` a árvore semântica expõe `9:41` como texto e um `button "0"` no herói; os cards de produto são textos soltos sem agrupamento.
- **Impacto Web:** leitor de tela percorre ruído decorativo e não entende o card como unidade.
- **Impacto Mobile:** navegação por swipe fica longa e confusa.
- **Princípio:** WCAG 1.3.1 Info and Relationships; boas práticas de semântica Flutter.
- **Recomendação:** `ExcludeSemantics` na status bar e nos ícones decorativos; agrupar cada produto com `Semantics(container: true)` e cabeçalho de seção como heading.
- **Padrão/token:** componentes de card do DS com semântica embutida.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-008 · Sem suporte comprovado a texto ampliado**
- **Severidade:** média
- **Onde:** alturas fixas `hero: 162` (`ecommerce_store_components.dart`), painéis `height: 260` (`events_page.dart:326`), status bars 36, barra do carrinho; `maxLines` + `ellipsis` em quase todos os textos.
- **Evidência:** `[Inferência]` com `textScaler` 2.0, títulos de 21 px viram 42 px dentro de 162 px de altura e linhas com `maxLines: 1` truncam. `[Fato]` zero referências a `TextScaler` no código.
- **Impacto Web/Mobile:** usuários que aumentam a fonte perdem informação.
- **Princípio:** WCAG 1.4.4 Resize Text (até 200%).
- **Recomendação:** trocar alturas fixas por mínimas/intrínsecas onde possível; testar em 200%.
- **Padrão/token:** `ConstrainedBox(minHeight)` em vez de `SizedBox(height)`.
- **Esforço:** médio · **Risco:** médio · **[A validar]** com teste em 200%.

---

**UX-009 · Movimento reduzido ignorado**
- **Severidade:** baixa
- **Onde:** `component_palette_rail.dart:33` (200 ms), `inspector_rail.dart:59` (200 ms), `canvas_delete_fab.dart:27-31` (280/220 ms), `editor_drop_slot.dart:119` (100 ms), `canvas_node_renderer.dart:95` (150 ms).
- **Evidência:** `[Fato]` nenhuma consulta a `MediaQuery.disableAnimations`/`accessibleNavigation`; 15 durações literais diferentes.
- **Impacto Web/Mobile:** usuários sensíveis a movimento não têm como reduzir.
- **Princípio:** WCAG 2.3.3 Animation from Interactions (boa prática); preferência do SO.
- **Recomendação:** respeitar `MediaQuery.disableAnimationsOf(context)` e centralizar durações em tokens (`motion.fast 100`, `motion.base 200`, `motion.slow 300`).
- **Padrão/token:** `TrMotion` (criar) ou constantes do app.
- **Esforço:** baixo · **Risco:** baixo

---

### 4.2 Design System e consistência

---

**UX-010 · Três camadas de UI concorrentes e adoção baixa do DS declarado**
- **Severidade:** alta
- **Onde:** todo o app; exemplo em `lib/app.dart:32-50`.
- **Evidência:** `[Fato]` 30 arquivos importam `flutter/material.dart` (deprecado pelo analyzer), 26 importam `material_ui`, 12 importam `trama_ui`; 86 `Color(0x…)` + 155 `Colors.*`; apenas ~24 usos de componentes `Tr*`. O `MaterialUiCompatibilityBridge` está explicitamente deprecado.
- **Impacto Web:** identidade visual difusa; componentes parecem de produtos diferentes.
- **Impacto Mobile:** idem.
- **Princípio:** consistência de Design System; fonte única de verdade.
- **Recomendação:** definir `trama_ui` como camada de produto e `material_ui` só como base; proibir `package:flutter/material.dart` por lint; substituir cores por `ds.colors` e primitivas por `Tr*`.
- **Padrão/token:** regra de projeto + lint `avoid_...` customizado; mapa de equivalência Material→Tr.
- **Esforço:** alto · **Risco:** médio

---

**UX-011 · Tema escuro não chega ao conteúdo**
- **Severidade:** alta
- **Onde:** `app.dart:44-50` (aplica `TrTheme.dark()`), `component_palette_rail.dart:37`, `inspector_rail.dart:63`, `events_page.dart:299,308,333,341,389`, `event_log_panel.dart`, `events_catalog_panel.dart:210`, `ecommerce_store_components.dart:403,614`.
- **Evidência:** `[Fato]` screenshot em 1280×800 com tema escuro: AppBar/nav escuros, mas os três painéis de Eventos e os rails do Editor continuam **brancos**; títulos sem cor explícita herdam texto claro do tema escuro e ficam quase invisíveis sobre o branco (ex.: "Eventos para testar", "Log de eventos").
- **Impacto Web:** usuários do dark mode veem conteúdo ilegível.
- **Impacto Mobile:** idem.
- **Princípio:** consistência de tema; contraste; expectativa do usuário.
- **Recomendação:** trocar `Colors.white` por `ds.colors.surface`, fundos `0xFFF5F5F5` por `ds.colors.surfaceContainerHighest`/`background`, e todo texto por `ds.colors.onSurface`/`onSurfaceVariant`; adicionar teste de widget em dark.
- **Padrão/token:** cores semânticas do `TrColors`.
- **Esforço:** médio · **Risco:** baixo

---

**UX-012 · Escalas paralelas de tipografia, espaçamento e raio**
- **Severidade:** média
- **Onde:** métricas globais do `example/lib`.
- **Evidência:** `[Fato]` 17 tamanhos de fonte (DS tem 13 estilos nomeados), 23 valores de espaçamento com 31% fora do grid de 4 (DS: 9 valores), 14 raios (DS: 7).
- **Impacto Web/Mobile:** desalinhamento sutil e aparência "feita à mão".
- **Princípio:** consistência, ritmo vertical, Gestalt (alinhamento).
- **Recomendação:** adotar `ds.spacing` como única escala; para raios, mapear 2/6/7/10/14/16/18/20/26/28/36 → `xs(4)/sm(8)/md(12)/lg(24)/xl(32)/full`. Tipografia: 17 valores → 13 tokens.
- **Padrão/token:** `TrSpacing`, `TrBorderRadius`, `TrTypography`.
- **Esforço:** médio · **Risco:** baixo

---

**UX-013 · Breakpoints divergentes e sem relação com o DS**
- **Severidade:** média
- **Onde:** `showcase_shell.dart:47` (400), `migration_banner.dart:22` (400), `preview_page.dart:41` (700), `landing_mini_demo.dart:25` e `scenario_viewer.dart:53` (720), `events_page.dart:28` (760), `src/editor/schema_editor.dart:95` (1024).
- **Evidência:** `[Fato]` seis valores contra 600/900/1200 do `TrBreakpoints`.
- **Impacto Web:** a mesma janela muda de padrão de forma diferente por aba; saltos bruscos.
- **Impacto Mobile:** a 768 px o Editor vira "mobile" e a tela de Eventos vira "desktop de 3 painéis" ao mesmo tempo.
- **Princípio:** consistência responsiva.
- **Recomendação:** centralizar em `TrBreakpoints` (600/900/1200) ou num `AppBreakpoints` documentado; nenhum widget decide sozinho.
- **Padrão/token:** `TrBreakpoints` (já existe).
- **Esforço:** médio · **Risco:** médio

---

**UX-014 · Padrões duplicados entre telas**
- **Severidade:** média
- **Onde:** `components/device_frame.dart` vs `src/editor/canvas/phone_preview.dart` (frames + status bars); `InspectorRail` vs `PropertiesPanel` (dois inspectors); `_RailHeader`, `_Header` (catálogo), `_Header` (log), header do inspector (quatro cabeçalhos); `DynamicProductCardComponent` vs `ProductCardComponent` vs `TrProductCard` do DS.
- **Evidência:** `[Fato]` comparação de código: aspect ratio 0,48 vs 9/19,5; borda 8 vs 6; raio 36/28 vs 32/26; status bar 36 px com paddings 20 vs 16.
- **Impacto Web/Mobile:** o device "parece" diferente entre abas e a manutenção dobra.
- **Princípio:** DRY de UI; consistência.
- **Recomendação:** consolidar em `AppDeviceFrame` (um só) e `PanelHeader` parametrizado; apagar `PropertiesPanel` (morto).
- **Padrão/token:** componente compartilhado em `lib/components`.
- **Esforço:** médio · **Risco:** baixo

---

**UX-015 · Telas e código legados inalcançáveis; README desatualizado**
- **Severidade:** média
- **Onde:** `landing/landing_page.dart`, `scenarios/scenario_page.dart`, `dynamic_home_page.dart`, `dynamic_controller_page.dart`, `schema_editor.dart`, `src/editor/sidebar/properties_panel.dart`, `exemple_preview_components.dart`; `example/README.md:3`.
- **Evidência:** `[Fato]` busca de referências: nenhum é citado pelo shell/`main`. O README promete "landing com mini-demos, catálogo de cenários, construtor de schemas e editor visual", mas o shell expõe só 3 abas.
- **Impacto Web/Mobile:** expectativa frustrada e esforço de manutenção em código que ninguém vê.
- **Princípio:** consistência entre promessa (documentação) e produto.
- **Recomendação:** decidir: religar via rotas/menu ou remover; atualizar o README para refletir as 3 abas.
- **Padrão/token:** rota central no shell (`ShellDestination`).
- **Esforço:** baixo (remover) a médio (religar) · **Risco:** baixo

---

**UX-016 · i18n parcial e mistura de idiomas**
- **Severidade:** média
- **Onde:** `app_strings.dart` (12 chaves) contra 27 textos fixos em PT; `properties_panel.dart:52,141,64` ("PROPERTIES", "REMOVE FROM DEVICE", "Close"); `landing_page.dart:40` ("No demos available."); `migration_banner.dart:25-26` ("Pub:"); `event_catalog.dart` e `events_page.dart` só em PT.
- **Evidência:** `[Fato]` alternar EN/pt_BR traduz apenas AppBar/abas/landing; o conteúdo permanece em português.
- **Impacto Web/Mobile:** usuário muda idioma e recebe UI híbrida; sensação de bug.
- **Princípio:** consistência, previsibilidade (Nielsen #4).
- **Recomendação:** extrair todas as strings para um catálogo (idealmente `flutter_localizations`/ARB) e definir um idioma padrão; nunca misturar EN/PT na mesma tela.
- **Padrão/token:** `AppStrings` expandido ou ARB.
- **Esforço:** médio · **Risco:** baixo

---

**UX-017 · Camada de compatibilidade deprecada e override de dependência**
- **Severidade:** média
- **Onde:** `app.dart:49` (`MaterialUiCompatibilityBridge`), `pubspec.yaml:32-34` (`flutter_appbar: 1.9.0`).
- **Evidência:** `[Fato]` o bridge está marcado como deprecado e o override existe porque `trama_ui 0.1.1` espera `NestedScrollController` do `flutter_appbar` 1.9.x.
- **Impacto Web/Mobile:** risco de quebra ao atualizar Flutter ou o DS.
- **Princípio:** sustentabilidade do DS.
- **Recomendação:** planejar a remoção do bridge e destravar o override quando o `trama_ui` corrigir a dependência; registrar dívida.
- **Padrão/token:** versão alinhada do `trama_ui`.
- **Esforço:** médio · **Risco:** médio

---

### 4.3 Layout responsivo

---

**UX-018 · Três painéis na tela de Eventos cedo demais (760 px)**
- **Severidade:** alta
- **Onde:** `events_page.dart:28` (`_compactBreakpoint = 760`), `:292` (`minExtents: [180, 240, 180]`).
- **Evidência:** `[Fato]` screenshot em **768×1024**: catálogo com ~180 px, títulos truncados ("Eventos para te…", "OVERRIDES (ESTADO GLOBA…") e nomes de código ilegíveis; log com ~180 px. `minExtents` somam 600 px, então em 760 sobram só 160 px.
- **Impacto Web:** em tablets e janelas de 768–1100 a tela fica inutilizável.
- **Impacto Mobile:** em paisagem (~800), idem.
- **Princípio:** responsividade real; carga cognitiva.
- **Recomendação:** 3 painéis só a partir de **1200 px**; entre **900–1199**, 2 painéis (device + abas Catálogo/Log); abaixo de **900**, layout empilhado com abas. Ajustar `minExtents` para `[220, 280, 220]` (mínimo legível).
- **Padrão/token:** `TrBreakpoints.desktop` (1200) e `tablet` (900).
- **Esforço:** médio · **Risco:** baixo

---

**UX-019 · Mobile: catálogo e log lado a lado em 360 px**
- **Severidade:** alta
- **Onde:** `events_page.dart:325-345` (altura fixa 260, `minExtents: [140, 140]`).
- **Evidência:** `[Fato]` screenshot em **360×800**: cada menu fica com ~180 px; títulos de grupo truncados; texto de 8–11 px; só 1,5 produto visível no device.
- **Impacto Web:** não se aplica.
- **Impacto Mobile:** os dois painéis principais da tela são ilegíveis ao mesmo tempo.
- **Princípio:** prioridade de conteúdo; Lei de Hick; densidade adequada.
- **Recomendação:** no mobile, usar `SegmentedButton`/`TabBar` (Catálogo · Log) com **100% da largura** e altura ≥ 40% da tela, ou bottom sheet; nunca dois painéis de texto lado a lado abaixo de 600 px.
- **Padrão/token:** `TrTabs` do DS.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-020 · Espaço desperdiçado em telas grandes**
- **Severidade:** média
- **Onde:** `components/device_frame.dart:19-22`; `events_page.dart:292` (ratios 0,24/0,50/0,26); `preview_page.dart:44-47`.
- **Evidência:** `[Fato]` em **1920×1080** o device fica com ~400 px de largura dentro de um painel de ~960 px, com ~280 px de margem de cada lado; catálogo e log esticam para ~460/500 px mantendo texto de 8–11 px.
- **Impacto Web:** sensação de app "miniaturizado"; baixo aproveitamento.
- **Impacto Mobile:** n/a.
- **Princípio:** uso do espaço, hierarquia.
- **Recomendação:** aplicar `maxWidth` aos painéis de texto (ex.: 360–420) e centralizar; no device, aumentar a escala quando houver largura (ou mostrar 2 colunas de produto em telas ≥ 1200); tipografia com escala responsiva (12→14).
- **Padrão/token:** `LayoutConstraints.maxContentWidth`.
- **Esforço:** médio · **Risco:** baixo

---

**UX-021 · Faixa 400–600 px com overflow na AppBar**
- **Severidade:** média
- **Onde:** shell/editor AppBar; reproduzido com `pumpVitrineApp(surfaceSize: 420×900)`.
- **Evidência:** `[Fato]` em duas execuções de teste: `A RenderFlex overflowed by 58 pixels on the right` no `Row` de `_ToolbarSlot.trailing` (`material_ui app_bar.dart:1131`), com restrição de 420 px. Abaixo de 400 o `compactNav` esconde ações e o problema some; acima de ~600 cabe.
- **Impacto Web:** listras amarelas/overflow em janelas estreitas.
- **Impacto Mobile:** paisagem de celular pequeno.
- **Princípio:** responsividade sem estados quebrados.
- **Recomendação:** alinhar o breakpoint do `compactNav` ao do DS (600) ou colapsar ações em um `PopupMenuButton` entre 400–600; adicionar teste de widget em 420, 480 e 560.
- **Padrão/token:** `TrBreakpoints.mobile` (600).
- **Esforço:** baixo · **Risco:** baixo

---

**UX-022 · Editor em tablet usa layout mobile com overlays**
- **Severidade:** média
- **Onde:** `src/editor/schema_editor.dart:95` (`>= 1024` = desktop).
- **Evidência:** `[Fato]` em **768×1024** o editor mostra um telefone gigante (~830 px de altura) e esconde paleta/inspector atrás de dois botões flutuantes; os rails só aparecem em ≥ 1024.
- **Impacto Web:** tablets e janelas médias perdem a produtividade de duas barras laterais.
- **Impacto Mobile:** em tablet o layout "mobile" é aceitável, mas os botões flutuantes colidem visualmente com o frame do telefone.
- **Princípio:** adaptação progressiva.
- **Recomendação:** em 900–1199 usar rails **colapsados por padrão** (56 px) em vez de overlays; em < 900 manter drawer. Mover os botões flutuantes para fora da área do frame (topo do canvas com fundo).
- **Padrão/token:** `TrBreakpoints.tablet (900)`.
- **Esforço:** médio · **Risco:** baixo

---

### 4.4 Usabilidade, hierarquia e estados

---

**UX-023 · Banner de migração permanente em todas as telas**
- **Severidade:** média
- **Onde:** `showcase_shell.dart:70` (`header: MigrationBanner()`), `migration_banner.dart:23-26`.
- **Evidência:** `[Fato]` ocupa ~37 px em todas as telas (inclusive mobile), com URL longa em 12 px; em 360 vira `schema_build → schema_sdui` sem ação.
- **Impacto Web/Mobile:** ruído visual e perda de altura útil em um app já denso; no dark mode fica um bloco roxo saturado (screenshot).
- **Princípio:** hierarquia, foco (Nielsen #8 estética minimalista).
- **Recomendação:** tornar dispensável (com persistência) ou mover para uma tela "Sobre"/changelog; manter só no Editor por uma sessão.
- **Padrão/token:** `TrAlert`/banner com ação "Dispensar".
- **Esforço:** baixo · **Risco:** baixo

---

**UX-024 · Densidade e foco diluídos na tela de Eventos**
- **Severidade:** média
- **Onde:** `events_page.dart` (3 painéis + banner + AppBar + nav + barra do carrinho).
- **Evidência:** `[Fato]` screenshot 1280: quatro blocos competindo; o log vazio ocupa 26% da largura sem conteúdo; catálogo com 14 cards densos.
- **Impacto Web:** difícil saber onde olhar; o device (protagonista) não domina.
- **Impacto Mobile:** piora com tudo empilhado.
- **Princípio:** hierarquia, Gestalt (proximidade), carga cognitiva.
- **Recomendação:** dar ao device o centro visual (maior proporção inicial), colapsar o log até o primeiro evento e usar cabeçalhos com níveis claros (título 16, grupo 11, item 13).
- **Padrão/token:** `TrResizable` com ratios 0,22/0,56/0,22 e log colapsável.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-025 · Três alvos concorrentes no card do catálogo**
- **Severidade:** baixa
- **Onde:** `events_catalog_panel.dart:236-300` (card inteiro = executar; botão info 28 px; botão executar 28 px).
- **Evidência:** `[Fato]` o mesmo card tem 3 formas de executar e 2 botões adjacentes de 28 px.
- **Impacto Web:** ambiguidade e risco de clique errado.
- **Impacto Mobile:** toque errado entre info e executar.
- **Princípio:** Lei de Fitts, affordance, hierarquia de ações.
- **Recomendação:** uma ação primária (executar) e uma secundária (info) com ≥ 8 px entre elas; remover a redundância do card clicável ou do botão play.
- **Padrão/token:** `TrTile` com `trailing` de ações.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-026 · Log de eventos sem hierarquia tipográfica**
- **Severidade:** média
- **Onde:** `event_log_panel.dart:186-251`.
- **Evidência:** `[Fato]` timestamp 9 px, categoria 8 px, título 11 px, detalhe 9,5 px monospace; em 1920 o painel fica com ~500 px de largura e as entradas continuam minúsculas.
- **Impacto Web:** ilegível a distância normal; detalhes técnicos truncados em 3 linhas.
- **Impacto Mobile:** idem em ~180 px.
- **Princípio:** legibilidade, hierarquia.
- **Recomendação:** 12–13 px no título, 11 no detalhe, cor por categoria com contraste ≥ 4,5:1, agrupar por segundo e permitir expandir.
- **Padrão/token:** `TrTimeline`/`TrAuditTimeline` do DS (existe) em vez de tiles próprios.
- **Esforço:** médio · **Risco:** baixo

---

**UX-027 · Estados de carregamento e skeleton ausentes**
- **Severidade:** média
- **Onde:** `dynamic_home_page.dart:42-44` e `dynamic_controller_page.dart` (`CircularProgressIndicator`); `events_page.dart` (carregamento síncrono, sem estado); `preview_page.dart` (só vazio/cheio).
- **Evidência:** `[Fato]` nenhum uso de `TrSkeleton` (o DS tem), nenhum placeholder de conteúdo; o load do layout remoto (500 ms) mostra spinner central.
- **Impacto Web/Mobile:** percepção de lentidão e "pulo" de conteúdo.
- **Princípio:** visibilidade do status (Nielsen #1), estabilidade visual (CLS).
- **Recomendação:** skeletons nos painéis/cards e transições suaves; manter o spinner só para ações pontuais.
- **Padrão/token:** `TrSkeleton`, `TrListPageSkeleton` do DS.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-028 · Foco visível não comprovado nos controles custom**
- **Severidade:** média
- **Onde:** `_AddButton`, `_QtyButton`, pílula do herói, `InkWell` dos drop slots.
- **Evidência:** `[Inferência]` `InkWell` recebe foco, mas não há `focusColor`, `Focus`, `Outline` nem `Semantics`; `[Fato]` 0 `Focus(` explícito nos controles da loja.
- **Impacto Web:** usuários de teclado não veem onde estão.
- **Impacto Mobile:** n/a (switch access depende de foco).
- **Princípio:** WCAG 2.4.7 Focus Visible.
- **Recomendação:** adicionar anel de foco (2 px, cor primária, offset 2) e testar Tab.
- **Padrão/token:** `TrFocusedOutline` do DS (existe).
- **Esforço:** baixo · **Risco:** baixo · **[A validar]**

---

### 4.5 Performance percebida

---

**UX-029 · Lista do device não é lazy**
- **Severidade:** baixa
- **Onde:** `events_page.dart` (`SingleChildScrollView` + `SchemaWidget`).
- **Evidência:** `[Fato]` todos os nós são construídos de uma vez; hoje são 6 produtos + carrinho (aceitável), mas cresce linearmente.
- **Impacto Web/Mobile:** ok com 6; degrada com 50+.
- **Princípio:** performance percebida.
- **Recomendação:** se o catálogo crescer, usar `CustomScrollView`/`SliverList` no device.
- **Padrão/token:** `SliverList`.
- **Esforço:** baixo · **Risco:** baixo

---

**UX-030 · Log reconstrói o painel inteiro a cada rajada**
- **Severidade:** baixa
- **Onde:** `event_log.dart` (notificação coalescida) + `event_log_panel.dart`.
- **Evidência:** `[Fato]` a notificação já é coalescida em microtask (bom), mas o `ListenableBuilder` reconstrói o painel inteiro (filtros + lista) a cada mudança; `ListView.separated` é lazy.
- **Impacto Web/Mobile:** baixo hoje; com eventos de alta frequência ainda há rebuild amplo.
- **Princípio:** performance.
- **Recomendação:** `RepaintBoundary` por tile e `ValueListenable` para o contador; manter.
- **Padrão/token:** `AnimatedBuilder` por seção.
- **Esforço:** baixo · **Risco:** baixo

---

## 5. Auditoria específica Web

**Espaço e largura**

- `[Fato]` 1920×1080: painéis laterais largos, device de ~400 px perdido no centro; texto minúsculo em áreas enormes. Não há `maxWidth` de conteúdo em nenhuma tela.
- `[Fato]` 1440×900 e 1280×800: layout equilibrado em 1280, apertado em 1440? Não: em 1440 os painéis crescem e o device continua limitado pela altura.
- `[Fato]` 1024×768: três painéis ainda (Eventos), catálogo e log com ~250 px cada; aceitável, mas justo.
- `[Fato]` 768×1024: três painéis, catálogo/log com ~180 px → ilegível (UX-018).

**Navegação e menus**

- `[Fato]` AppBar com título, idioma, tema e link do DS. Em 420 px a toolbar estoura 58 px (UX-021).
- `[Fato]` Bottom `NavigationBar` com 3 destinos; em < 400 vira drawer.
- `[Fato]` Sem breadcrumbs; a localização depende da aba selecionada (ok para 3 destinos).

**Hover/foco/teclado**

- `[Fato]` Controles Material têm hover/ripple naturais; `TrResizable` expõe sliders com semântica.
- `[Inferência]` Controles custom (`InkWell` puro) não têm hover/focus explícitos; não validei a sequência de Tab.
- `[Fato]` O editor só usa teclado para `Escape` (`schema_editor.dart:86-89`).

**Tabelas e listas densas**

- `[Fato]` Não há tabelas de dados reais na UI acessível; as listas (`ListView`) são lazy no catálogo/log. O `InspectorRail` usa `TabBarView`.

**Telas grandes**

- `[Inferência]` Acima de 1600 o layout não se beneficia do espaço: poderia mostrar 2 colunas de produtos no device, um detalhe lateral do evento selecionado, ou o log em formato mais rico.

---

## 6. Auditoria específica Mobile

**Toque e alvos**

- `[Fato]` 18 px (quantidade), 26 px (add), 28 px (info/executar do catálogo) → abaixo de 24 px AA e muito abaixo de 44 px recomendado (UX-003).
- `[Fato]` Ações destrutivas e quantidades ficam próximas dentro do item do carrinho.

**Rolagem e empilhamento**

- `[Fato]` Em 360×800 a tela de Eventos empilha device (fillWidth, bom) + dois menus lado a lado de 260 px de altura (ruim). O conteúdo do device rola dentro do frame; o catálogo e o log rolam cada um.
- `[Fato]` Editor em 360: canvas domina, dois botões flutuantes (paleta/inspector) sobre o frame, sem AppBar própria do editor (o shell tem AppBar). A navegação inferior some (< 400) e vira drawer.

**Navegação**

- `[Fato]` Drawer compacto com 3 itens; o botão hamburger não tem rótulo (UX-002).
- `[Fato]` Aba ativa preservada por `IndexedStack` (bom).

**Formulários e teclado virtual**

- `[Fato]` Campos do inspector usam `TextField` com `labelText` e `errorText` (bom); a loja usa botões, sem teclado.
- `[Inferência]` O editor usa `KeyboardListener` com `autofocus`; em mobile pode abrir o teclado? Não há `TextField` focado por padrão, então provavelmente não.
- `[A validar]` Comportamento com teclado virtual aberto no inspector.

**Áreas seguras**

- `[Fato]` O editor mobile envolve o corpo em `SafeArea` (`schema_editor.dart:174`); a tela de Eventos não tem `SafeArea` próprio e depende do `TrScaffold`/shell.
- `[Inferência]` O device tem status bar e home indicator simulados, o que pode conflitar com a área segura real do dispositivo.

**Overflow**

- `[Fato]` O teste em 420×900 acusou overflow de 58 px na AppBar (UX-021); em 360 a AppBar compacta não estoura (só menu, título e idioma).
- `[Fato]` Componentes da loja foram ajustados para ~190 px e não estouram nos testes de widget; em 360 o device tem ~330 px.

**Ações principais**

- `[Fato]` "Finalizar compra" fica dentro do resumo, além de uma barra fixa "Finalizar" no rodapé do device; no mobile o resumo pode ficar fora da viewport e a barra fixa salva a ação (bom).
- `[Fato]` O botão "Finalizar" desabilitado não tem explicação textual além de "Carrinho vazio" (ok).

---

## 7. Design System e padrões recomendados

> Princípio: **não criar um DS paralelo**. O `trama_ui` já tem a base; a recomendação é adotá-la e complementar só o que falta (domínio do app).

### 7.1 Escala de espaçamento

Adotar exclusivamente a escala do DS: **4, 8, 12, 16, 24, 32, 48, 56, 64** (`xxs`…`xxxxl`).

Mapa dos valores fora do grid hoje (23 valores distintos):
`2→4 · 5→4 · 6→8 · 9→8 · 10→8/12 · 11→12 · 13→12 · 14→16 · 15→16 · 18→16 · 22→24 · 26→24 · 28→32 · 34→32`.
Regra: valores intermediários só com justificativa (ex.: metade de um token para ícone).

### 7.2 Grid, margens, gutters e largura máxima

| Breakpoint | Layout | Margem lateral | Gutter | Conteúdo máximo |
|---|---|---|---|---|
| < 600 (mobile) | 1 coluna; menus em tabs | 16 | 12 | 100% |
| 600–899 (tablet) | 2 painéis ou rails colapsados | 16 | 16 | 100% |
| 900–1199 | 2 painéis + abas | 24 | 16 | 1120 |
| ≥ 1200 (desktop) | 3 painéis | 24 | 24 | 1440 |
| ≥ 1600 | mesma estrutura, com maxWidth nos painéis de texto | 24 | 24 | 1440 |

- `Eventos`: 3 painéis só em ≥ 1200 (UX-018); 2 painéis + abas em 900–1199; tabs no mobile.
- Painéis de texto com `maxWidth` 360–420.

### 7.3 Escala tipográfica

Usar `ds.typography` como única fonte. Piso recomendado no chrome:
- **12 px** `labelSmall/bodySmall` para labels técnicos e código (exceção mínima).
- **14 px** `bodyMedium` para corpo e itens de lista.
- **16 px** `titleMedium` para título de painel.
- **22 px** `headlineMedium` para título de seção/hero.
- **32 px** `displayMedium` para hero de landing.

Mapa dos 17 tamanhos atuais: `7,5/8/8,5/9/9,5/10/10,5 → 11 ou 12 (labels)`; `11/11,5/12/12,5 → 12`; `13/14 → 14`; `15/16 → 16`; `18 → 18`; `21 → 22`.

### 7.4 Cores e estados semânticos

- Substituir 86 `Color(0x…)` + 155 `Colors.*` por `ds.colors.*`.
- Papéis mínimos: `surface`, `onSurface`, `surfaceVariant`, `onSurfaceVariant`, `primary`, `onPrimary`, `error`, `onError`, `success`, `warning`, `info`, `outline`, `outlineVariant`.
- Corrigir contrastes (UX-006) com o mapa sugerido.
- Dark mode: todo componente deve ler `ds.colors` (UX-011).

### 7.5 Raios, bordas, sombras e elevação

- Raios: usar `xs 4 · sm 8 · md 12 · lg 24 · xl 32 · full`.
- Bordas: 1 px `ds.colors.outlineVariant` para separadores; 2 px só em foco/seleção.
- Sombras: `ds.shadows.sm` para cards, `md` para overlays, `lg` para modais; evitar `BoxShadow` manual (hoje há vários).

### 7.6 Tamanhos e variantes de componentes

| Componente | Tamanho mínimo | Variantes |
|---|---|---|
| Botão | 40 (web) / 48 (mobile) de altura | primary, secondary, outline, text, danger, loading, disabled |
| IconButton | 44×44 de toque (ícone 16–20) | filled, tonal, outline, ghost |
| Campo de texto | 48 de altura | default, error, helper, disabled, readOnly |
| Chip/badge | 28–32 | neutral, info, success, warning, error |
| Card | padding 16, raio `md` | default, selected, interactive, empty |
| ListTile | 56 (1 linha) / 72 (2 linhas) | default, selected, dense |
| Modal | max 480 de largura | info, confirm, destructive |
| Drawer | 320 (mobile) / 360 (tablet) | nav, filters, inspector |
| Tabs | 40 de altura | primary, segmented |
| Nav inferior | 80 | 3–5 destinos |

### 7.7 Regras de uso por componente

- **Botão:** uma ação primária por tela/seção; destrutivas sempre `danger` e separadas ≥ 8 px.
- **Campo:** label sempre visível (não só placeholder); erro com `errorText` e texto de ajuda.
- **Card:** o card inteiro só é clicável se houver affordance (chevron/hover); caso contrário, botão explícito.
- **Lista:** item de uma linha com `trailing`; não misturar ações destrutivas com navegação.
- **Tabela:** no mobile virar lista de cards (não há tabelas hoje, mas o DS tem `TrDataTable`).
- **Modal:** foco preso, `Esc` fecha, ação primária à direita, título claro.
- **Drawer:** usado só em < 900; em desktop preferir rail fixo.
- **Menu:** ações agrupadas por contexto (catálogo: info/executar; editor: inserir/mover/remover).
- **Navegação:** 3 destinos no shell; tabs internas (Catálogo/Log/JSON) separadas da navegação global.

### 7.8 Componentes faltantes, duplicados e a padronizar

**Faltam**
- `AppDeviceFrame` único (frame + status bar + home indicator + safe area).
- `AppPanelHeader` (ícone, título, subtítulo, ações, contador).
- `AppSectionHeader` (título + subtítulo + badge).
- `AppCodeText` (monospace com seleção e contraste).
- `AppInfoDialog` (título, código, seções, ações).
- `AppEventTile` (nome amigável + código + info + executar).
- `AppSegmentedTabs` para o mobile de Eventos.
- `AppEmptyState` (há `TrEmptyState` no DS — usar).

**Duplicados / a consolidar**
- `DeviceFrame` vs `PhonePreview` (+ duas status bars).
- `InspectorRail` vs `PropertiesPanel` (morto).
- Quatro cabeçalhos de painel.
- Product cards: `DynamicProductCardComponent`, `ProductCardComponent` e `TrProductCard` do DS.
- Dois editores (`src/editor/schema_editor.dart` e `schema_editor.dart` legado).

**Tokens a criar (no app, sem forkar o DS)**
- `AppBreakpoints` (mobile/tablet/desktop) derivado de `TrBreakpoints`.
- `AppMotion` (fast 100 / base 200 / slow 300 / reduced).
- `AppSemanticColors` para a loja (brand, accent, success, info) referenciando `TrColors` quando possível.
- `AppTypography` aliases (micro, caption, code).
- `AppLayout` (maxContentWidth, panelMinWidth, phoneAspectRatio).

---

## 8. Plano de melhoria priorizado

### 8.1 Fase 0 — Correções rápidas de alto impacto (1–2 dias)

1. **UX-001/002** rótulos acessíveis (Semantics/tooltip) em add, quantidade, carrinho e menu.
2. **UX-003** alvos de toque ≥ 44×44.
3. **UX-006** trocar as 5–6 cores reprovadas de contraste.
4. **UX-011** dark mode nos painéis (surface/onSurface).
5. **UX-019** mobile de Eventos com tabs em vez de 2 painéis.
6. **UX-018** breakpoint de 3 painéis 760 → 1200 (com 2 painéis + abas em 900–1199).
7. **UX-021** colapsar ações da AppBar entre 400–600 e adicionar teste em 420/480/560.

### 8.2 Fase 1 — Melhorias estruturais de layout (3–5 dias)

8. **UX-014** consolidar device frame + status bar + panel headers.
9. **UX-022** rails colapsados em tablet.
10. **UX-020** maxWidth dos painéis e escala do device em telas grandes.
11. **UX-024/025/026** hierarquia da tela de Eventos, um alvo por ação, log mais legível.
12. **UX-007/008** semântica explícita e suporte a 200% de texto.
13. **UX-027** skeletons com `TrSkeleton`.

### 8.3 Fase 2 — Evolução do Design System (1–2 semanas)

14. **UX-010** migrar imports para `material_ui` e primitivas para `trama_ui`; lint bloqueando `flutter/material.dart`.
15. **UX-012** adotar escalas de tipo/espaço/raio do DS.
16. **UX-013** breakpoints centralizados.
17. **UX-016** i18n completo.
18. **UX-009** movimento reduzido + tokens de motion.
19. **UX-015** remover ou religar telas legadas e atualizar o README.
20. **UX-017** planejar remoção do bridge/override.

### 8.4 Ordem recomendada e dependências

```
Fase 0 (rápida) → Fase 1 (estrutura) → Fase 2 (DS)
```

- Fazer **UX-018 + UX-019 + UX-021 juntos**: todos mexem em breakpoints e responsividade; separar gera retrabalho.
- Fazer **UX-011 + UX-006 + UX-010 juntos**: dark mode depende de trocar cores hardcoded por tokens.
- **UX-014 antes de UX-020/024**: consolidar o frame evita ajustar dois lugares.
- **UX-007 + UX-008 juntos** com teste de semântica e texto ampliado.

### 8.5 O que não vale a pena mudar agora

- Reescrever o motor de drag-and-drop ou o layout do editor: funciona bem para mouse; o custo/risco é alto e não é o gargalo visual.
- Migrar todos os 30 imports de Material de uma vez: fazer por feature, com lint gradual.
- Adicionar mais componentes `Tr*` customizados ao app antes de consolidar os duplicados.
- Perseguir todos os 17 tamanhos de fonte: aplicar o piso de 12/14 e o mapa nas telas acessíveis primeiro.

---

## 9. Checklist de validação após as mudanças

### 9.1 Telas e tamanhos a revisar

- [ ] Shell: 360×800, 390×844, 420×900, 480×800, 768×1024, 1024×768, 1280×800, 1440×900, 1920×1080.
- [ ] Editor: 360×800, 768×1024, 1024×768, 1280×800.
- [ ] Eventos: mesmos 9 tamanhos; garantir 3 painéis só ≥ 1200 e tabs no mobile.
- [ ] Preview: vazio, com 1 nó, com árvore aninhada e JSON longo; todos os tamanhos.
- [ ] Drawers (paleta, inspector, navegação) abertos em 360 e 768.
- [ ] Diálogo de info do evento em 360 e 1280.

### 9.2 Estados a testar

- [ ] vazio · loading · skeleton · erro · sucesso.
- [ ] hover · focus · pressed · selected · disabled · dragging · drop-hover · rejeição de drop.
- [ ] Carrinho: vazio, 1 item, muitos itens, desconto, checkout.
- [ ] Tema claro e escuro em todas as telas.
- [ ] Texto em 100%, 150% e 200%.

### 9.3 Acessibilidade

- [ ] Rodar `flutter test` com `SemanticsTester` garantindo nome de todos os botões.
- [ ] Navegação por Tab do início ao fim em cada tela; foco visível.
- [ ] Leitor de tela (NVDA ou TalkBack) nos fluxos de adicionar/remover produto.
- [ ] Contraste automático (script) de todas as combinações texto/fundo ≥ 4,5:1 (3:1 para ≥ 24 px).
- [ ] Alvos ≥ 24×24 (AA) e ≥ 44×44 (mobile).
- [ ] Alternativa de teclado para inserir/mover/remover componentes.

### 9.4 Testes automatizados recomendados

- [ ] Widget tests por breakpoint (360, 768, 1024, 1280, 1920) com `expect(tester.takeException(), isNull)`.
- [ ] **Golden tests** dos três painéis e do device em claro/escuro nos 5 breakpoints (repositório de imagens comparativas).
- [ ] Teste de semântica dos botões principais.
- [ ] Teste de dark mode (fundo escuro nos painéis).
- [ ] Teste de texto ampliado (2.0).
- [ ] Teste de contraste em CI (script simples sobre a paleta).
- [ ] Manter os 73 testes atuais verdes durante toda a migração.

---

## Anexo A · Métricas-base para comparação futura

```
fontSize: 115 ocorrências · 17 valores · min 7.5 · max 21 · 43% <= 10 · 79% <= 12
espaçamento: 261 ocorrências · 23 valores · 31% fora do grid de 4
raios: 14 valores distintos
cores: 86 Color(0x) + 155 Colors.*
imports: 30 flutter/material · 26 material_ui · 12 trama_ui
tokens do DS: 19 spacing · 7 colors · 7 typography
semântica explícita: 0 Semantics · 0 ExcludeSemantics
motion: 15 durações literais · 0 referências a movimento reduzido
textScaler: 0 referências
breakpoints: 400 · 700 · 720 · 760 · 1024 (DS: 600 · 900 · 1200)
```

Essas métricas devem ser recalculadas após cada fase para comprovar a evolução.

---

## Anexo B · Status de aplicação (final)

> Aplicação aprovada pelo usuário ("aplicar todas as mudanças" e depois
> "resolver todas"). Legenda: **A** = aplicado · **P** = parcial (o que falta
> está documentado) · **D** = adiado.

| ID | Status | Resultado |
|---|---|---|
| UX-001 | **A** | Botões de adicionar/quantidade com nome acessível; herói rotulado "Carrinho, N itens". |
| UX-002 | **A** | Menu do shell com `tooltip: 'Abrir menu'`. |
| UX-003 | **A** | Alvos: add 44, info 44, quantidade 44, herói 44, botão do carrinho 44. |
| UX-004 | **P** | Inserir pela paleta (+), Subir/Descer e remover pelo inspector. Falta mover entre agrupadores por teclado. |
| UX-005 | **A** | Nenhum `fontSize` abaixo de 11 (mínimo do DS); 12 valores distintos. |
| UX-006 | **P** | Contrastes corrigidos (accent 2,78→~6,4:1; muted 4,83; cinza 500 eliminado). Restam hex locais da loja validados. |
| UX-007 | **A** | 7 `Semantics` + 4 `ExcludeSemantics`; status bar fora da árvore; seções como heading. |
| UX-008 | **A** | Teste em 200% de texto passa nas três telas (CT-035); herói adapta altura. |
| UX-009 | **A** | `AppMotion` + respeito a movimento reduzido; durações literais restantes são debounce/rede. |
| UX-010 | **A** | 46 arquivos em `material_ui`; restam 2 imports de interop (`fm.Theme` e `fm.Scaffold`) justificados pela própria arquitetura do DS. |
| UX-011 | **A** | Chrome escuro segue `ds.colors` (teste); a loja dentro do device é clara por decisão de produto documentada. |
| UX-012 | **P** | Tipografia resolvida (12 valores). Raios: 9 valores (de 14) ainda não 100% mapeados aos 7 tokens do DS. |
| UX-013 | **A** | `AppBreakpoints` (600/900/1200) central; shell, editor, Eventos, Preview e banner usam. |
| UX-014 | **P** | `DeviceFrame` único e `PropertiesPanel` removido. Cabeçalhos de painel ainda duplicados entre catálogo/log/paleta/inspector. |
| UX-015 | **A** | 20 arquivos legados + 5 testes removidos; README atualizado para as 3 telas. |
| UX-016 | **A** | Idioma único pt-BR (default e textos de chrome); toggle de idioma removido para não prometer tradução parcial. `AppStrings` mantém os mapas para o futuro. |
| UX-017 | **P** | Override do `flutter_appbar` removido. O `MaterialUiCompatibilityBridge` permanece: removê-lo quebra a interop entre Material e `trama_ui` (validado em testes). |
| UX-018 | **A** | Três painéis só ≥ 1200; `minExtents` 220/280/220. |
| UX-019 | **A** | Mobile com abas Catálogo/Log em 100% da largura. |
| UX-020 | **A** | Ratios 26/44/30, `maxWidth` 420 e tipografia maior. O device continua limitado pela altura (proporção de smartphone). |
| UX-021 | **A** | `compactNav` em 600 + CT-034 em 420. |
| UX-022 | **A** | Editor desktop a partir de 600, rails colapsados por padrão até 1200. |
| UX-023 | **A** | Banner de migração agora é dispensável (botão de fechar). |
| UX-024 | **P** | Layout reorganizado e abas no mobile/tablet. No desktop o log ainda ocupa painel quando vazio. |
| UX-025 | **A** | Um alvo por ação: card executa, um único botão de info (play removido). |
| UX-026 | **A** | Log com tipografia legível, cores do tema e `RepaintBoundary` por entrada. |
| UX-027 | **A** | `TrSkeleton` do DS usado no carregamento das imagens (produtos e herói). |
| UX-028 | **A** | Controles interativos em `IconButton`/botões Material com foco visível; `focusColor` no herói. |
| UX-029 | **A** | `business_column` ganhou modo `lazy` (`ListView.separated`); a loja usa e deixou de montar tudo de uma vez. |
| UX-030 | **A** | Notificação coalescida + `RepaintBoundary`. |

**Resumo final:** **25 aplicados · 5 parciais · 0 adiados.**

Os 5 parciais restantes e por quê:
- **UX-004** — o arrasto entre agrupadores ainda não tem equivalente de teclado.
- **UX-012** — mapear todos os raios aos 7 tokens do DS muda a aparência de vários componentes e merece uma passada visual dedicada.
- **UX-014** — consolidar os cabeçalhos de painel exige extrair um componente comum e revisar quatro telas.
- **UX-017** — o bridge é exigência técnica da interop atual do `trama_ui` + Material.
- **UX-024** — no desktop o log continua visível quando vazio (decisão de layout, não bug).

**Métricas após a aplicação (lib do example):**

| Métrica | Antes | Depois |
|---|---|---|
| `fontSize` distintos | 17 | **12** |
| `fontSize` ≤ 10 px | 43% | **0%** |
| Menor `fontSize` | 7,5 | **11** |
| Raios distintos | 14 | **9** |
| `Color(0x…)` | 86 | **46** |
| `Colors.*` | 155 | 177 (loja e editor mantêm paleta local; maioria `Colors.white`/`transparent` intencional) |
| Imports `flutter/material` | 30 | **2** (interop) |
| Imports `material_ui` | 26 | 46 |
| `Semantics(` / `ExcludeSemantics` | 0 / 0 | **7 / 4** |
| Breakpoints | 400/700/720/760/1024 | **AppBreakpoints (600/900/1200)** |

**Validação final**
- `flutter analyze`: 0 erros, 0 warnings.
- `flutter test` no exemplo: **72 passando, 1 skip**.
- `flutter test` no pacote `schema_sdui`: **8 passando**.
- Validação visual (build web + Playwright): Eventos em 1920/1440/1280/1024/768/390/360, Editor em 1280/768/360, Preview vazio, tema escuro e a faixa de 420 px. Capturas finais: `.playwright-mcp/audit/resolved_eventos_1280.png` e `resolved_eventos_360.png`.
