# Tasks

- [x] Contrato verificado no checkout da API/web, sem alterações nesse projeto.
- [x] Cache do perfil, conversão de meta diária, tela de consulta e cores.
- [x] Análise/testes Docker, contrato HTTP isolado e prévias.
- [x] APK, assinatura e download LAN.
- [ ] Teste de notificações no aparelho físico.

## Validação no Jatobá

- Diretório exclusivo `~/builds/babybuddy-for-android/profile-care-intervals-20261130`.
- Imagem `babybuddy-flutter:3.38.3`, ID
  `sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
  Containers limitados a 4 CPUs/8 GB, backend a 2 CPUs/2 GB.
- `bash tools/flutter/container.sh format`, `flutter analyze` sem problemas;
  `flutter test --no-pub --concurrency=2 --reporter expanded --coverage`:
  **118 testes aprovados**, 31 cenários condicionais não executados nessa chamada.
- `profile_intervals_api_integration_test.dart` com API_TEST_URL explícita:
  aprovado. Salvou perfil sintético nos modos meta diária, intervalo e desligado,
  conferindo os valores usados pelo Android após cada leitura do dashboard.
- Backend descartável1.0.6 com fontes atuais do checkout irmão, revisão-base
  `3e1c6be28ff1f817350677eda866330f3a12ddc3`, montadas somente para leitura.
  SQLite/mídia em /tmp, sem portas públicas, sem banco da família.
  Container removido após coleta de logs. Hashes do contrato nos artefatos.
- Primeira rodada adicional encontrou teste de eventos sem armazenamento falso;
  foi corrigido para injetar armazenamento em memória. Primeira tentativa HTTP
  encontrou colisão de nomes entre crianças sintéticas; fixture passou a usar
  nome único por ID. Nenhuma correção na API ou contorno no cliente.
- `profile_intervals_preview_test.dart` com PREVIEW=true: duas prévias aprovadas
  e inspecionadas, claro/escuro; valores do perfil e permissão separados.
- Manifesto de fontes SHA256:
  `15162edace31cc70b3bfbfc66121ebfa731245776bf31da8423e73fca0620a52`.
  Fontes lib/test locais conferidas contra o manifesto remoto.
- Logs, cobertura, APK e prévias em `artifacts/profile-care-intervals/`.
- Host sem KVM. Teste de entrega de notificação em aparelho permanece pendente.

Comandos executados por SSH (`jatoba`), dentro dos containers no diretório
`/workspace/mobile`:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --no-pub --concurrency=2 --reporter expanded --coverage
flutter test --no-pub --dart-define=API_TEST_URL=http://babybuddy-mobile-api-test:8000 test/profile_intervals_api_integration_test.dart
flutter test --no-pub --dart-define=PREVIEW=true --update-goldens test/profile_intervals_preview_test.dart
(cd android && ./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2)
flutter build apk --debug --target-platform android-arm64
/opt/android-sdk-linux/build-tools/36.0.0/apksigner verify --print-certs build/app/outputs/flutter-apk/app-debug.apk
/opt/android-sdk-linux/build-tools/36.0.0/aapt dump badging build/app/outputs/flutter-apk/app-debug.apk
/opt/android-sdk-linux/platform-tools/adb devices
```

Fontes em bind mount `/workspace`; volumes persistentes babybuddy-flutter-pub,
-gradle, -maven e -sdk; assinatura persistente em `/root/.android`, sem cópia ao
checkout. Contrato HTTP na rede Docker babybuddy-mobile-test. Sem execução local
de Flutter, Gradle, testes ou geração de assets.

## Entrega

- APK **0.11.0+20**, `artifacts/profile-care-intervals/Maria-Morgana-0.11.0.apk`.
- Sete testes nativos aprovados, zero falhas/erros. Build arm64 aprovado.
- Certificado SHA256 preservado:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA256 `d132db39fe55ca2cfec4372ba13d2045ce3a3d39a1f7e111c25cd5f802bc00b0`.
- Download LAN HTTP200: <http://192.168.10.1:18765/Maria-Morgana-0.11.0.apk>.
  Alias Maria-Morgana.apk atualizado; versões anteriores preservadas.
- ADB sem dispositivos. Sem teste físico, implantação da API ou push.
