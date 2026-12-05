# Tarefas e evidências

- [x] Conferir os cards, fluxo de fraldas, rascunhos e contrato atual da API.
- [x] Identificar a projeção de peso já disponível nos relatórios.
- [x] Conferir que faixas de tamanho dependem do fabricante.
- [x] Registrar proposta e dependência de autorização do projeto irmão.
- [x] Definir referência: média dos mínimos e média dos máximos por tamanho.
- [x] Consolidar valores e fontes das tabelas para calcular as médias.
- [x] Confirmar autorização para alterar a API do projeto irmão (05/12/2026).
- [x] Implementar e validar contrato da API e migração.
- [x] Implementar resumo, escolhas opcionais, rascunhos e Diário no app.
- [x] Validar offline, compatibilidade, permissões e ausência de dados.
- [x] Executar análise/testes/build no Docker Jatobá.
- [ ] Validar no fluxo Android conectado ao servidor de testes.

Inspeção local em 05/12/2026: branch `feature/multiplatform-releases`,
HEAD `b03d78ae64de64c307a4c1ef6bead4572fade238`.
Alteração preexistente em feature054/tasks.md preservada.
A inspeção acima antecede a implementação. Evidências da execução a seguir.


## Validação automatizada

Destino isolado: `/home/jairomr/builds/babybuddy-for-android/diaper-size-rash.qALuLB`.
Backend: `babybuddy-pumping-test:20261205`, imagem
`sha256:050eddadb2cb0d91b4dd96c4398fb52a4e74fa9819dae6e3b066c54e85a449a7`.
Docker: backend 2 CPU/4 GiB, PostgreSQL descartável 2 CPU/2 GiB;
Flutter 4 CPU/8 GiB. Caches e assinatura persistentes reutilizados.

- uv sync --frozen --offline --check: 155 dependências conferidas, sem mudanças.
- makemigrations --check --dry-run: sem divergências; Black no escopo aprovado.
- 35 testes unitários backend aprovados; 90 linhas dos módulos de previsão,
  adaptador e formulário com 100% de cobertura. As 27 linhas executáveis
  adicionadas aos módulos existentes também foram cobertas, medidas por diff.
- SQLite: 39 testes, 36 aprovados e 3 condicionais de PostgreSQL ignorados.
- PostgreSQL 18: 28 testes aprovados, incluindo os casos concorrentes do estoque.
- Nenhuma gravação em servidor da família; fixtures sintéticas e bancos
  descartáveis em redes Docker sem publicação de portas.
- Traduções novas em todos os 31 arquivos ARB existentes: inglês e português
  preparados diretamente; demais idiomas com tradução automática inicial.
  Revisão por falantes desses idiomas não realizada.

Logs/cobertura em `artifacts/diaper-size-rash/`. A primeira execução apontou um
mock antigo de estoque sem current_size; o teste foi adaptado para isolar o novo
adaptador. Na suíte Flutter, o teste novo de edição buscava “Salvar”, mas o texto
real é “Salvar registro”; corrigido para usar a chave do botão.


### Flutter e integração HTTP

- Flutter 3.38.3, Dart 3.10.1, OpenJDK 21.0.8, Android build-tools 36.0.0.
- Imagem babybuddy-offline-flutter:3.38.3:
  sha256:96b8eb4510d7d84fdb0c59eb2e989158ae1bae489c458ee5d53c1f60ca1c7587.
- Formatação aprovada; flutter analyze sem problemas.
- 303 testes Flutter aprovados e 63 condicionais ignorados (contratos externos
  e prévias não executadas por essa suíte).
- 3 contratos HTTP aprovados separadamente contra backend sintético: resumo com
  média e prazo de tamanho, registro/releitura de assadura em português,
  reconexão offline com resposta perdida, doses/notas/contagens existentes.
- 32 testes nativos Robolectric aprovados, sem falhas ou erros.
- 31 catálogos ARB com 478 mensagens cada validados; rótulos Django novos em
  pt/pt_BR conferidos e compilados. O teste HTTP confirma “Assadura: Intensa”.
