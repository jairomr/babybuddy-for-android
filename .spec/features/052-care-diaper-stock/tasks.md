# Tasks
- Leitura autenticada com token do .env, não registrado nos logs.
- Correção real autorizada: perfil de Maria Morgana sem tamanho atual; selecionado
P (size_03) em04/12/2026 23:34UTC. Saldos antes/depois: P47, M106, demais zero.
- API confirmou previsão anterior de12,02dias, média3,91 (43trocas/11dias).
- Não houve baixa retroativa nem alteração das trocas das48h: vínculo contábil
histórico não é editável pela API. Registros já participam do cálculo agregado.
- Card e validação em andamento. Nova regra de previsão ainda não implantada.

## Validation

Destino exclusivo: /home/jairomr/builds/babybuddy-for-android/diaper-stock-20261204.
Docker Jatobá babybuddy-flutter:3.38.3,
sha256:2bf694a4dc98069054e692cb97ca7b075c54974d026d6fb002629b8b06641173.
Containers com2CPU/4GiB para análise/testes e3CPU/6GiB para build.
`flutter test --no-pub --reporter expanded test/diaper_stock_card_test.dart
 test/more_navigation_test.dart test/health_widget_test.dart`:8aprovados.
Cobertura funcional: valores do servidor, atualização sem apagar conteúdo,
isolamento de criança e resposta atrasada, erro, vazio, abertura/retorno do estoque,
card nas abas Cuidados e Resumo, navegação existente.
Análise inicial root bloqueada por quota inotify do host; validação executada com
UID isolado dentro do container via tools/app-updates/analyze-isolated-user.sh,
sem alterar limites nem interromper serviços. Nenhuma prévia/mock foi usada como
prova do fluxo Android conectado. Inspeção visual e teste físico permanecem pendentes.

Leitura de produção após correção: P47 e M106 preservados;38trocas nos últimos7dias,
média5,42857/dia, autonomia aritmética8,65789dias. Isso é conferência do cálculo novo,
não evidência de implantação: endpoint público ainda usa a versão anterior.

Análise final sem problemas;8testes pertinentes aprovados. Build previsto3.3.1+41,
ARM64 release, mesma chave persistente. Não foram executados testes de gravação
na família: a única alteração real foi a configuração deP explicitamente pedida.

## APK

APK release ARM64 3.3.1+41 compilado em173,1s no Docker Jatobá. Pacote
org.babybuddy.preview.babybuddy_mobile; certificado SHA256 igual ao APK3.2.0:
6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
SHA256 APK/download:
66217fa04eb9bac6719dd2b6240371b923c65772454c8522c0e4015fca27f372.
Download conferido: http://192.168.10.1:18765/babybuddy-3.3.1-diaper-stock.apk.
Cópia local: artifacts/diaper-stock/babybuddy-3.3.1.apk.
ADB sem dispositivos; sem KVM. Não houve inspeção do app Android conectado.

API3.2.2 publicada pelo pedido explícito do usuário. Verificação real às23:51:56UTC:
P47/M106;38trocas/7dias; média5,42857; autonomia8,65789dias. Novo APK consome essa
resposta. CI da API e implantação aprovados. Veja backendfeature055/tasks.md.
