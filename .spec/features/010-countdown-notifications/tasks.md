# Tasks

- [x] Confirmar causa: somente events/doses entravam no plano de lembretes.
- [x] Projeção de contagens, atualização imediata e título nativo traduzido.
- [x] Controles de permissão/notificações na tela de contagens.
- [x] Regressões Dart, widgets e receptor Android com Robolectric.
- [x] Análise, testes e build no Docker Jatobá.
- [x] Verificar assinatura e entregar APK 0.4.2+9.
- [ ] Conferir entrega real no aparelho com app fechado.

## Evidências — 30/11/2026

`bash tools/flutter/remote.sh format` e `check`: Docker no Jatobá, 4 CPUs/8 GiB,
Flutter 3.38.3, imagem `sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
Análise sem problemas; 50 testes Dart aprovados (5 cenários condicionais de
integração/preview não habilitados). `:app:testDebugUnitTest` com Robolectric
4.16.1, Android API 33: 3 testes, zero falhas/erros. O comando faz parte do script
check versionado. Build debug Android arm64 aprovado.

Teste nativo verifica agendamento e restauração, publicação no NotificationManager,
título/conteúdo da contagem, deduplicação após nova sincronização, cancelamento
preservando medicação, permissão revogada e logout. Dart cobre prazo/relógio,
paginação de todos os filhos, conclusão recente, cancelamento e corrida com
sincronização anterior. Não se trata de validação de entrega num Android físico;
o Jatobá não disponibilizou /dev/kvm nesta execução.

APK 0.4.2+9, applicationId preservado e certificado SHA-256 igual ao da 0.4.1:
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
APK SHA-256 `62982bf7085ab1ac2071ebeff59442088b32bc66d4d93f0124e3a0014c322cce`.
Download HTTP 200: `http://192.168.10.1:18765/Maria-Morgana-0.4.2.apk`.
Alias Maria-Morgana.apk atualizado, versões anteriores preservadas.

Logs: `artifacts/countdown-alert-format.log`, `countdown-alert-check.log`,
`countdown-alert-identity.log`; relatório XML em `artifacts/countdown-native-tests/`.
Nenhuma escrita de teste na instalação em uso; nenhuma mudança no servidor.

No aparelho: atualizar APK; na tela Contagens ativar notificações e permitir
alarmes exatos; iniciar uma contagem de teste e verificar o aviso com app fechado.
O cancelamento feito em outro dispositivo com o app fechado exige sincronização;
não há consulta à API no receptor nem confirmação de realização do cuidado.
