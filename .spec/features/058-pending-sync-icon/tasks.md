# Tarefas e evidências

- [x] Inspecionar captura e implementação atual.
- [x] Remover faixa e condicionar ícone à fila de operações.
- [x] Preservar painel, acessibilidade e controles existentes.
- [x] Validar formatação, análise e regressões no Docker do Jatobá.
- [x] Compilar APK.
- [x] Publicar e verificar assinatura, checksum e oferta no atualizador.
- [ ] Conferir visualmente no fluxo normal em Android conectado.

Alteração documental preexistente na feature054 preservada fora desta entrega.

## Validação automatizada

Diretório remoto exclusivo:
`/home/jairomr/builds/babybuddy-for-android/pending-sync-icon.f3TiAK`.
Imagem `babybuddy-offline-flutter:3.38.3`, digest
`sha256:96b8eb4510d7d84fdb0c59eb2e989158ae1bae489c458ee5d53c1f60ca1c7587`.
Container limitado a 4 CPU/8 GiB; caches e chave persistente existentes.

- Flutter pub get --enforce-lockfile e gen-l10n aprovados.
- Formatação dos dois arquivos alterados e análise sem problemas.
- 35 testes existentes aprovados: offline_care, widget, tablet_layout e
  layout_spacing. Sem testes novos para esta alteração visual pequena.
- Log: artifacts/pending-sync-icon/check.log.
- Nenhuma jornada visual em Android conectado foi executada nesta validação;
  testes de widgets não substituem essa conferência.

## APK

Build release ARM64 3.5.1+46 aprovado em 152,4s. ApplicationId preservado:
org.babybuddy.preview.babybuddy_mobile. Certificado SHA256 confirmado:
6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172.
APK local: artifacts/pending-sync-icon/babybuddy-3.5.1.apk.
SHA256 igual no Jatobá e após transferência:
1f5673c8073093674d542177a6e2ba9a903b8eb6998f3361f842657857d56254.
Fontes publicados em main, commit 1541830.

## Publicação

AppRelease 7 publicado em https://babybuddy.gcl.app.br/, versão 3.5.1+46.
Download autenticado integral com checksum correspondente ao APK validado.
Oferta de atualização confirmada para a versão anterior, código 45.
Endpoint de download: /api/v2/app-releases/7/download/.
Evidências: platform-published.json e platform-update-check.json na pasta
artifacts/pending-sync-icon/. Nenhuma mudança ou implantação da API necessária.

## Correção de posição — 3.5.2+47

O usuário esclareceu e confirmou que a nuvem deve ficar ao lado do “+”, à
esquerda, mantendo o nome no centro. OfflineStatus foi movido para o grupo
leading; largura fixa de 104dp conserva 56dp do menu e 48dp para a nuvem.
centerTitle permanece habilitado e o grupo não muda de largura ao sincronizar.
Calendário, sino e configurações mantêm suas posições relativas à direita.

Validação em andamento no diretório remoto exclusivo
/home/jairomr/builds/babybuddy-for-android/left-sync-icon.v3u6Bk,
com a mesma imagem fixada e limites de 4 CPU/8 GiB. A primeira análise apontou
ícones legados ausentes no novo diretório; fetch-icons e flutter clean foram
executados no Docker antes de repetir os checks. Artefatos em
artifacts/left-sync-icon/. API não alterada.

Formatação aprovada, flutter analyze sem problemas e 16 testes existentes de
widget/tablet_layout/layout_spacing aprovados após recompor os assets.
A condição de visibilidade da fila não foi alterada nesta correção.

APK 3.5.2+47 ARM64 compilado em 152,6s, com applicationId e certificado
preservados. SHA256 do arquivo, igual no Jatobá e após transferência:
09f2a82c270c1d0bc078ec8edc1354a2aaf422571ab1db8aba09400a65a7e205.
Fontes da correção enviados à main no commit 01fae9c.
Validação visual física permanece pendente.

Publicado como AppRelease 8 em https://babybuddy.gcl.app.br/.
Download autenticado integral e checksum verificados; app-updates oferece
3.5.2+47 para a versão anterior 46. Evidências em
artifacts/left-sync-icon/platform-published.json e platform-update-check.json.
Endpoint de download: /api/v2/app-releases/8/download/.
