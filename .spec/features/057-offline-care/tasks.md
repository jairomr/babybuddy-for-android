# Tarefas e evidências

- [x] Confirmar consulta e registro offline com o usuário.
- [x] Inspecionar restauração de sessão, rascunhos, stores e widgets.
- [x] Inspecionar contratos de criação geral, doses e contagens na API irmã.
- [x] Registrar requisitos, cobertura, arquitetura e critérios de aceite.
- [x] Confirmar ampliação do escopo para as extensões de API descritas no plano.
  Usuário respondeu “Sim, incluir app e API”, sem publicação em produção.
- [x] Implementar persistência transacional, migrações e identidade local.
- [x] Implementar idempotência/revisões e horários originais nos contratos.
- [x] Implementar fila, recuperação e reconciliação de entidades.
- [x] Integrar fraldas, alimentação/timers e Diário de ponta a ponta.
- [x] Integrar registros dos demais fluxos à fila e consultas já sincronizadas.
  Validação física de todas as telas continua pendente.
- [x] Integrar widgets, lembretes e anexos à persistência compartilhada.
- [x] Localizar estados offline/pendentes/conflitos em todos os catálogos.
- [x] Validar automaticamente em Docker no Jatobá e backend descartável.
- [ ] Validar app normal conectado/offline/reconectado em Android.
- [x] Produzir APK e conferir assinatura/artefatos; documentar implantação da API.

Inspeção em 05/12/2026: branch Android `feature/multiplatform-releases`,
HEAD `a8edf45919008bd5e2a4bf15bcfa3a6e762d6cb4`, versão local `3.4.1+44`,
com alterações preexistentes, inclusive features055/056. API consultada por
leitura em HEAD `8a961fa2fe05fdf32ba273cf8d99575422cbd2c6`, também com mudanças
locais preexistentes. Nenhuma delas foi revertida ou publicada nesta inspeção.

Implementação presente no app e no projeto da API. Validação automática em
Docker no Jatobá; implantação da API e teste no aparelho não foram realizados.
As chaves novas existem em todos os catálogos: inglês como fonte/fallback e
português traduzido. As demais traduções não foram inventadas.

## Ambiente e fontes

Execução exclusiva: `/home/jairomr/builds/babybuddy-for-android/offline-care.Xn7OXb`.
O HEAD Android avançou por trabalho preexistente para
`b64550ad7d8d104291777cb2b11d3a95c4649deb`. Alterações desta feature continuam
locais, sem commit/push. Backend base `8a961fa2fe05fdf32ba273cf8d99575422cbd2c6`.
Nenhuma alteração preexistente em outros documentos foi revertida.

Flutter 3.38.3/Dart 3.10.1, imagem `babybuddy-offline-flutter:3.38.3`:
`sha256:96b8eb4510d7d84fdb0c59eb2e989158ae1bae489c458ee5d53c1f60ca1c7587`.
Dockerfile padrão atualizado com clang/lld/LLVM18 para SQLite nativo.
Containers Flutter limitados a 4 CPU/8 GiB; backend de teste a 4 CPU/6 GiB.
API de contrato privada, sem porta publicada, credenciais sintéticas e SQLite
em `/tmp`; PostgreSQL 18 próprio com dados em tmpfs para concorrência.

API de teste `babybuddy-pumping-test:20261205`:
`sha256:050eddadb2cb0d91b4dd96c4398fb52a4e74fa9819dae 6e3b066c54e85a449a7`.
Venv de teste existente somente leitura; comandos Python via `uv run --no-sync`.

## Limites de homologação

- ADB 36 em container com usuário isolado iniciou e listou zero dispositivos.
  `/dev/kvm` ausente. Nenhuma instalação/jornada visual física foi validada.
- Consulta offline cobre páginas/períodos já lidos e o pré-carregamento descrito
  no plano. Primeiro login, geração de PDF e atualização do app precisam de rede.
- Envio automático garantido pelo fluxo implementado ao retomar/em primeiro
  plano; não há promessa de envio contínuo com processo totalmente fechado.
- Para habilitar offline, o servidor precisa da migração 0061 e destes endpoints.
  A API da família não foi alterada. Servidor antigo conserva o modo conectado.
- Não houve publicação em loja, atualizador, LAN ou produção.


## Resultados e artefatos finais

- Análise estática: sem problemas. Suíte completa: 295 testes Flutter aprovados,
  62 cenários condicionais de integração/prévias não executados nessa chamada.
