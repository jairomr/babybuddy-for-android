# Tasks

- [x] Inspecionar sincronização existente e preservar amamentação.
- [x] Separar leitura de bloqueio de escrita, manter conteúdo e invalidar respostas antigas.
- [x] Oferta inicial de notificações com decisão persistente.
- [x] Testes de leitura lenta, erro, resposta atrasada e oferta de notificações.
- [x] Análise/testes/build no Docker Jatobá.
- [x] APK com assinatura persistente e download.
- [ ] Validar permissão e entrega de notificação em aparelho físico.

## Evidências — 30/11/2026

`bash tools/flutter/remote.sh format` e `check`, executando Docker no Jatobá
com 4 CPUs/8 GiB. Flutter 3.38.3; imagem local
`sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
Análise sem problemas; 45 testes aprovados, cinco cenários condicionais ignorados
(integrações/previews não habilitadas nesta execução). Build debug Android arm64.

APK 0.4.1+8; applicationId preservado. Certificado SHA-256 igual à 0.4.0:
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
SHA-256 APK: `3e7bf0bf399c5ca4a352c68ff435c6f27926360ce7fdd7201f3ecfad7eca20bb`.
Download LAN HTTP 200 em `http://192.168.10.1:18765/Maria-Morgana-0.4.1.apk`;
versões anteriores mantidas, alias Maria-Morgana.apk atualizado.

Logs: `artifacts/countdown-format.log`, `countdown-android-check.log` e
`countdown-apk-identity.log`. Testes verificam que leitura lenta mantém relógio e
botão habilitado, deduplicação de leitura, resposta atrasada após cancelamento,
erro de rede com último estado preservado e oferta de notificações sem repetição.
Os testes existentes de amamentação também passaram; sua mecânica não foi alterada.

Permissão nativa usa a implementação existente de POST_NOTIFICATIONS ao aceitar
a oferta. Testes de widget cobrem o pedido e a escolha persistente; instalação,
diálogo real do Android e entrega dos alarmes exigem validação no aparelho.
Nenhum teste escreveu na instalação da família. Sem WebSocket nesta entrega.
