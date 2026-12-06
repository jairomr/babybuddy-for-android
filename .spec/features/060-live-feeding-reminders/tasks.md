# Validation

- [x] Reproduzir o caminho no código: updateProfiles reaplica âncora em cache;
      sync só lê alimentação depois de agenda/contagens/estoque; chamada durante
      consulta invalidada reutiliza o Future descartado.
- [x] Corrigir atualização de horários junto da recarga e precedência dos alarmes.
- [x] Análise estática, formatação e 309 testes Dart/Flutter aprovados; 63
      condicionais ignorados (incluem contratos HTTP sem backend de teste).
- [x] 33 testes nativos aprovados, incluindo cancelamento do aviso visível;
      Gradle aprovado em 1m6s.
- [ ] Build e evidências.
- [ ] Validação física com duas contas no backend de teste.

Nenhuma alteração publicada nesta feature até o momento.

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