- A primeira tentativa do contrato HTTP inicializava binding de widget, que
  bloqueava HTTP real. Removido esse binding do teste de contrato. A expectativa
  passou a conferir o idioma efetivo pt-br e os catálogos foram recompilados.

Fluxo Android conectado não validado: Jatobá sem /dev/kvm, sem ADB no host e sem
Android identificado no inventário USB. Os testes de widgets/HTTP/Robolectric não
substituem essa validação. Nenhuma prévia simulada foi usada como comprovação.


### APK de homologação

Release ARM64 3.6.0+48 compilado em 141,7 s. Artefato local:
`artifacts/diaper-size-rash/babybuddy-3.6.0.apk` (45,8 MB).
SHA256 remoto e após transferência:
`962d13cce4827645aa2599536fcc2956c17f96bf42c90ca12d6de0df89df5e67`.
Certificado SHA256 preservado:
`6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
ADB no container: lista vazia. Manifesto salvo em apk-manifest.txt; relatórios
nativos em native-tests/. Containers e redes de teste removidos após a execução.

Fonte base Android b03d78ae64de64c307a4c1ef6bead4572fade238 e backend
8b61000ddd2a900242d51e66361bacfd0392190c, acrescidos do diff desta implementação.
Alterações preexistentes de documentação preservadas. Na homologação inicial,
ainda não havia commit, publicação ou implantação; nenhuma gravação de cuidados
foi feita no banco da família. A publicação posterior está registrada abaixo.

Comandos reproduzíveis e logs estão em artifacts/diaper-size-rash/:
backend-check.sh, android-check.sh, contract-build.sh, backend-final.log,
android-final.log e contract-build.log. android-final.log contém a suíte completa
aprovada e uma primeira falha de expectativa de idioma no contrato; os três
contratos finais aprovados e a compilação estão em contract-build.log.

## Publicação autorizada — 05/12/2026

- Android em main: `77daff89eb352e2d408b3a50da045bd4faf3be72`.
- API em master/tag v3.5.0: `9b9d0cd6107c5620a9f43f8584a6c2fa3da14d3f`.
- Suíte completa backend no Docker Jatobá: lint aprovado, 1.198 testes com cinco
  condicionais ignorados e um teste isolado aprovado. Log: api-release-check.log.
- Container Release [47574690360](https://github.com/jairomr/babybuddy/actions/runs/47574690360)
  concluiu image/deploy com sucesso. Imagem ghcr.io/jairomr/babybuddy:3.5.0,
  digest `sha256:2a8c9147bd96d1ab8c73ffc84632d1a4aa120974eb7d6845e14f8f0058887747`.
- Após um 502 transitório durante a troca, servidor respondeu health ok, opções
  vazio/mild/moderate/severe, size_forecast e leitura do histórico de fraldas.
  Verificação somente leitura dos cuidados; migração core.0062 compatível com o banco.
- APK 3.6.0+48 publicado como release 9 às 22:07:43 UTC (19:07:43 em Brasília).
  Download autenticado `/api/v2/app-releases/9/download/`, 45.783.875 bytes,
  SHA256 idêntico ao APK homologado e certificado preservado.
- `/api/v2/app-updates/` consultado como versão 47 e certificado existente
  oferece release 9. Respostas em platform-published.json, platform-update-check.json
  e api-live-verification.json dentro de artifacts/diaper-size-rash/.
- GitHub Flutter Releases 47574284059: validate/Windows/iOS aprovados. Build
  Android adicional falhou por ausência de ANDROID_KEYSTORE_BASE64; o artefato
  publicado é o APK assinado e validado no Jatobá. Nenhuma chave foi substituída.
- CI legado 47574284089 falhou ao instalar o pacote SDK obsoleto `tools`.
  Esse pipeline não produziu o APK Flutter publicado.
- CI inicial backend apontou apenas formatação de um teste no Python 3.14;
  commit `852d6bf0` corrigiu os mocks, sem alterar código de produção/tag.

Publicação concluída; validação física no fluxo Android conectado segue pendente.

Matriz corrigida [47574890082](https://github.com/jairomr/babybuddy/actions/runs/47574890082):
testes, lint e envio de cobertura aprovados em Python 3.11, 3.12, 3.13 e 3.14,
no commit `852d6bf0242733a7a7fa6de6e87f5648a272119e`.

## Correção da previsão solicitada — 05/12/2026

Removidos o corte de 30 dias e a expiração por idade da última pesagem. O usuário
pediu uma previsão direta da troca, sem várias datas: tamanho atual → próximo,
prazo aproximado e data em destaque. Datas intermediárias removidas do card;
o peso estimado, a faixa e a nota de recálculo continuam disponíveis.
O término do estoque foi conferido no código: não tem corte futuro; segue saldo
dividido pela média diária dos últimos sete dias (ou histórico disponível).

Execução isolada no Docker Jatobá:
`/home/jairomr/builds/babybuddy-for-android/diaper-forecast-fix.zllAaR`.
Imagens/digests iguais aos da primeira publicação, backend 4 CPU/6 GiB e Flutter
4 CPU/8 GiB. Fixtures e banco sintéticos; nenhum cuidado de teste na família.

- Backend: dependências frozen, lint e suíte completa aprovados (1.200 testes,
  cinco condicionais ignorados, mais um teste isolado). Onze unitários aprovados;
  100% das 43 linhas executáveis de core.diaper_size_forecast cobertas.
- Android: analyze sem problemas, formatação aprovada, 303 testes Flutter
  aprovados e 63 condicionais ignorados. Widget cobre o texto P → M em 84 dias,
  data 27/02/2027, fonte ampliada e temas, sem datas intermediárias.
- Textos atualizados nos 31 catálogos; 479 mensagens por catálogo validadas.
  Português/inglês revisados; demais traduções automáticas iniciais.
- API 3.5.1: commit a33e6a90301aa0b5a3ad5fcf54ff217ef5588dc5 e tag v3.5.1.
  Pipeline Container Release 47580537153; CI 47580533961 em acompanhamento.
- A pedido adicional do usuário, Cólica foi cadastrada no catálogo real de
  intercorrências (tipo 6); releitura do formulário confirmou a opção.
  Evidência local: artifacts/diaper-forecast-fix/colic-catalog.json.

Build/publicação da correção registrados abaixo após confirmação. A ausência de
dispositivo Android/KVM permanece; testes de widget não comprovam fluxo físico.

Validação final da correção: três contratos HTTP reais aprovados contra backend
sintético (previsão de 84 dias, assadura e replay offline). A linha alterada do
schema horizon_days também foi executada pelos unitários; log changed-lines-coverage.log.
CI backend 47580533961 aprovado integralmente em Python 3.11/3.12/3.13/3.14.
GitHub Flutter validate aprovado no run 47580572580; build Android adicional
continua sem a chave configurada. O APK de entrega foi compilado no Jatobá.

APK 3.6.1+49 ARM64 compilado em 151,5 s, package preservado, minSdk29/target36.
SHA256 `b9ecbb0da79105cee0c1f94d12dfe8955c5baccf0f025c94979560a3128ee2a7`.
Certificado SHA256 `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
Manifesto, assinatura e checksum após transferência conferidos; logs/artefato em
artifacts/diaper-forecast-fix/. Fontes Android em main: c0dd31327513c025933f3837d10a77fc3fdad5f9.

