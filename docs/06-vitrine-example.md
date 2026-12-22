# 06 — Vitrine (`example/`) e live demo

O motor em si você instala do **[pub.dev](https://pub.dev/packages/schema_sdui)**; a vitrine é o laboratório open source que mostra o motor em ação.

## Live demo (recomendado primeiro)

**URL:** [https://schema-sdui-demo.web.app](https://schema-sdui-demo.web.app)

- **Sem login**, sem `.env`, sem Flutter instalado.  
- Build = `example/build/web` publicado pelo CI na branch `main`.  
- Projeto Firebase: `schema-sdui-demo`.  
- Workflow: [`.github/workflows/firebase-hosting-merge.yml`](../.github/workflows/firebase-hosting-merge.yml).  
- Secret GitHub: `FIREBASE_SERVICE_ACCOUNT_SCHEMA_SDUI_DEMO`.

### Roteiro de 10 minutos

1. **Editor (3 min)** — Paleta → Coluna + Botão + Input → inspector (propriedades e JSON).  
2. **Eventos (5 min)** — `+` no produto → **Desconto 20%** → **Get Stock (Fone)** → **Update Carrinho (ID)** → painel **Log**.  
3. **Preview (2 min)** — Device + JSON do Editor.

**Dicas:** primeiro carregamento web ~5–6 s; redimensione para 430px (mobile) ou 1440px (desktop); tema claro/escuro no chrome do app.

> Material audiovisual e hosting público são **Flutter Web**. O motor roda em mobile nativo; ver [`example/README.md`](../example/README.md) para `flutter run`.

## Rodar local (paridade com online)

```bash
cd example
flutter pub get
flutter run -d chrome
```

Ou build estático:

```bash
flutter build web --release --pwa-strategy=none
python -m http.server 8125 --directory build/web
```

## Três abas

| Aba | Código | Função |
|---|---|---|
| Editor | `lib/src/editor/` | Paleta, DnD, inspector, JSON |
| Eventos | `lib/screens/events/` | Loja + catálogo + log |
| Preview | `lib/screens/preview/` | Export visual |

Registro de componentes: [`custom_app_schema.dart`](../example/lib/components/custom_app_schema.dart).

## Deploy manual

```bash
cd example && flutter build web --release --pwa-strategy=none
cd .. && firebase deploy --only hosting
```

## Testes da vitrine

```bash
cd example
flutter test
```

Inclui `build_web_release_audit_test.dart` (build web + `firebase.json`).

Voltar ao índice: [`docs/README.md`](README.md).