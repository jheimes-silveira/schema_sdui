# Tema Editorial Papel (vitrine `schema_sdui` example)

Identidade traduzida do estilo LinkedIn «Editorial limpo em papel» para produto, via `trama_ui` **0.1.1**.

## Arquivos

| Papel | Caminho |
|---|---|
| Tema ativo | `lib/theme/editorial_papel_theme.dart` |
| Preset anterior (rollback) | `lib/theme/trama_default_theme.dart` |
| Ligação no app | `lib/app.dart` — `builder` injeta `EditorialPapelTheme` com `fm.Theme` |
| Assinatura | `lib/widgets/editorial/editorial_section_header.dart`, `editorial_highlight_text.dart`, `editorial_media_frame.dart` |

## Paleta (claro)

- Papel `#F4F1EA`, tinta `#121212`, marca-texto `#F5E216`, magenta decor `#E6007E`, magenta acessível `#C4006B`
- Magenta decor **não** em texto essencial sobre papel; links/acentos usam `#C4006B`

## Tipografia

- Noto Serif (títulos) e Noto Sans (corpo) via `google_fonts` exportado por `trama_ui`
- Offline: fallback do sistema quando `GoogleFonts.config.allowRuntimeFetching = false` (testes)

## Rollback

Em `lib/app.dart`, troque `EditorialPapelTheme` por `TramaDefaultTheme.light()` / `dark()` no `builder`.

## Telas já alinhadas (lote 1 + 2)

| Área | Arquivos |
|---|---|
| Shell | `showcase_shell.dart` |
| Eventos | `events_page.dart`, `events_catalog_panel.dart`, `event_log_panel.dart` |
| Editor | `schema_editor.dart`, `component_palette_rail.dart`, `inspector_rail.dart` |
| Preview | `preview_page.dart` |
| Utilitários | `editorial_tab_bar.dart`, `editorial_store_palette.dart`, `widgets/editorial/*` |
| Loja SDUI (device em Eventos) | `ecommerce_store_components.dart` via `EditorialStorePalette` + `EditorialMediaFrame` |
| Imagens (moldura) | `EditorialMediaFrame` — borda tinta, superfície papel, `TrSkeleton`, cantos `sm`/`md`/`lg` |