# Regenera mídia em docs/images/ a partir do Flutter Web local.
param(
    [string]$Url = "http://127.0.0.1:8765",
    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (-not $SkipBuild) {
    Push-Location (Join-Path $root "example")
    flutter build web --release --pwa-strategy=none
    Pop-Location
    Write-Host "Inicie em outro terminal: cd example/build/web && python -m http.server 8765"
    Write-Host "Depois rode: tool/regenerate_docs_media.ps1 -SkipBuild"
    exit 0
}

python -m pip install -q -r tool/requirements.txt
python tool/capture_docs_media.py --url $Url
python tool/build_demo_gif.py docs/images/demo-frames docs/images/demo.gif 720 500 128 schema-sdui-demo.web.app
python tool/build_demo_gif.py docs/images/navegacao-frames docs/images/navegacao.gif 720 450 128 -
Write-Host "Concluído: docs/images/"