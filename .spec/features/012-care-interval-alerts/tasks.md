# Tasks

- [x] Configuração independente por criança, sem defaults de intervalo.
- [x] Alimentação desde a finalização; fraldas desde a troca.
- [x] Integração ao agendador nativo e cancelamento/reinício por registro salvo.
- [x] Textos inglês/português, acesso pelo Resumo e Configurações.
- [x] Análise, testes Dart/widgets e Robolectric no Docker Jatobá.
- [x] Prévia visual claro/escuro e validação da assinatura do APK.
- [x] Disponibilizar APK na LAN.
- [ ] Verificar entrega com tela apagada no aparelho Android.

## Evidências — 30/11/2026

Comandos `bash tools/flutter/remote.sh format`, `check` e `preview`, via SSH
`jatoba`, host confirmado `jairo-Jatoba`, Docker com 4 CPUs/8 GiB. Flutter 3.38.3,
imagem `sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
Análise sem problemas, 67 testes Dart/widgets aprovados. Sete cenários condicionais
não habilitados no check (quatro previews e três contratos HTTP); previews foram
executados separadamente e passaram. Contratos com backend descartável não foram
reexecutados neste incremento; novos testes usam fixtures sintéticas.
Quatro testes Robolectric/API 33 aprovados, zero falhas/erros. Conferidos os temas
claro/escuro do Resumo e da configuração com Horas/Minutos separados.

Os testes cobrem histórico paginado, alimentação desde o fim, persistência e
restauração de 1 h 30 min, campos vazios/intervalo inválido, escopo por conta e
criança, relógios, novo registro confirmado, falha de gravação, corrida com refresh,
deduplicação nativa e preservação de remédios/eventos/contagens.

Build debug arm64 0.5.0+10; identidade `org.babybuddy.preview.babybuddy_mobile`
e assinatura mantidas, certificado SHA-256
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
APK SHA-256 `049ea9dbcb82704a945c619ea57725254343e5f4adf0b2aead3a1e17b4c5963e`.
Download HTTP 200: `http://192.168.10.1:18765/Maria-Morgana-0.5.0.apk`.
Alias `Maria-Morgana.apk` atualizado; versões anteriores preservadas.

Fontes sobre HEAD `76044cb0e25c8903dc71e3d3be01ab6888ae0b82`, migração ainda
não commitada. Manifesto `artifacts/gaps-sources.sha256`, SHA-256 do manifesto
`24114ab08ac326b056e5749ffedbeea7ef3f08a3be4a90cd5ee6288f803958f7`.
Logs `artifacts/gaps-{format,check,preview,identity}.log`; relatórios nativos em
`artifacts/gap-native-tests/`; imagens em `artifacts/previews/`.

Nenhuma escrita de teste na instalação familiar; nenhuma mudança no servidor.
Jatobá sem /dev/kvm. Build, widgets e Robolectric não comprovam entrega em aparelho
físico. Pendente: atualizar o APK, abrir Resumo → sino, configurar horas/minutos,
permitir notificações/alarmes e verificar aviso com tela apagada; salvar um cuidado
e verificar reinício do respectivo prazo. Alterações externas exigem sincronização.
