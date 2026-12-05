# Tarefas e evidências

- [x] Histórico local com retenção de 72 horas e limpeza persistida.
- [x] Margem inferior de 12 dp entre cartões.
- [x] Próximas 30 horas a partir do relógio do servidor, conservando doses do dia.
- [x] Filtro traduzido em todos os 31 catálogos ARB.
- [x] Limites de previsão, passagem da meia-noite e isolamento por criança testados.
- [x] Expiração de notificações lidas/não lidas e persistência verificadas em Robolectric.
- [x] Análise, 277 testes Dart/widgets e 30 testes nativos aprovados no Docker Jatobá.
- [x] APK final 3.4.1+44 ARM64 e assinatura conferidos.
- [ ] Validar telas em Android conectado: nenhum dispositivo ADB/KVM disponível.

Validação final compartilhada com feature056 (sincronização silenciosa), que foi
solicitada durante o build inicial. Comandos, imagem, revisão e logs em
../056-quiet-live-sync/tasks.md. Sessenta testes condicionais ignorados; nenhum
mock ou teste de widget foi usado como evidência de validação visual no aparelho.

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