- Após o ajuste final de descarte de rejeições, nova análise limpa e 25 testes
  focados aprovados: 19 de persistência/sincronização e 6 de lembretes. Incluem
  schema 1→2, conexão SQLite independente, leases, isolamento, autenticação
  revogada persistida, arquivos duráveis, dependências e recuperação parcial.
- Dois contratos HTTP reais aprovados, com backend descartável: primeiro,
  fralda+amamentação, encerramento/reabertura do armazenamento, perda de resposta
  após commit, horários originais e consumo do timer; segundo, dose, nota com
  anexo copiado e contagem com cancelamento. Não são testes físicos da interface.
- 32 testes nativos Robolectric aprovados após a alteração final do widget.
  UUID do trabalho gravado com commit antes de iniciar serviço; parar mamada
  permanece disponível enquanto o início está pendente. Sem confirmação física.
- API: 292 testes (um skip, executado à parte no PostgreSQL), 8 integrações
  PostgreSQL e 80 unitários isolados; cobertura descrita no projeto irmão.
- Corrigida disputa SQLite: timeout nativo curto e espera assíncrona limitada
  para permitir que a outra conexão conclua a transação no worker FFI.
- APK 3.5.0+45, Flutter arm64, mínimo Android 29, target 36, applicationId preservado.
  `lib/arm64-v8a/libsqlite3.so` presente e assinatura validada por apksigner.
- Certificado SHA256:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA256, igual no Jatobá e após transferência local:
  `9fc83a229961cd68ba326fea0e45f11f3f5f6ccdf470994582b79389acf1c682`.
- [APK de homologação](../../../artifacts/offline-care/Maria-Morgana-offline.apk).
  Logs: `flutter-final.log`, `release-check.log`, `native-final.log`,
  `http-check.log`, `backend-check.log`, `postgres-check.log`,
  `unit-coverage.log`, `offline-unit-coverage.json`, `artifact-metadata.log`,
  além dos XMLs nativos em `artifacts/offline-care/`.

Código entregue para homologação, sem commit/push/publicação. Não marcar a
validação Android física como concluída nem anunciar ativação no servidor atual.

## Publicação autorizada — 05/12/2026

Usuário solicitou “Bora subir a nova api e app”. Publicação da API e do APK
no atualizador em andamento; evidências finais serão registradas abaixo.
A validação física continua pendente.

Fontes do app publicados na main e feature/multiplatform-releases, commit
 a98e8295e00c4b4e795bafed7d9c0fa1afaf6488. APK mantido exatamente como validado,
SHA256 9fc83a229961cd68ba326fea0e45f11f3f5f6ccdf470994582b79389acf1c682.
API publicada em master/tag v3.4.0 (9b99e6333e884acf4fc41226e5bc536ec61e5b58),
com lint e regressão completos no Docker Jatobá aprovados: 1187 testes, cinco
skips, mais um teste isolado. Deploy e upload em acompanhamento.

O workflow legado CI checks 47545828838 falhou na preparação do SDK:
`Failed to find package 'tools'`. Ele não compilou o Flutter; a validação
Android desta entrega foi executada no Docker do Jatobá, conforme as regras.

Flutter Releases 47545828707: etapa validate aprovada. O build Android do GitHub
parou porque ANDROID_KEYSTORE_BASE64 não está configurado; foi usado o APK
ARM64 previamente assinado e validado no Docker Jatobá. Nenhuma chave alternativa
foi criada. Não foi criada tag de release multiplataforma nesta publicação.

## Publicação concluída — 05/12/2026

- API 3.4.0: CI 47546022519 aprovado nas quatro versões Python; Container Release
  47546219094 com imagem e deploy aprovados. Servidor público com health ok,
  offline_sync_version=1, identidade autenticada e consulta de recibos funcional.
  Nenhum cuidado de teste foi gravado na instalação da família.
- APK 3.5.0+45 publicado como AppRelease 6 na plataforma
  https://babybuddy.gcl.app.br/. O primeiro upload retornou 502 e a listagem
  confirmou ausência da nova versão; a segunda tentativa concluiu normalmente.
- Download autenticado integral conferido com SHA256
  9fc83a229961cd68ba326fea0e45f11f3f5f6ccdf470994582b79389acf1c682.
- Certificado preservado e oferta no endpoint app-updates verificada para
  clientes na versão 44. Download: /api/v2/app-releases/6/download/.
- Evidências locais em artifacts/offline-care/: api-live-verification.json,
  platform-published.json, platform-update-check.json e release-notes.txt.
- Código publicado; instalação, uso offline/reconexão e notificações no aparelho
  físico continuam pendentes. A primeira sincronização exige conexão.