Correção publicada em 05/12/2026: API 3.5.1, imagem
`sha256:0ba74da5527c570b6185831b12ee70fb3c3100f035179f4c930f4065d88d0002`.
Pipeline image/deploy aprovado. Após a troca da versão (502 transitório), leitura
autenticada retornou status estimated, change_on 2027-02-27, days_until_change 84
e horizon_days nulo. Cólica permaneceu disponível no formulário (tipo 6).

APK 3.6.1+49 publicado como release 10 no atualizador. Download autenticado
`/api/v2/app-releases/10/download/` com SHA256 idêntico ao artefato homologado;
app-updates oferece release 10 ao app versão 48 com o certificado existente.
Evidências: api-live-verification.json, platform-published.json e
platform-update-check.json em artifacts/diaper-forecast-fix/.
Validação física no Android permanece pendente.

## Peso estimado na área de Peso — 05/12/2026

Pedido explícito do usuário: apresentar peso estimado em Peso. Removida a linha
de valor do card de fraldas; prazo/data da troca preservados. O relatório de
Peso inclui a métrica localizada ao lado da última medição real, sem gravar uma
pesagem ou inserir ponto calculado na série medida. O renderer existente de
Peso já usa os insights da API; não consulta estoque para obter a estimativa.

Execução no Docker Jatobá, destino exclusivo
`/home/jairomr/builds/babybuddy-for-android/weight-estimate-view.HnyITR`.
Mesmas imagens/digests registrados acima; backend 4 CPU/6 GiB, Flutter 4 CPU/8 GiB.
28 unitários backend aprovados: 194 linhas dos quatro módulos envolvidos com
100% de cobertura. Suíte completa: 1.203 testes, cinco condicionais ignorados e
um teste isolado aprovado. Lint e dependências frozen aprovados.

