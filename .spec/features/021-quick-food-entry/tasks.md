# Tasks

- [x] Renomear rótulo e implementar botão/ícone/formulário direto.
- [x] Separar rascunhos e envio sem timer.
- [x] Validar testes/análise e contrato HTTP no Docker Jatobá.
- [x] Inspecionar prévias claro/escuro, gerar APK e verificar assinatura/download.
- [ ] Validar em aparelho físico.

## Evidências — 30/11/2026

Diretório exclusivo `/home/jairomr/builds/babybuddy-for-android/quick-food-20261130`,
Docker `babybuddy-flutter:3.38.3` no Jatobá, ID
`sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
4 CPUs/8 GB para validação/build; backend descartável com 2 CPUs/2 GB.
Flutter 3.38.3/Dart 3.10.1, JDK21, build-tools Android36.0.0.

- Formatação e `flutter analyze`: aprovados, sem problemas.
- `flutter test --no-pub --concurrency=2 --reporter expanded --coverage`:
  **110 aprovados**, 22 condicionais pulados. Testes novos verificam entrada pela
  tela inicial, tipo predefinido, cancelamento/retomada, persistência separada,
  erro sem perda, registro sem timer e conservação da amamentação em andamento.
  Um teste inicial não aguardava redesenho entre digitação e toque em Adicionar;
  espera corrigida e suíte completa reexecutada com sucesso.
- Contrato HTTP `feeding_catalog_api_integration_test.dart` com `API_TEST_URL`
  explícita aprovado: start=end, tipo solid food, notas/porções salvas, timer e
  rascunho de amamentação permanecem. Backend runtime1.0.6 e snapshot da feature020
  somente leitura, SQLite/mídia descartáveis em `/tmp`, sem dados da família.
  Container `babybuddy-quick-food-api-test` removido após validação.
- `quick_food_preview_test.dart` com PREVIEW=true: duas execuções aprovadas,
  quatro PNGs (início/formulário, claro/escuro) inspecionados em390×844.
  Ícone original, título Comida, opções e botão Salvar visíveis.
- Manifesto lib/test conferido entre fontes locais e remotas, SHA256
  `52062f477c7f24ce5bf0819b2996820bf7fdff63d8e6c273d75e8e60cd0f61c5`.
  Logs, imagens e cobertura em `artifacts/quick-food/`.
- Sem alteração/implantação da API, push ou teste físico nesta entrega.

## Entrega

- APK **0.9.1+17**, `artifacts/quick-food/Maria-Morgana-0.9.1.apk`.
- `./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2`: sete testes
  nativos aprovados, zero falhas/erros; XML coletados.
- `flutter build apk --debug --target-platform android-arm64`: aprovado.
- applicationId `org.babybuddy.preview.babybuddy_mobile`, min29/target36 preservados.
- Certificado SHA256 igual ao anterior:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA256 `864c9941aa63e6e5764bd486f1174d48dacf607ddee729d28d1dcccc63dc5d6f`.
- Download LAN HTTP200: <http://192.168.10.1:18765/Maria-Morgana-0.9.1.apk>.
  Alias Maria-Morgana.apk atualizado; versões anteriores preservadas.
- ADB no container sem dispositivos; host sem KVM. Instalação e validação no
  aparelho permanecem pendentes.
