# Developmental Milestones — tasks

- [x] Inspecionar contrato e regras dos repositórios.
- [x] Implementar filtro, integração, ações e tradução.
- [x] Validar testes, cobertura e análise em Docker Jatobá.
- [x] Inspecionar prévias claro/escuro e gerar APK.
- [ ] Validar HTTP contra servidor com migrations 0051/0052 implantadas.
- [ ] Testar em aparelho físico (nenhum dispositivo disponível).

## Evidências — 30/11/2026

Execução exclusiva em `/home/jairomr/builds/babybuddy-for-android/milestones-20261130`
no Jatobá, imagem `babybuddy-flutter:3.38.3`, ID
`sha256:bbfe082f214218926fa17698dc666e40eb6a1df322d17a2b4d3b63a7d83dfb03`.
Docker com 2–4 CPUs e 4–8 GB; formatação, análise, testes e build remotos.

- `flutter test --no-pub test/milestone_test.dart test/milestone_widget_test.dart test/milestone_navigation_test.dart --coverage --reporter expanded`:
  10 testes aprovados, 2 prévias opcionais puladas. Modelo/store 67/67 e tela
  76/76 linhas: **100%**, sem exclusões nos dois arquivos. Linhas adicionadas de
  navegação em CareScreen exercitadas pelo teste de entrada/retorno da criança 7.
  LCOV completo em `artifacts/milestones/milestones.info`.
- Regressão `flutter test --no-pub --concurrency=2 --reporter expanded`:
  101 aprovados, 15 opcionais pulados. Executada antes de acrescentar o teste
  específico de navegação, posteriormente aprovado na suíte acima.
- `dart analyze .`: código 0; um info preexistente de chaves em
  `test/diaper_cream_test.dart:24`. Sem erros/warnings. O limite de inotify do
  UID root impediu uma tentativa; análise executada como UID 1000 dentro do
  container, sem alterar limites do host.
- `flutter test test/milestone_widget_test.dart --dart-define=PREVIEW=true --update-goldens`:
  5 aprovados. Inspeção visual das duas imagens 390x844: texto português,
  fonte/data, ações, espaçamento, contraste claro/escuro sem overflow.
  Estados vazio, erro, permissão e seletor/cancelamento cobertos nos widgets.
- `flutter build apk --debug --target-platform android-arm64`: aprovado.
  APK 0.8.0+14, pacote `org.babybuddy.preview.babybuddy_mobile`, API mínima29,
  target36. Certificado SHA256 preservado:
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
  APK SHA256 `2c999a81bbb44e81fbd8e7f2e21bd94d901ec2109cc0f1efb9bb19ecf6c89505`.
- Download LAN `/Maria-Morgana-0.8.0.apk` respondeu HTTP200 em
  `http://192.168.10.1:18765`; versões anteriores preservadas.

Não houve implantação de backend, alteração de dados da família, push ou teste
físico. O servidor configurado precisa oferecer a API de marcos das features
031/032 web; servidores anteriores exibem erro de recurso indisponível.
