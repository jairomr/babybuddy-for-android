# Tasks

- [x] Verificar contratos e comportamento da web.
- [x] Implementar cadastros, início, progresso, cancelamento e notas/histórico.
- [x] Validar testes de estado/widgets e análise estática: 34 testes, análise sem achados.
- [x] Validar HTTP real, worker, idempotência e conflitos no backend descartável.
- [x] Compilar APK 0.3.0+5 com a assinatura persistente da 0.2.2.
- [ ] Validar jornada em aparelho Android real.
- [ ] Push/alarme nativo com o app fechado (fora desta entrega).

## Evidências

- `remote.sh api`: 2 testes integrados aprovados contra a nova imagem Django;
  inclui regressão dos cuidados anteriores e contagem real de 1 minuto concluída
  pelo worker. Validou cadastro, início, resposta perdida/reabertura sem duplicação,
  notas posteriores, conflito de versão, cancelamento, arquivamento e permissão
  somente leitura. Banco/usuários inteiramente sintéticos; sem escrita no k3s.
- `remote.sh check`: análise e 34 testes aprovados; 4 skips esperados (cenários
  HTTP/renderização executados à parte).
- `remote.sh preview`: 2 cenários claro/escuro aprovados, 16 imagens geradas.
  Inspecionados os cadastros claros e a contagem em execução no tema escuro,
  com botão de início/cancelamento, tempo, progresso e prazo visíveis.
- Entradas em `/api/v2/countdowns/` usam sessão/CSRF. Início mantém UUID no
  armazenamento seguro; notas/cadastros usam versão para recusar edição obsoleta.
- Nenhum alarme/notificação nativa em segundo plano foi implementado. O worker
  do servidor continua registrando o término independentemente do aplicativo.

## Entrega

- Flutter 3.38.3 / Dart 3.10.1 no Docker do Jatobá, imagem versionada em
  `tools/flutter/Dockerfile`; builds com 4 CPUs/8 GiB, caches remotos.
- APK ARM64, minSdk 29, target/compileSdk 36, identidade preservada
  `org.babybuddy.preview.babybuddy_mobile`, versionCode 5.
- `artifacts/babybuddy-preview.apk`, 89.404.141 bytes.
  SHA-256: `a0fa5d346606ca3e2886036bd8901fbffb0dd6b39d82d51bbd6dc24cee53839e`.
- `apksigner verify` confirmou certificado igual ao da 0.2.2:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
  Portanto esta versão permite atualização sobre 0.2.2, sem nova troca de chave.
- Download temporário por quatro horas, somente LAN:
  `http://192.168.10.1:18765/BabyBuddy-Preview-0.3.0.apk`.
  HEAD HTTP 200/tamanho conferidos em Docker; sessão k3s LAN também HTTP 200.
- Plano geral atualizado em AGENTS.md. Instalação real Android ainda pendente.
- Backend/worker de teste descartáveis encerrados após coleta dos logs; gateway
  e aplicação k3s existentes preservados. Sem cadastro fictício na instalação k3s.
