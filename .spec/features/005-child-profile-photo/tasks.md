# Tasks

- [x] Mapear foto do dashboard e carregar avatar do servidor configurado.
- [x] Exibir no perfil selecionado e lista de crianças; fallback para inicial.
- [x] Aprovar testes, análise e APK 0.2.2+4 no Jatobá.
- [ ] Conferir foto e troca de criança em Android real.

## Evidências — 29/11/2026

`remote.sh format` e `remote.sh check` executados em Docker no Jatobá:
formatação aprovada, análise sem achados, 30 testes aprovados (3 cenários opt-in
ignorados como previsto), APK ARM64 compilado. Testes novos validam URL de mídia,
cookie na mesma origem, recusa de redirect e HTTP externo, foto/fallback e troca
de criança sem manter imagem anterior. Não houve escrita de dados/fotos no k3s.

APK: `artifacts/babybuddy-preview.apk`, versão 0.2.2+4.
SHA-256: `0f05067918927ab40af2108ada06a4f21aed579f48d19ac5499566d767e1f69e`.
Download: `http://192.168.10.1:18765/BabyBuddy-Preview-0.2.2.apk`.
Validação em Android real permanece pendente.

## Correção da assinatura das prévias

Verificação com apksigner encontrou certificados diferentes nas versões 0.2.0 e
0.2.1: os containers descartavam a chave debug. A chave usada para 0.2.2 foi
preservada no Jatobá, fora do checkout, em
`~/builds/babybuddy-for-android/signing/debug.keystore` (diretório privado, arquivo
0600). O script de build passa a montá-la em `/root/.android`; ausência da chave
interrompe a execução, evitando outra troca silenciosa. Nenhuma chave foi
copiada ao PC ou ao Git. Sintaxe do script e montagem foram verificadas em Docker.

SHA-256 do certificado público do APK e da chave preservada conferem:
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
Não é possível atualizar as prévias anteriores por cima com essa assinatura.
Informar a necessidade de salvar rascunhos antes de reinstalar a prévia. Registros
já enviados permanecem no servidor; login/configuração locais precisam ser refeitos.
Esta chave é de homologação, não uma assinatura de distribuição em loja.
