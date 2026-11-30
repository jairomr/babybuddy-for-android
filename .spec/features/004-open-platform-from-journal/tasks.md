# Tasks

- [x] Conferir comportamento legado e rota da plataforma atual.
- [x] Implementar botão geral e ação por registro no navegador externo.
- [x] Validar análise, testes e APK no Docker do Jatobá.
- [ ] Confirmar abertura no navegador de um dispositivo Android real.

## Evidências — 29/11/2026

`bash tools/flutter/remote.sh format` e `bash tools/flutter/remote.sh check`:
formatação aprovada, análise sem achados, 27 testes aprovados e APK debug ARM64
compilado. Dois testes novos cobrem URL com subcaminho, rejeição de ID inválido,
botões do Diário/registro, chamada ao canal Android e falha de navegador.
A ponte Kotlin foi compilada; abertura em navegador real permanece pendente.

APK 0.2.1+3: `artifacts/babybuddy-preview.apk`.
SHA-256: `d644a4d02dcd96964f662bf953bacaf061308a19530ca62d4efc45ddf0d2f2b9`.
Download LAN: `http://192.168.10.1:18765/BabyBuddy-Preview-0.2.1.apk`.
A plataforma usa o endereço já configurado no aplicativo; nenhum servidor,
credencial ou registro do k3s foi alterado neste incremento.
