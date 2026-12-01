# Tasks

- [x] Contratos inspecionados e implementação inicial.
- [x] Regra provisória de marcos vencidos comunicada e validação Docker.
- [x] APK assinado e download.
- [ ] Validação no aparelho físico.

## Ambiente e evidências

- Diretório remoto exclusivo `~/builds/babybuddy-for-android/today-alerts-20261201`.
- Imagem Flutter3.38.3 `sha256:10e5e4b9eec13fa5b1b6c613f30054326b4f2c040f6f8fe26306c54b1992cd2d`.
  Containers Flutter com4 CPUs/8GB; backend isolado com2 CPUs/2GB.
- Análise sem problemas. Casos direcionados de alerta e rolagem passaram;
  cuidados rápidos permanecem abaixo dos alertas, exigindo rolagem nos testes.
- Contrato `today_alerts_api_integration_test.dart` aprovado: cria tratamento
  sintético encerrado há35 dias, encontra doses de mais de30 dias atrás, confirma
  uma pela mesma API usada pelo DoseCard e verifica remoção somente daquela dose.
- Backend descartável1.0.6 com snapshot somente leitura do projeto irmão,
  revisão-base `34ac02a00fd1701fd5063f5b6e75609b241e1c55`. SQLite/mídia em /tmp;
  sem portas públicas, sem dados da família. Container e rede exclusivos removidos.
- A rede antiga de testes não existia; foi criada `today-alerts-test-20261201`,
  sem reconfigurar redes/serviços existentes. Imagem de runtime baixada pelo Docker.
- Novas mensagens incluídas em todos os catálogos, preservando os28 idiomas.
- Interpretação de marcos vencidos comunicada; pergunta opcional ainda sem resposta.
- Host sem KVM. Validação de interação no aparelho físico continua pendente.

Comandos dentro do container em `/workspace/mobile`, via SSH `jatoba`:

```sh
flutter gen-l10n
dart format lib test
flutter analyze
flutter test --no-pub --concurrency=2 --reporter expanded --coverage
flutter test --no-pub --dart-define=API_TEST_URL=http://babybuddy-mobile-api-test:8000 test/today_alerts_api_integration_test.dart
flutter test --no-pub --dart-define=PREVIEW=true --update-goldens test/today_alerts_preview_test.dart
(cd android && ./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2)
flutter build apk --debug --target-platform android-arm64
```

## Resultado e entrega

- 155 testes Dart/widgets aprovados;38 cenários condicionais separados/ignorados
  na suíte comum. Contrato HTTP específico aprovado em execução isolada.
- Dez testes nativos aprovados, sem falhas/erros. Análise final sem problemas.
- Quatro prévias finais inspecionadas: intervalos/marcos e dose próxima,
  claro/escuro, com espaçamento entre cards e ações preservadas.
- Fontes locais conferidos com manifesto remoto, SHA256:
  `3cf061728a291a7dc67d51e9c791635527d7066f9eb84a806c517e15e9b1c51c`.
- APK **0.14.0+23**, arm64 debug; min29/target36 e applicationId preservados.
- Certificado SHA256 preservado:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA256 `fa8514101935911dc9128ad9c1f9476db2195cd6ae9516ab9ab8bbe4cb470795`.
- Download LAN HTTP200: <http://192.168.10.1:18765/Maria-Morgana-0.14.0.apk>.
  Alias Maria-Morgana.apk atualizado, versões anteriores preservadas.
- ADB sem dispositivos. Sem teste físico, push, publicação em loja ou alteração
  da API/web. Evidências em `artifacts/today-alerts/`.
- Calendários são lidos desde o primeiro tratamento, sem truncar pendências.
  Instalações com muitos anos de tratamentos exigirão mais consultas; endpoint
  agregado de pendências é melhoria futura do backend, fora deste incremento.
