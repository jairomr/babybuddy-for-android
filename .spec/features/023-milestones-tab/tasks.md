# Tasks

- [x] Conferir contratos e regras esclarecidas pelo usuário.
- [x] Implementar aba, período mensal, acumulado e cards com destaque vermelho.
- [x] Validar testes/análise/HTTP no Jatobá.
- [x] Inspecionar claro/escuro, gerar APK e conferir download/assinatura.
- [ ] Validar no aparelho.

## Evidências — 30/11/2026

Diretório exclusivo Docker Jatobá:
`/home/jairomr/builds/babybuddy-for-android/milestones-tab-20261130`.
Imagem `babybuddy-flutter:3.38.3`, ID
`sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
Flutter3.38.3, Dart3.10.1, JDK21, build-tools36.0.0; limites4 CPUs/8 GB.

- Formatação/análise aprovadas, sem problemas.
- `flutter test --no-pub --concurrency=2 --reporter expanded --coverage`:
  **114 aprovados**, 28 condicionais pulados. Navegação ordenada, Diário/Resumo,
  pendentes acumulados, conquistas por data real, mês anterior, falha conservando
  período/dados, marcar hoje, escolher data anterior e permissões exercitados.
- `milestone_period_api_integration_test.dart` com API_TEST_URL explícita:
  aprovado. Catálogo sintético com referência antiga e conquista recente,
  validação da entrada em Atingidos no mês real e pendência histórica anterior.
  Runtime1.0.6 com snapshot somente leitura da feature020; SQLite/mídia em /tmp,
  sem banco da família, sem portas públicas. Container de teste removido.
  Primeira tentativa usava data atual UTC enquanto backend estava em -03:00;
  teste passou a usar relógio sintético explícito30/11/2026, sem alterar cliente/API.
- `milestone_tab_preview_test.dart` com PREVIEW=true: duas execuções aprovadas,
  quatro imagens inspecionadas (pendentes/atingidos, claro/escuro). Borda, estado
  e título vermelhos; dois botões de registro; nova ordem da navegação conferida.
- Fontes lib/test locais e remotas conferidas, manifesto SHA256
  `670aba7ade4bcaa106e446cff49a8b0269266716574c0893f56e75416236767c`.
- Artefatos/logs/cobertura/prévias em `artifacts/milestones-tab/`.
- Nenhuma alteração/implantação da API/web, push ou teste físico declarado.

## Entrega

- APK **0.10.0+19**, `artifacts/milestones-tab/Maria-Morgana-0.10.0.apk`.
- Sete testes nativos aprovados em :app:testDebugUnitTest, zero falhas/erros.
- Build arm64 debug aprovado. A sessão SSH inicial terminou143, mas o container
  continuou; logs retomados diretamente pelo Docker e conclusão conferida.
- Pacote `org.babybuddy.preview.babybuddy_mobile`, min29/target36 preservados.
- Certificado SHA256 preservado:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- APK SHA256 `7d3b2170967b66ae176ec43dceae178354cd8ca230a97280ab823e9c384c9b20`.
- Download LAN HTTP200: <http://192.168.10.1:18765/Maria-Morgana-0.10.0.apk>.
  Alias Maria-Morgana.apk atualizado, versões anteriores preservadas.
- ADB sem dispositivos e host sem KVM. Validação em aparelho permanece pendente.
