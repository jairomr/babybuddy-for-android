# Tarefas e evidências

- [x] Conferir formulário Flutter, rascunho, envio e modelos/forms atuais da API.
- [x] Confirmar ausência de método e vínculo necessários na API.
- [x] Confirmar ampliação de escopo para o backend.
- [x] Implementar contrato e integração Flutter.
- [x] Validar testes, análise e build no Docker Jatobá.
- [x] Validar contrato HTTP conectado e histórico/edição.
- [ ] Validar visualmente o fluxo normal em Android conectado.
- [x] Entregar APK com assinatura preservada.

## Inspeção inicial em 05/12/2026

Checkout Android limpo antes do trabalho, branch feature/multiplatform-releases.
SSH jatoba respondeu como jairo-Jatoba. A imagem babybuddy-flutter:3.38.3
não está disponível atualmente; será necessário reconstruir a imagem fixada
no Dockerfile. /dev/kvm não está presente. Nenhum teste/build foi executado.

## Implementação autorizada

- [x] Autorização explícita para API recebida e registrada.
- [x] Controles, rascunho e envio Flutter implementados.
- [x] Integração de histórico/edição e compatibilidade de clientes legados.
- [x] Todos os31 catálogos ARB completos (28 idiomas selecionáveis e fallbacks).
- [x] 37 testes direcionados de controles/idiomas aprovados, incluindo claro/escuro.
- [x] Contrato HTTP real passou: sessão, três métodos da mamada, leitura e edição.

Os testes de widgets usam componentes do app; não são demonstração de tela nem
comprovação de interação em dispositivo. ADB no Docker Jatobá: lista vazia;
/dev/kvm ausente. Validação visual do fluxo Android conectado permanece pendente.

Primeira suíte completa encontrou ausência dos novos textos nos outros catálogos;
corrigida. Primeiro teste HTTP usou por engano binding de widgets, que substitui
HTTP por 400; removido desse teste, que então passou com rede real. Logs anteriores
preservados; resultados finais registrados abaixo.

## Resultado final

- Fontes Android:8d08731490c8faa5f3a7cffa98d89fa601a7ba45 +diff desta feature,
  branch feature/multiplatform-releases; sem commit/push nesta tarefa.
- Docker babybuddy-flutter:3.38.3 reconstruído da base fixada no Dockerfile;
  imagem sha256:bf64905da029c4c924a397a5a6608ff2a086c62f44b0b3f4f054d784efeecd93.
- Execução com 4 CPU/8 GiB; análise separada com 2 CPU/4 GiB e UID isolado.
- Suíte completa:273 testes aprovados,60 condicionais ignorados (76s).
  Avisos de hit-test no teste já existente feeding_catalog_widget_test.dart
  ficaram no log; a suíte terminou sem falhas.
- flutter analyze final:sem problemas (15,6s).
- Contrato HTTP final:aprovado em 2s com perfil sintético pt-br.
- Backend:29 unidades,100% nas 134 linhas dos 5 módulos novos e nas 14 linhas
  executáveis alteradas dos módulos existentes;26 integrações em SQLite e 26 em
  PostgreSQL 18. Detalhes na feature056 do backend.
- Build release ARM64:155,6s,40,1MB. Versão3.4.0+43, applicationId
  org.babybuddy.preview.babybuddy_mobile, minSdk29/targetSdk36.
- Certificado SHA256 preservado:
  6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
- APK SHA256:
  f4633824faf19b574e55681b20c070427254569933d374d7d83c83bd3cf1b5a2.
- Download LAN HTTP200 e hash conferidos:
  http://192.168.10.1:18765/babybuddy-3.4.0-expression.apk.
- APK, logs, cobertura Flutter/JSON e manifests SHA256 em
  artifacts/simultaneous-pumping/. Fontes locais e remotos conferidos por hash.

Comandos dentro do container em mobile/:

```sh
flutter pub get
flutter gen-l10n
dart format lib/features/care/journal_field_rules.dart test/simultaneous_pumping*
flutter test --coverage --reporter expanded
flutter test --no-pub --dart-define=API_TEST_URL=http://bb-expression-api:8000 test/simultaneous_pumping_api_integration_test.dart --reporter expanded
flutter build apk --release --target-platform android-arm64
/opt/android-sdk-linux/build-tools/36.0.0/apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
/opt/android-sdk-linux/build-tools/36.0.0/aapt dump badging build/app/outputs/flutter-apk/app-release.apk
```

Análise via tools/app-updates/analyze-isolated-user.sh, no Docker Jatobá.
Containers bb-expression-api e bb-expression-postgres removidos ao terminar;
nenhum serviço preexistente interrompido. Caches e assinatura preservados.

API não implantada em produção. A opção só pode ser ativada após implantação
do backend com migração0060 e permissão de extração. Não houve publicação no
catálogo de atualizações nem teste em aparelho físico.
