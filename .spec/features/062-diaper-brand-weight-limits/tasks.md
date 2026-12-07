# 062 — Tasks

- [x] Campos por criança no perfil, agrupamento e teclado decimal.
- [x] Referência personalizada, marca e limites abertos na previsão.
- [x] Novas mensagens nos 32 catálogos ARB.
- [x] Testes isolados, integração API, análise e build em Docker Jatobá.
- [ ] Inspeção visual em Android conectado; não havia aparelho inspecionado.
- [ ] Publicação/instalação: não solicitadas nem executadas.

## Evidence — 2026-12-07

Branch `feature/diaper-brand-weight-limits`, baseada em main `f5f7beb`.
Permissões/social login ficaram em `feature/child-access-and-social-login`,
commit `2d3aaed`. Alterações simultâneas de Notas no Diário foram preservadas.

Cópia isolada no container `babybuddy-child-access-android`, diretório
`/workspace/diaper-brand/mobile`; Flutter 3.38.3, execução como `validator`.
Backend sintético da feature 060, sem dados de família reais.

- `uv run --no-project flutter test --no-pub test/diaper_brand_profile_test.dart test/diaper_brand_fields_test.dart test/diaper_size_rash_test.dart test/more_store_test.dart --coverage`: **12 passaram**.
- Cobertura LCOV: `diaper_brand_fields.dart` **20/20, 100%**;
  `diaper_size_forecast.dart` **58/60, 96,67%**. Cruzamento com linhas adicionadas
  por `git diff --unified=0`: perfil **8/8** e previsão **11/11**. A tela de perfil
  inteira tem código anterior fora da feature; não se afirma cobertura de 95%
  de toda essa tela. Todas as linhas executáveis novas/alteradas estão cobertas.
- `uv run --no-project flutter test --no-pub test/diaper_brand_api_integration_test.dart --dart-define=API_TEST_URL=http://babybuddy-diaper-brand-preview:8000`: **1 passou**,
  separado da cobertura unitária. `MoreStore` gravou marca e máximo 8,5 da criança B,
  recarregou e restaurou padrão máximo 7,0.
- `uv run --no-project flutter analyze --no-pub` com os três arquivos de produção
  e três testes da feature: aprovado.
- `uv run --no-project dart format` nos arquivos da feature: aplicado.
- `uv run --no-project flutter build apk --debug --no-pub`: aprovado, Gradle 78 s;
  artefato isolado em `build/app/outputs/flutter-apk/app-debug.apk`.

Logs no Jatobá: `/home/jairomr/builds/babybuddy-diaper-brand.qrvJMO/`
(`native-tests.log`, `native-api.log`, `native-build.log`).
A inspeção web do perfil clássico e Nuxt está registrada na feature 060 do backend.
Testes de widget/API e build não comprovam aparência ou funcionamento em aparelho.

## Publication request — 2026-12-07

Usuário autorizou publicar. Preparada versão 3.7.0+52 em worktree isolada,
preservando as alterações de Notas no Diário e permissões/OAuth fora desta entrega.
A assinatura será a mesma da versão 3.6.3+51 já publicada.
