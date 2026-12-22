# Valida o layout demo (2 menus + drag-and-drop + build web).
$ErrorActionPreference = "Stop"
$ExampleRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ExampleRoot

Write-Host "== schema_sdui example: pub get ==" -ForegroundColor Cyan
flutter pub get

Write-Host "== Testes do editor (layout + DnD) ==" -ForegroundColor Cyan
flutter test test/widget/drag_and_drop_editor_test.dart
flutter test test/widget/responsive_editor_test.dart

Write-Host "== Auditoria release (build web) ==" -ForegroundColor Cyan
flutter test test/integration/build_web_release_audit_test.dart

Write-Host "== Pacote schema_sdui (raiz) ==" -ForegroundColor Cyan
Set-Location (Join-Path $ExampleRoot "..")
flutter test

Write-Host ""
Write-Host "OK — demo pronta. Rode: cd example && flutter run -d chrome" -ForegroundColor Green
Write-Host "No app: aba Editor -> Menu 1 arrasta -> device -> seleciona -> Menu 2 abas Componente/JSON"