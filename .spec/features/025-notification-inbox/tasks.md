# Tasks

- [x] Contrato atual inspecionado: sem API de inbox ou leitura.
- [x] Persistência nativa, ponte, sino, lista e ação de leitura.
- [x] Análise/testes/prévias no Docker Jatobá.
- [x] APK, assinatura e download.
- [ ] Conferir emissão/retomada e leitura no aparelho físico.

## Ambiente e comandos

- Checkout `feature/flutter-interface`, base `b969d8d71da450427d18da7fa07a0c703544ffd5`,
  preservando as alterações anteriores. Fontes em diretório remoto exclusivo
  `~/builds/babybuddy-for-android/notification-inbox-20261201`.
- Imagem local anterior ausente; recriada pelo Dockerfile versionado, base Flutter
  3.38.3 fixada por digest. Nova imagem `babybuddy-flutter:3.38.3`:
  `sha256:10e5e4b9eec13fa5b1b6c613f30054326b4f2c040f6f8fe26306c54b1992cd2d`.
- Docker no Jatobá, via `ssh jatoba`, containers com4 CPUs/8GB e caches Pub,
  Gradle, Maven e SDK persistentes. Nenhum teste/build/asset gerado localmente.
- Execução em `/workspace/mobile`:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --no-pub --concurrency=2 --reporter expanded --coverage
flutter test --no-pub --dart-define=PREVIEW=true --update-goldens test/notification_inbox_preview_test.dart
(cd android && ./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2)
flutter build apk --debug --target-platform android-arm64
```

- API/web apenas consultadas. Nenhuma escrita em backend ou dados da família.
- Host sem KVM. Teste físico de emissão e leitura continua pendente.

## Evidências

- `flutter analyze`: sem problemas. 120 testes Dart/widgets aprovados, 33
  cenários condicionais não executados na suíte normal.
- Dois cenários de prévia aprovados; quatro imagens (sino/lista em claro/escuro)
  inspecionadas. Os testes de layout existentes também passaram com o novo sino.
- Nove testes nativos Robolectric aprovados, zero falhas/erros: dois novos casos
  cobrem emissão/permissão, duplicidade, leitura sem alterar alarmes, escopo,
  limite/ordem, preservação ao desativar e limpeza no logout.
- Manifesto dos fontes remotos testados (Dart/testes, Android src e pubspec):
  `888ae801f74ab9a0efe29271819c686291eb00ae560d41ba0b84eb1043eb07a5`.
- Ao conferir os hashes, oito arquivos locais já continham mudanças concorrentes
  da feature026 de idiomas, incluindo versionamento0.13.0+22. Foram preservados:
  não foi copiado o snapshot remoto por cima desses arquivos. Esta validação/APK
  refere-se ao snapshot isolado0.12.0+21 da feature025, anterior à integração026.
- Logs, cobertura, relatórios nativos e prévias em `artifacts/notification-inbox/`.

## Entrega

- APK0.12.0+21 arm64 debug, pacote preservado, min29/target36.
- Certificado SHA256 preservado:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA256 `c594fe508652ea78ed86776e9f9ff98a53cca011a1896c896d60e4231b555296`.
- Download LAN HTTP200: <http://192.168.10.1:18765/Maria-Morgana-0.12.0.apk>.
  Entrega versionada; alias genérico preservado devido ao trabalho concorrente026.
- ADB sem dispositivos. Sem validação física, publicação em loja ou push.
