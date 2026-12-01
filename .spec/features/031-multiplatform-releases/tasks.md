# Tasks

- [x] Confirmar iOS sem assinatura, APK e armazenamento da chave no Secret.
- [x] Gerar runners e preparar workflow/empacotamento.
- [x] Validar adaptadores, análise e testes no Jatobá.
- [ ] Cadastrar assinatura Android com autenticação GitHub do usuário.
- [ ] Push dos fontes, builds reais iOS/Windows/Android e Release verificada.
- [ ] Validação física iOS/Windows e assinatura Apple futura.

## Validação inicial

- Docker Jatobá, imagem `babybuddy-flutter:3.38.3`: análise sem problemas,
  171 testes existentes e quatro testes novos dos adaptadores aprovados.
- Actionlint 1.7.7 aprovado; download portátil verifica os checksums dos ícones.
- GitHub Actions, revisão `197c109`, execução `46651506366`: validação,
  Windows (instalador e ZIP) e iOS sem assinatura aprovados. Android falhou
  pela ausência de `ANDROID_KEYSTORE_BASE64`; Release não publicada.
  Cadastro da assinatura depende da autenticação do CLI pelo usuário.
- O primeiro build Android release encontrou uma chave de tradução britânica
  incorreta (`reminder_nappy_gap`). Corrigida para a chave padrão
  `reminder_diaper_gap`, preservando o texto britânico. Build release universal
  aprovado após correção (61,7 MB). Assinatura verificada com apksigner 36.0.0:
  SHA-256 `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
- Logs locais em `artifacts/multiplatform/`; fontes remotos em
  `~/builds/babybuddy-for-android/multiplatform-20261201/source`.
