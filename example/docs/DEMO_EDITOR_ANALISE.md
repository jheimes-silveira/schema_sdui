# Análise — layout demo do editor (2 menus laterais)

## Viabilidade desta edição

| Aspecto | Avaliação |
|---------|-----------|
| **Arquitetura atual** | O `SchemaEditorState` já centraliza árvore, seleção e `toSchema()` — **viável** sem mudar o motor `schema_sdui`. |
| **Menu 1 (paleta)** | Já existia como sidebar; foi formalizado em `ComponentPaletteRail` + `drag_and_drop/`. |
| **Menu 2 (inspector)** | O antigo `PropertiesPanel` sumia sem seleção; agora `InspectorRail` fica **sempre visível** com abas. |
| **JSON ao vivo** | `JsonSchemaView` já existia na landing; reutilizado na aba **JSON** do menu 2. |
| **Responsivo** | Desktop ≥1024px: dois trilhos fixos. Mobile: drawer esquerdo (menu 1) + endDrawer (menu 2). |
| **Risco** | Edição de propriedades é genérica (`Map` → `TextField`); componentes complexos podem precisar editores dedicados depois. |

## Dicas para aproveitar melhor a demo

1. **Fluxo guiado (30 s):** paleta → arrastar Counter → tocar no device → aba Componente → mudar `count` → aba JSON e mostrar o diff.
2. **Estado vazio:** a área “Solte para montar a tela” no device é o primeiro wow — comece a demo com canvas vazio.
3. **Seleção visível:** o contorno azul no `CanvasNodeRenderer` + inspector à direita reforça o modelo mental “device = fonte da verdade”.
4. **JSON como prova SDUI:** a aba JSON é o argumento de venda: o mesmo payload pode vir do backend.
5. **Próximos incrementos (baixo esforço):**
   - Botão “Copiar JSON” na aba 2.
   - Highlight da linha do nó selecionado no JSON.
   - Presets na paleta (“Hero”, “Lista”) que inserem subárvore pronta.
6. **Evitar:** reintroduzir `super_drag_and_drop` no example — o módulo `lib/drag_and_drop` cobre web/desktop/mobile com APIs nativas.

## Layout implementado

```
┌─────────────┬──────────────────────┬─────────────────┐
│ Menu 1      │   Device (preview)   │ Menu 2          │
│ Componentes │   drag + seleção     │ Inspector       │
│ drag/tap    │                      │ [Componente|JSON]│
└─────────────┴──────────────────────┴─────────────────┘
```

Arquivos principais:

- `lib/src/editor/sidebar/component_palette_rail.dart`
- `lib/src/editor/sidebar/inspector_rail.dart`
- `lib/drag_and_drop/*`
- `lib/src/editor/schema_editor.dart`

## Script de validação

Execute no PowerShell:

```powershell
.\scripts\verify_demo_editor.ps1
```

Ou manualmente:

```bash
cd example
flutter pub get
flutter test test/widget/drag_and_drop_editor_test.dart
flutter test test/widget/responsive_editor_test.dart
flutter test test/integration/build_web_release_audit_test.dart
flutter run -d chrome
```