Flutter analyze sem problemas, formatação aprovada, 305 testes aprovados e 63
condicionais ignorados. Widgets verificam Peso com medido/estimado separados nos
dois temas e ausência de peso estimado nas fraldas. Três contratos HTTP reais
aprovados em backend descartável, incluindo relatório Peso 3,53 kg, última medição
3,45 kg e previsão de tamanho de 84 dias preservada. Sem cuidados de teste na
instalação da família; nenhuma alteração na mecânica de registro.

API 3.5.2: commit d05fb04cafd7a5175509ea0e66878136037e4eee e tag v3.5.2.
Pipelines 47582108882 (CI) e 47582112804 (Container Release) em acompanhamento.
App 3.6.2+50; build/publicação registrados abaixo após confirmação.
Validação física da tela conectada continua pendente.

APK 3.6.2+50 ARM64 compilado no Docker Jatobá em 153,5 s; pacote, versão e
assinatura conferidos. Fontes Android: 0f19695a554993af7c600093c01274b45005cec7.
SHA256 `56828fe7a2ba6af65765da515df556d4c95cb1162f9ac0d213b534c42d036659`.
Certificado SHA256 `6c51ef95bfb598e28ceec1eab2f1b7ee1e4541dd406ceaa7721a67130166a172`.
GitHub Flutter validate aprovado no run 47582189308. O build Android adicional
falhou por ausência de ANDROID_KEYSTORE_BASE64; a entrega usa o APK compilado e
assinado com a chave persistente do Jatobá. Sem mudanças nativas nesta revisão.

A leitura ativa da API 3.5.2 revelou o rótulo em inglês, apesar do valor correto.
Corrigidos os catálogos compilados pt/pt_BR na API 3.5.3, commit
74dc2ffee9bc4eb788f8d6aff88268eb718a8139. Regressão de tradução adicionada;
29 unitários backend, formatação e dependências frozen aprovados no Docker.

API 3.5.3 implantada pelo Container Release 47582643651, image/deploy aprovados,
imagem `sha256:cd877227a559a6eb2f9ee438e1fe1ead32a58c04cdf48c70651ab58e763834c3`.
Resposta ativa confirmou Peso estimado 3,53 kg em 05/12/2026; previsão de fraldas
preservada em 84 dias, 27/02/2027, sem corte de horizonte.

APK 3.6.2+50 publicado como release 11 em 05/12/2026. Download autenticado
`/api/v2/app-releases/11/download/` com checksum idêntico ao artefato validado;
app-updates oferece release 11 ao app versão 49 com o certificado existente.
Evidências em artifacts/weight-estimate-view/: api-live-verification.json,
platform-published.json e platform-update-check.json. Validação física pendente.

CI backend 47582640002: quatro jobs Python 3.11/3.12/3.13/3.14 aprovados na
API 3.5.3; 1.204 testes e o teste isolado, incluindo a regressão da tradução.
