# Releases no pub.dev (mantenedores)

O **schema_sdui** é distribuído em [pub.dev/packages/schema_sdui](https://pub.dev/packages/schema_sdui). Este guia é para quem publica uma nova versão a partir do repositório.

## Antes de cada release

- [ ] CI verde (`.github/workflows/test.yml` — pacote + testes shell/responsive da vitrine)  
- [ ] `dart analyze --fatal-infos` e `flutter test` na raiz do pacote  
- [ ] `flutter test test/widget/showcase_shell_test.dart` em `example/` (faixa 420–560 px)  
- [ ] `CHANGELOG.md` atualizado (seção da versão)  
- [ ] Bump de `version:` em `pubspec.yaml` (semver)  
- [ ] `README.md` e badges coerentes com a nova versão  
- [ ] `dart pub publish --dry-run` na raiz (respeitar `.pubignore`)

## Escopo publicado

Só o pacote em `lib/`, `test/`, `pubspec.yaml`, `README.md`, `LICENSE`, `CHANGELOG.md`, etc. A pasta `docs/` e parte do `example/` estão em `.pubignore` — **não entram no tarball do pub.dev**.

### Links no `README.md` (pub.dev)

No GitHub, caminhos relativos (`docs/tutorial.md`) funcionam. Na página do **pub.dev**, o leitor só vê o que foi publicado; links relativos para `docs/` ou `example/README.md` **não abrem**. Use URLs absolutas do repositório, por exemplo:

`https://github.com/jheimes-silveira/schema_sdui/blob/main/docs/tutorial.md`

Imagens em `docs/images/` no README da pub: prefira `raw.githubusercontent.com/.../main/docs/images/...`.

A pasta `example/` **não** é publicada como pacote separado; continua no Git e alimenta a [live demo](https://schema-sdui-demo.web.app).

## Publicar

```bash
dart pub publish
```

Após o upload, confira a aba **Versions** e **Documentation** no pub.dev. Faça deploy da vitrine se a demo pública deve refletir a mesma tag.

## Consumo (apps)

```bash
flutter pub add schema_sdui
```

Constraint recomendada: `schema_sdui: ^<major.minor>` alinhada ao `CHANGELOG`.