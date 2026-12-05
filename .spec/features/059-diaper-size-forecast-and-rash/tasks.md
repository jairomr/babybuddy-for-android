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
Alterações preexistentes de documentação preservadas. Nenhum commit, publicação,
implantação ou gravação no banco da família nesta entrega. Para usar os campos
novos, implantar a API com a migração core.0062 antes de distribuir o APK.

Comandos reproduzíveis e logs estão em artifacts/diaper-size-rash/:
backend-check.sh, android-check.sh, contract-build.sh, backend-final.log,
android-final.log e contract-build.log. android-final.log contém a suíte completa
aprovada e uma primeira falha de expectativa de idioma no contrato; os três
contratos finais aprovados e a compilação estão em contract-build.log.
