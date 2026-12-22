# Ferramentas — documentação e demo

## Instalação (uma vez)

Requisitos: **Python 3.10+**, Flutter SDK (para `flutter build web`).

### Windows (PowerShell)

```powershell
cd schema_sdui
python -m pip install -r tool/requirements.txt
python -m playwright install chromium
```

### Linux / macOS

```bash
cd schema_sdui
python3 -m pip install -r tool/requirements.txt
python3 -m playwright install chromium
```

## Regenerar PNGs e frames (`docs/images/`)

**GIFs** (`demo.gif`, `navegacao.gif`) são capturados em viewport **desktop 1440×900** e exportados com largura **720** px. Screenshots **mobile** (`*-mobile.png`) continuam em 430×932, mas não entram nos GIFs.

1. Build da vitrine web:

```bash
cd example
flutter build web --release --pwa-strategy=none
python -m http.server 8765 --directory build/web
```

2. Em outro terminal, na raiz do pacote:

```bash
python tool/capture_docs_media.py --url http://127.0.0.1:8765
python tool/build_demo_gif.py docs/images/demo-frames docs/images/demo.gif 720 500 128 schema-sdui-demo.web.app
python tool/build_demo_gif.py docs/images/navegacao-frames docs/images/navegacao.gif 720 450 128 -
```

Atalho Windows: `powershell -File tool/regenerate_docs_media.ps1` (faz build + captura se o servidor já estiver rodando na 8765, ou só captura com `-SkipBuild`).

## Scripts

| Arquivo | Função |
|---|---|
| `capture_docs_media.py` | Playwright — screenshots e frames da vitrine Flutter Web |
| `build_demo_gif.py` | Pillow — monta GIF a partir de uma pasta de frames |
| `provision_github_firebase_secret.ps1` | CI Firebase (mantenedores) |
| `regenerate_docs_media.ps1` | Orquestra build web + captura + GIFs |

### Qual URL usar?

| Cenário | Comando |
|---|---|
| **Paridade com produção** (o que o usuário vê hoje) | `powershell -File tool/regenerate_docs_media_live.ps1` |
| **Último código** (antes do deploy Firebase) | `flutter build web` em `example/`, servidor na 8765, `python tool/capture_docs_media.py --local` |
| Atalho local | `powershell -File tool/regenerate_docs_media.ps1 -SkipBuild` (com `http.server` rodando) |

Live demo padrão do script: `https://schema-sdui-demo.web.app`.