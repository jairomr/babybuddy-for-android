# Tasks

- [x] Foto existente identificada e lida, sem modificar dados no k3s.
- [x] Label Android e título localizável Maria Morgana.
- [x] Foto original incorporada em drawable e ícone adaptativo Android 26+.
  O mínimo suportado pelo aplicativo é Android 29.
- [x] Versão incrementada para 0.3.1+6, identidade e chave preservadas.
- [x] Build, análise, testes e inspeção dos recursos compilados no Jatobá.
- [x] Entrega LAN e conferência da assinatura.
- [ ] Conferência do ícone no launcher de aparelho real.

## Evidências — 29/11/2026

`bash tools/flutter/remote.sh check`: Flutter 3.38.3 no Docker Jatobá,
4 CPUs/8 GiB. Análise sem problemas, 34 testes aprovados, 4 skips esperados.
Build ARM64 debug. Logs em `artifacts/branding-build.log` e
`artifacts/branding-apk-verification.log`.

`aapt` confirmou label Maria Morgana, versionName 0.3.1, versionCode 6 e
recurso adaptive-icon compilado. `apksigner verify` aprovado, certificado SHA256
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`,
igual às versões 0.2.2 e 0.3.0.

APK: 91.475.946 bytes; SHA256
`c3b8c8bee5a46e8247c59f4ff6e65d943bed4928afe43dd3caf87cca281e50f7`.
Download temporário LAN HTTP 200 verificado:
`http://192.168.10.1:18765/Maria-Morgana.apk`.
