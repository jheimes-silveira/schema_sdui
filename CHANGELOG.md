# Changelog

## 0.2.0+2

- App **vitrine** completo em `example/` (antes só em `schema_build/example`), dependendo de `package:schema_sdui`.
- Testes de integração, auditoria de release com `flutter build web --release`, Firebase Hosting e hygiene CT-036/037.

## 0.2.0+1

- Metadados de publicação: README, LICENSE e suíte `test/` espelhada do motor legado.
- Sem alterações de API em relação a 0.2.0.

## 0.2.0

- Renomeação do pacote `schema_build` para `schema_sdui` (migração de nome e exports).
- Bump de SDK Dart para `^3.13.0` e Flutter `>=3.47.0`.
- Base Material migrada para `material_ui`; compatibilidade documentada no README do pacote antigo.
- Vitrine SDUI no app `example/` com landing, cenários guiados e editor responsivo.