# Tasks

- [x] Inspecionar contratos existentes e esclarecer antecedência de eventos.
- [x] Implementação e localização.
- [x] Testes/análise/contrato HTTP no Docker Jatobá.
- [x] Prévias claro/escuro e APK assinado.
- [ ] Validação em aparelho físico.

## Validação no Jatobá — 01/12/2026

- Snapshot exclusivo: `~/builds/babybuddy-for-android/weekly-calendar-20261201`.
  Base Git Android b969d8d71da450427d18da7fa07a0c703544ffd5 mais alterações locais;
  manifesto de233 arquivos em `artifacts/weekly-calendar/sources.sha256`, SHA256
  a259aa14693f914aae070379deb8172015cd454b225d98773ab0f79d6e4c02ea.
  Todos conferidos com a cópia remota após a formatação.
- Imagem `babybuddy-flutter:3.38.3`, ID
  sha256:10e5e4b9eec13fa5b1b6c613f30054326b4f2c040f6f8fe26306c54b1992cd2d.
  Containers com4 CPUs/8GiB, caches Pub/Gradle/Maven/SDK persistentes.
- Comandos: `bash tools/flutter/container.sh format`, `flutter analyze`,
  `flutter test --coverage --reporter expanded`,
  `flutter test --dart-define=API_TEST_URL=http://babybuddy-mobile-api-test:8000 test/weekly_calendar_api_integration_test.dart`,
  `flutter test --dart-define=PREVIEW=true --update-goldens test/weekly_navigation_preview_test.dart`,
  `./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2`.
- Análise sem problemas;167 testes Dart/widgets aprovados,43 condicionais
  ignorados na suíte geral (HTTP/prévias são executados separadamente).
  Onze testes nativos aprovados, sem falhas/erros. Cobertura e XML coletados.
- HTTP isolado aprovado: criar evento, carregar semana, mostrar uma hora antes,
  cancelar e retirar alerta; criar/iniciar/finalizar atividade com criança correta.
  Backend sintético em container próprio, SQLite descartável, sem portas públicas
  e sem dados da família. Container/rede removidos após coleta do log.
- Dez prévias claro/escuro inspecionadas: Hoje/idade/evento, atalhos de atividades,
  Resumo, Diário combinado e calendário semanal. Após ajuste visual dos atalhos,
  análise e sete testes pertinentes passaram novamente, incluindo troca de criança,
  idade atualizada, criação de botão e início com child_id correto; prévias refeitas.
- A validação encontrou descarte prematuro do controlador ao fechar o formulário
  de nova atividade. Campos passaram a usar estado local com onChanged, permitindo
  que o Flutter gerencie o controlador até o fim da transição.
- Fontes formatados retornaram ao checkout. `git diff --check` sem problemas.
- Logs: `artifacts/weekly-calendar/validation-final.log`, `build-final.log`,
  `api-server.log`, `native-results/`, `previews/`, `lcov.info`.
- Sem dispositivo Android nesta execução; KVM ausente no host. Instalação, uso real
  e notificações no aparelho continuam pendentes. Nenhum teste físico inferido.

## Entrega

APK0.15.0+25, label Maria Morgana, applicationId preservado
org.babybuddy.preview.babybuddy_mobile. `flutter build apk --debug
--target-platform android-arm64` concluiu; apksigner conferiu a assinatura
persistente6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
A sessão SSH de build terminou com143 depois de registrar build/assinatura/hash;
a verificação independente no Docker retornou0 (`apk-verification.log`).

SHA256 do APK: b818557cfc6461e93ee831ecdb55e08707d7c41a85ec40f79c20e5ac4d28fcbb.
Cópia local, arquivo publicado e alias Maria-Morgana.apk têm o mesmo hash.
Download LAN HTTP200 confirmado,92535425 bytes:
http://192.168.10.1:18765/Maria-Morgana-0.15.0.apk.
Instalação e validação no aparelho permanecem pendentes.
