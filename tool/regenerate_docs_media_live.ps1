# Captura PNGs + GIFs da live demo (schema-sdui-demo.web.app).
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

python -m pip install -q -r tool/requirements.txt

$demoUrl = if ($env:VITRINE_URL) { $env:VITRINE_URL } else { "https://schema-sdui-demo.web.app" }

python tool/capture_docs_media.py --url $demoUrl
python tool/build_demo_gif.py docs/images/demo-frames docs/images/demo.gif 720 500 128 schema-sdui-demo.web.app
python tool/build_demo_gif.py docs/images/navegacao-frames docs/images/navegacao.gif 720 450 128 -

Write-Host "Mídia atualizada em docs/images/ a partir de $demoUrl"