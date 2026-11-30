# Tasks

- [x] Contratos API e escolha dos horários de aviso confirmados.
- [x] Agenda e editor com permissões e falhas de escrita.
- [x] Implementação do agendamento Android, autorização, reboot, logout e sincronização.
- [x] Testes/análise/build Docker Jatobá e contrato HTTP isolado.
- [x] APK, assinatura e download LAN.
- [ ] Teste em aparelho: autorização, app fechado, reboot, som e toque no aviso.

## Validações de 29/11/2026

- `remote.sh check`: análise sem achados, 40 testes aprovados e cinco skips
  esperados (três contratos HTTP e duas renderizações executados à parte).
- `remote.sh api`: três contratos HTTP aprovados contra backend/worker
  descartáveis, SQLite exclusivo `/tmp/mobile-test.sqlite3`, sem portas públicas,
  2 CPUs/1 GiB. Imagem igual ao backend k3s:
  `192.168.10.1:5000/babybuddy-test/backend@sha256:afd13467632b34ff2fb55281641cbb2b3ac61377e0ded79ba45ade46445da549`.
  Eventos criados, editados e cancelados; remoção na projeção de lembretes e
  bloqueio de escrita para usuário sem permissão confirmados.
- `remote.sh preview`: dois cenários aprovados, 20 PNGs claro/escuro.
  Agenda clara e editor escuro inspecionados: sem corte/overflow, controles
  e rótulos legíveis. Fixtures sintéticas.
- Testes de projeção verificam horário do remédio, antecedência do evento,
  relógio do servidor, exclusão de doses dadas/passadas, identidade estável,
  ausência de substituição da agenda em falha de rede e chamada de limpeza.
- Jatobá sem `/dev/kvm` e sem ADB no host. Flutter VM e build não validam
  entrega real de notificações. O toque no aviso abre o aplicativo e não
  confirma uma administração automaticamente.
- Logs: `artifacts/events-{build,api,api-server,preview}.log`.

## APK entregue

- Versão 0.4.0+7, ARM64, minSdk 29/target 36. Build em Docker Jatobá,
  Flutter 3.38.3, 4 CPUs/8 GiB. Identidade e nome Maria Morgana preservados.
- `apksigner verify` aprovado; mesma chave das versões 0.2.2–0.3.1.
  Certificado SHA256:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- `aapt` confirmou versão, label, POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED,
  SCHEDULE_EXACT_ALARM e receiver não exportado.
- 91.524.528 bytes, SHA256
  `da88d27422666f715f2f20b1a255103ae873dc3174d8bf994ab09cae6d6b4016`.
- Download LAN HTTP 200 verificado:
  `http://192.168.10.1:18765/Maria-Morgana-0.4.0.apk`;
  alias `Maria-Morgana.apk` atualizado e APK 0.3.1 preservado.
- Backend descartável e rede de testes removidos após coleta dos logs.
  k3s, gateway e servidor de download preservados.
