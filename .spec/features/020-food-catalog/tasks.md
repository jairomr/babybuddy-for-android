# Tasks

- [x] Conferir contratos e mecânica atual.
- [x] Implementar catálogo, porções, unidades, avaliações e rascunhos.
- [x] Testar regras, widgets, persistência e contrato HTTP no Jatobá.
- [x] Análise estática, APK e inspeção visual claro/escuro.
- [ ] Validação no aparelho.

## Evidências — 30/11/2026

Execução exclusiva no Docker Jatobá, diretório
`/home/jairomr/builds/babybuddy-for-android/food-catalog-20261130`.
Imagem `babybuddy-flutter:3.38.3`, ID
`sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
Flutter 3.38.3, Dart 3.10.1, JDK 21.0.8, Android build-tools 36.0.0.
Containers com 2–4 CPUs e 2–8 GB; caches Pub/Gradle/Maven/SDK persistentes.

- `dart format`, `flutter analyze`: aprovados, análise sem problemas.
- `flutter test --coverage`: **107 aprovados**, 20 condicionais pulados.
  Depois do ajuste visual das estrelas, teste de interação e análise reexecutados
  e aprovados. A suíte completa anterior está em `full-suite.log`; sua execução
  foi interrompida depois dos testes Dart para incorporar esse ajuste antes do APK.
- `./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2`:
  **7 testes nativos**, zero falhas/erros; XML coletados.
- `flutter test --dart-define=API_TEST_URL=http://babybuddy-mobile-api-test:8000
  test/feeding_catalog_api_integration_test.dart`: contrato HTTP aprovado.
  Refeição com dois alimentos, quantidades kg/mL convertidas, avaliações,
  favoritos por criança, detalhes no Diário, timer consumido e fórmula em mL.
  Uma tentativa anterior tinha mock HTTP do binding Flutter e outra esperava
  número em campo devolvido como string; corrigidos no teste e reexecutados.
- `flutter test --dart-define=PREVIEW=true --update-goldens
  test/feeding_catalog_preview_test.dart`: duas prévias aprovadas e inspecionadas
  em 390×844, claro/escuro. Formulário rolável e Salvar fixo; escolha de tipo e
  método, favoritos, busca, quantidade/unidade e avaliações preservados.
- Backend descartável: runtime `ghcr.io/jairomr/babybuddy:1.0.6` com snapshot atual
  do projeto irmão montado somente para leitura, base Git
  `46f93496fb5b48b0174532930e4c13a27e0a33f0` com alterações locais existentes.
  SQLite/mídia em `/tmp` do container, sem portas publicadas nem volumes de dados
  da família. Fixtures `notes_start.py`, `notes_test_settings.py`, `seed.py`.
  Container `babybuddy-food-api-test` removido após o contrato.
- Revisão Android base `b969d8d71da450427d18da7fa07a0c703544ffd5`, com incrementos
  locais existentes preservados. Manifesto de fontes lib/test conferido entre
  remoto e local, hash `811f948a8655faababd548defa28550cff302499967fb61f944aae6c148996b0`.
  Manifesto Python backend hash
  `a3a7fec837686c0faef22fd62c6cdbf1c96a9d60bd813fa502164cbed31a0c65`.
- Artefatos, manifestos, logs, cobertura e XML em `artifacts/food-catalog/`.
- ADB no container sem dispositivos e host sem KVM: instalação/uso em aparelho
  permanecem pendentes. Não houve alteração/implantação da API/web nem push.

## Entrega

APK **0.9.0+16**, `artifacts/food-catalog/Maria-Morgana-0.9.0.apk`.
Build `flutter build apk --debug --target-platform android-arm64` aprovado.
Identidade `org.babybuddy.preview.babybuddy_mobile`, min29/target36 preservada.
Certificado SHA256 igual à versão anterior:
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
APK SHA256 `8ec1ad1aa4c7685b8d3c8771bfc4789fa910dc6768f61a89e25e65f2510cc37a`.
Download LAN HTTP200: <http://192.168.10.1:18765/Maria-Morgana-0.9.0.apk>.
Alias Maria-Morgana.apk atualizado; versões anteriores preservadas.
