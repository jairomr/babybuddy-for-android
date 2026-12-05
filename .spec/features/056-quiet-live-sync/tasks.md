# Tarefas e evidências

- [x] Conferir SSE existente e causa das barras/bloqueio.
- [x] Separar reload de operações; agrupar leituras e invalidar respostas antigas.
- [x] Atualizar Alertas por dataRevision sem exigir busy nas leituras.
- [x] Remover ambas as barras da tela Hoje.
- [x] Testar concorrência: leitura agrupada sem busy, falha preservando dados,
  início de timer durante leitura e seleção de criança contra resposta atrasada.
- [x] Formatação, análise e 277 testes Dart/widgets aprovados; 60 condicionais ignorados.
- [x] 30 testes nativos aprovados sem falhas.
- [x] APK final 3.4.1+44 ARM64 e assinatura conferidos.
- [ ] Conferir Android conectado ao backend de teste: ADB sem dispositivos e
  host sem /dev/kvm. Testes automatizados não substituem essa validação.

Execução no Docker Jatobá com 4 CPU/8 GiB, imagem babybuddy-flutter:3.38.3,
sha256:bf64905da029c4c924a397a5a6608ff2a086c62f44b0b3f4f054d784efeecd93.
Diretório remoto exclusivo:
/home/jairomr/builds/babybuddy-for-android/notification-forecast.lrFi3M.
Fontes: a8edf45919008bd5e2a4bf15bcfa3a6e762d6cb4 +diff, branch
feature/multiplatform-releases. Inclui feature055. Sem alteração da API.

Comandos: dart format nos arquivos alterados; flutter test --no-pub
 test/quiet_live_sync_test.dart; bash tools/app-updates/android-check.sh.
Script executa localização, formatação, análise isolada, suíte Flutter com
cobertura, :app:testDebugUnitTest e build release ARM64. Log final e cobertura:
artifacts/notification-forecast/final-check.log e lcov.info; XMLs nativos em
native-tests/. O primeiro check.log antecede a solicitação de sincronização.

Transporte de eventos mantido: SSE /api/v2/care-events/. Nenhum WebSocket criado.
Sem teste de conectividade SSE real nesta rodada; testes existentes do parser,
reconexão e invalidação fazem parte da suíte. Nenhuma gravação em produção.

## Artefato final

APK 3.4.1+44 ARM64 compilado em 112,7s, assinatura existente preservada.
Certificado SHA256: 6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
APK SHA256: 05511fb4b63a97899cb52cdd449ed682fe78d7dc0e2ddb5678a04788d863d84f.
Download LAN conferido por transferência e SHA256:
http://192.168.10.1:18765/babybuddy-3.4.1.apk.
Artefatos locais: artifacts/notification-forecast/babybuddy-3.4.1.apk e
apk-metadata.txt. Na validação inicial não houve publicação; teste físico permanece pendente.

## Publicação autorizada — 05/12/2026

APK 3.4.1+44 publicado como AppRelease 5 em https://babybuddy.gcl.app.br/.
Download autenticado conferido pelo SHA256 acima. Consulta do atualizador com
version_code=43 e o certificado existente retornou a versão 44, AppRelease 5.
Evidências: artifacts/notification-forecast/platform-published.json e
platform-update-check.json. Notas da versão enviadas com o APK. Não houve
alteração/deploy da API nem instalação no aparelho nesta publicação.
