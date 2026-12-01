# Milestone Overview — tasks

- [x] Implementar componente e entrada na visão geral.
- [x] Testes, cobertura, análise e APK no Jatobá.
- [x] Inspeção visual claro/escuro.
- [ ] Teste físico (dispositivo indisponível).

## Evidence — 2026-11-30

Docker `babybuddy-flutter:3.38.3` no Jatobá, diretório exclusivo
`/home/jairomr/builds/babybuddy-for-android/milestone-overview-20261130`.
Limites 3–4 CPUs/5–8 GB; nenhuma execução Flutter local.

- `flutter test test/milestone_overview_test.dart test/milestone_navigation_test.dart --coverage --reporter expanded`:
  2 testes aprovados, componente novo **42/42 linhas (100%)**. Entrada na visão
  geral, filtro, vazio, erro, relógio/lifecycle e retorno da navegação exercitados.
- `flutter test --no-pub --concurrency=2 --reporter expanded`:
  **103 aprovados**, 17 opcionais pulados.
- `dart analyze .` como UID1000 no container: saída0, somente info preexistente
  em diaper_cream_test.dart:24 (chaves). Sem erros/warnings.
- `flutter test --no-pub --dart-define=PREVIEW=true --update-goldens test/milestone_overview_preview_test.dart`:
  2 aprovados. Imagens da visão geral real390x844 em claro/escuro inspecionadas:
  cartão, texto do marco e link Ver marcos legíveis, navegação inferior preservada.
- `flutter build apk --debug --target-platform android-arm64`: aprovado.
  Versão0.8.1+15, applicationId preservado e certificadoSHA256
  `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
  APK SHA256 `9274186d99078efdb9df4d4b0ab9c20386e34b32f183876b1fe305e32754ec7f`.
  `http://192.168.10.1:18765/Maria-Morgana-0.8.1.apk` verificado HTTP200.

Artefatos locais em artifacts/milestone-overview. Versões anteriores preservadas.
Sem teste físico, push ou implantação do backend. Web033 oferece histórico/PDF;
o Android mantém ações nativas na tela de marcos existente.
