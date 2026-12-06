# Validation

- [x] Reproduzir o caminho no código: updateProfiles reaplica âncora em cache;
      sync só lê alimentação depois de agenda/contagens/estoque; chamada durante
      consulta invalidada reutiliza o Future descartado.
- [x] Corrigir atualização de horários junto da recarga e precedência dos alarmes.
- [x] Análise estática, formatação e 309 testes Dart/Flutter aprovados; 63
      condicionais ignorados (incluem contratos HTTP sem backend de teste).
- [x] 33 testes nativos aprovados, incluindo cancelamento do aviso visível;
      Gradle aprovado em 1m6s.
- [x] Build e evidências: APK 3.6.3+51 ARM64 compilado em 141,6s, assinatura e
      manifesto conferidos. Pacote preservado, minSdk29/target36.
- [ ] Validação física com duas contas no backend de teste.

Fontes integrados em main: `3d16c1faadb0fa8b49eec4236c5384e86f82ca57`.
API/web não foram alterados.

Execução em Docker no Jatobá: diretório exclusivo
`/home/jairomr/builds/babybuddy-for-android/live-feeding-reminders.WU3RNa/android`.
Imagem reconstruída com tools/flutter/Dockerfile (base Flutter 3.38.3 fixada por
digest), tag babybuddy-live-feeding:20261206, 4 CPU/8 GiB. Runner versionado:
`bash tools/flutter/live-feeding-check.sh`, montado como /workspace. Caches Pub,
Gradle, Maven e SDK persistentes; assinatura existente preservada.
Imagem efetiva: `sha256:f71c738a3e46648032e2b2a620690bbc8b3cb984853c2e9f62cab1b565f094d7`.

Regressões: duas contas recebem novo término e atualizam alarmes de duas crianças
antes da revisão da tela; timer ativo não substitui término; falha de agenda não
impede atualização de alimentação; sincronização invalidada não encerra uma
solicitação nova. Logs em artifacts/live-feeding-reminders/check.log.

Robolectric confirma cancelamento do aviso já visível e do PendingIntent antigo,
mantendo o remédio agendado. Não há dispositivo/ADB/KVM disponível nesta execução;
testes automatizados não comprovam recebimento no aparelho físico.

APK SHA256 `e8d3fcde600f38d83b013201403110e1ab1461ef664975ac2e5575d226db9529`.
Certificado SHA256 `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
Arquivo: artifacts/live-feeding-reminders/babybuddy-3.6.3.apk; checksum após
transferência igual ao produzido no Docker. Manifesto em apk-manifest.txt,
resultados Robolectric em native-results/. GitHub Flutter Releases 47614486339
em acompanhamento; a validação de entrega acima foi executada no Docker Jatobá.

APK 3.6.3+51 publicado em 06/12/2026 como release 12. Download autenticado
`/api/v2/app-releases/12/download/` com checksum idêntico ao APK validado;
app-updates oferece release 12 ao código 50 com o certificado existente.
Evidências: platform-published.json e platform-update-check.json em
artifacts/live-feeding-reminders/. Nenhuma alimentação/cuidado foi criada na
instalação da família para testar a correção.

## Confirmação específica de fraldas — 06/12/2026

Pedido: fazer o mesmo para fraldas. O código de produção publicado já percorre
feeding/diaper e cancela/reprograma ambos os alarmes na mesma reconciliação.
Diff contra 3d16c1f em mobile/lib, mobile/android/app/src/main e pubspec.yaml vazio.

Adicionadas três regressões Dart: duas contas e duas crianças recebem a troca
atual antes de exibir a revisão; intervalo de 90 minutos e meta de oito trocas/dia
(180 minutos); falha da agenda não impede o recálculo; consulta antiga não
recoloca o aviso anterior. Regressão Robolectric confirma remoção do aviso de
fralda já visível e descarte do disparo antigo, preservando alimentação e remédio.

Mesma imagem Docker/destino/limites acima. Formatação e análise aprovadas;
`flutter test --no-pub --reporter expanded test/live_diaper_reminders_test.dart
test/live_feeding_reminders_test.dart test/care_gap_test.dart test/reminders_test.dart`:
21 testes aprovados. `./gradlew :app:testDebugUnitTest --tests '*ReminderReceiverTest'
--no-daemon --max-workers=2`: sete testes aprovados, Gradle 33s. Logs e XML em
artifacts/live-diaper-reminders/. Nenhum novo APK ou deploy foi necessário;
o comportamento já está na 3.6.3+51 (release 12). Validação física segue pendente.
