# Android to Flutter migration

## Escopo e decisão atual

- Este repositório será migrado de Android nativo (Kotlin/Java e layouts XML)
  para Flutter/Dart, com Android como plataforma inicial.
- O usuário autorizou iniciar o desenvolvimento em 29/11/2026. A primeira
  entrega foi a fundação Flutter e uma nova interface navegável. O usuário
  solicitou corrigir a demonstração para usar API real e incluir cor da fralda.
  O endereço, usuário e senha devem ser informados no próprio app, como no
  legado; não solicitar dados de acesso pelo chat nem fixar o servidor.
  Plano e evidências em `.spec/features/003-server-connection-and-diaper-color/`.
- O tema antigo não precisa ser seguido: criar uma identidade visual nova,
  preservando os ícones reconhecíveis e a mecânica de registro dos cuidados.
- A API e a interface web são desenvolvidas separadamente em
  `/home/jairomr/projetos/babybuddy`. Consultar seus contratos para integrar o
  aplicativo; alterações nesse projeto não fazem parte deste plano.
- O objetivo é preservar os fluxos úteis do aplicativo atual e evoluir sua
  interface e integração. Flutter não implica transformar o app em uma WebView,
  migrar o frontend web ou entregar iOS, desktop e Flutter Web nesta etapa.
- Comunicar planos e resultados em português brasileiro. Usar inglês em nomes
  de classes, arquivos, métodos e testes. Textos de interface devem ser
  localizáveis, com inglês como fonte e português brasileiro como tradução.

## Telas do Flutter e validação no Jatobá

- Não criar telas, modos ou fluxos de demonstração no Flutter. Usar as telas
  que o usuário acessa pelo fluxo normal do aplicativo.
- Para apresentar ou validar uma tela, abrir o app Flutter, conectar ao servidor
  de testes do Jatobá pelo próprio app e usar os dados cadastrados nesse
  servidor. Percorrer o fluxo e conferir os controles, as permissões e o
  resultado das ações na sessão conectada.
- Aplicar a mesma regra às prévias e à reprodução das telas no Penpot. Usar
  o Dart da tela para montar os componentes editáveis e conferir o resultado
  com o app conectado. Um mock, uma imagem ou um teste isolado de widget não
  comprova que a tela entregue funciona nesse fluxo.
- Se o servidor de testes estiver indisponível ou faltar um dado necessário,
  registrar o que ficou sem validação. Não substituir a tela por uma simulação
  nem usar a instalação da família para testar gravações.

## Requisito de produto: preservar a mecânica dos registros

- O usuário considera a mecânica atual de registrar amamentação, alimentação
  e demais cuidados uma facilidade essencial. Preservá-la é requisito da
  migração, incluindo a sequência de ações, os atalhos e as escolhas diretas.
- Usar o aplicativo Android atual e o backup como referência de interação.
  Não basta oferecer os mesmos campos ou enviar os mesmos dados à API.
- Preservar iniciar/parar timers e o fluxo de concluir o registro, incluindo
  as escolhas de amamentação/alimentação, quantidades opcionais e notas
  conforme o comportamento existente. Inventariar os detalhes antes de portar.
- Aplicar o mesmo cuidado aos registros rápidos de fraldas, sono, extração
  de leite e demais atividades. Manter os rascunhos e as seleções que o app
  atual conserva durante o preenchimento.
- Não adicionar etapas obrigatórias, aumentar a quantidade de toques,
  esconder atalhos em menus ou substituir escolhas diretas por formulários
  genéricos como consequência da adoção de Flutter.
- Melhorias visuais devem manter a rapidez e o uso com uma mão. Qualquer
  proposta que altere essa mecânica deve ser apresentada ao usuário antes
  de ser implementada.
- A matriz de paridade deve registrar, para cada fluxo, estado inicial,
  sequência de toques, escolhas/defaults, comportamento ao cancelar ou
  retomar e resultado salvo. Comparar legado e Flutter com os mesmos cenários.
- Considerar a preservação dessa interação um critério de aceite das fases
  3 e 4, com testes de interação e comparação visual; build e equivalência
  dos dados enviados não comprovam, sozinhos, essa paridade.

## Regra obrigatória: builds e testes no Jatobá com Docker

- Este computador tem poucos recursos: usá-lo para leitura, edição, Git e
  transferência de arquivos. Não executar aqui builds, testes, emuladores,
  Gradle, Flutter, geração de assets ou instalação de SDKs/dependências.
- Executar builds, análise estática, formatação automatizada, testes unitários,
  testes de widgets e integração **em containers Docker no Jatobá**, via SSH.
- Usar o alias SSH `jatoba`; não embutir credenciais nem depender do IP atual.
- Criar futuramente um diretório remoto exclusivo e gravável pelo usuário,
  por exemplo `~/builds/babybuddy-for-android/<identificador-da-execucao>`.
  Confirmar o destino antes de sincronizar e não sobrescrever outros projetos.
- Versionar o Dockerfile e os scripts de sincronização/execução quando a
  implementação começar. Fixar versões de Flutter/Dart, JDK, SDK Android e
  ferramentas compatíveis; registrar a imagem efetivamente usada.
- Manter caches de Pub, Gradle e SDK no Jatobá. Excluir `.git`, credenciais,
  `local.properties`, caches e saídas de build da sincronização dos fontes.
  Evitar `rsync --delete` em diretórios compartilhados.
- Aplicar limites explícitos de CPU/memória aos containers e não interromper
  serviços existentes. Coletar APKs, relatórios e logs de cada execução.
- Testes instrumentados exigem dispositivo ou emulador Android. Verificar
  ADB/KVM no Jatobá e documentar o destino usado; testes de widgets não
  substituem essa validação. Se não houver destino, registrar a pendência.
- Não apontar testes que gravam dados para a instalação em uso pela família.
  Usar backend de teste isolado e dados sintéticos.

## Backup e referência anterior à migração

Backup criado em 29/11/2026, antes deste plano:

- Commit: `76044cb0e25c8903dc71e3d3be01ab6888ae0b82`.
- Branch local de referência: `backup/pre-flutter-20261129-163608`.
- Diretório externo ao checkout:
  `/home/jairomr/projetos/backups/babybuddy-for-android/20261129-163608/`.
- `source.tar.gz`: arquivos versionados do código atual.
- `repository.bundle`: histórico e referências Git disponíveis localmente.
- `README.txt`: origem, estado do checkout e instruções de restauração.
- `SHA256SUMS`: checksums dos arquivos; integridade verificada na criação.

O checkout estava limpo. O submódulo `3rdparty/zxing-cpp` não estava
inicializado: seu conteúdo não está incluído no backup, mas sua URL e o commit
`bdb857efae30f5f2abfcf3d626bf1156dc055bae` estão registrados pelo projeto.
Sua recuperação requer acesso ao repositório externo. O backup é local;
não houve envio para um serviço externo nem publicação da branch.

Não desenvolver na branch de backup. Para consultar código sem trocar a branch:

```bash
git show backup/pre-flutter-20261129-163608:app/build.gradle
```

Para restaurar, clonar `repository.bundle` em um novo diretório e seguir
`README.txt`. Não extrair o arquivo sobre o checkout em trabalho.

## Diagnóstico inicial verificado

- App nativo em `app/`, com código em
  `app/src/main/java/eu/pkgsoftware/babybuddywidgets/` e telas em
  `app/src/main/res/layout/`.
- Identidade atual: `eu.pkgsoftware.babybuddywidgets`, versão `2.6.4`,
  `versionCode` 54, Android mínimo 29 e `compileSdk`/`targetSdk` 37.
- Gradle Wrapper 8.14.3, Android Gradle Plugin 8.13.1 e Kotlin 2.2.0.
  O código configura Java 21, enquanto o CI e o verificador exigem Java 17.
  Isso é uma divergência observada, não uma falha de build já reproduzida.
- O build legado gera recursos com Make, Python, ImageMagick e Pandoc e usa
  ZXing C++ como submódulo. Não presumir que o build Flutter precisará manter
  essa cadeia; inventariar os recursos e suas licenças antes da conversão.
- Há testes JVM em `app/src/test` e testes Android em `app/src/androidTest`.
  `-PskipIntegrationTests` exclui `ClientV2IntegrationTest`, que consulta
  servidores definidos em `tools/babybuddy-version-array/versions`.
- SSH e acesso ao Docker do Jatobá foram verificados em 29/11/2026
  (Docker Engine 29.1.3). Nenhum build ou teste do app foi executado.
- A nova API do projeto irmão monta `/api/v2/` com autenticação por sessão.
  `api_v2/dashboard.py` oferece `/session/`, `/session/login/` e
  `/session/logout/`; o login exige CSRF. Não presumir que o token da API
  legada funcione automaticamente nesses endpoints.
- Revalidar versões, contratos e estado remoto ao começar a implementação.

## Estratégia de migração

Criar inicialmente o aplicativo Flutter em `mobile/`, mantendo o app nativo
como referência até a validação de paridade. A promoção para a raiz e a remoção
do legado só entram na fase final.

Organizar o Flutter por funcionalidade, separando telas e estado de
apresentação de repositórios, clientes HTTP e armazenamento. Manter regras
testáveis em Dart sem dependência de widgets; adicionar casos de uso quando
houver coordenação real de regras. Evitar uma reescrita abstrata sem necessidade.

Planejar `mobile/lib/app/` para composição, navegação e tema;
`mobile/lib/core/` para rede e armazenamento; `mobile/lib/features/` para
funcionalidades; `mobile/lib/l10n/` para traduções; `mobile/test/` e
`mobile/integration_test/` para as respectivas verificações.

Escolher bibliotecas de estado, HTTP, armazenamento seguro e leitura de QR
na fase de fundação, verificando manutenção, licenças e compatibilidade Android.
Persistir o lockfile. Não carregar todo o legado Kotlin/Java para dentro do
Flutter; usar integração nativa somente onde houver necessidade demonstrada.

## Plano por fases e critérios de conclusão

### 0. Inventário e contratos

- Mapear telas, ações, configurações, dados locais, autenticação e permissões
  a partir do código, `doc/` e inspeção do app quando houver ambiente remoto.
- Produzir uma matriz de paridade: fluxo atual, contrato, tela Flutter,
  testes necessários e estado de implementação/validação.
- Cobrir login por endereço/credenciais e QR, troca de criança, timers,
  alimentação, sono, tummy time, extração de leite, fraldas, notas, histórico,
  exclusão, abertura da edição web, configurações e ajuda.
- Inventariar rascunhos locais, notas dos timers e credenciais para definir
  migração ou necessidade explícita de novo login, sem perda silenciosa.
- Confirmar as operações reais de `/api/v2/`, cookies, CSRF, expiração e
  logout. Decidir e documentar a compatibilidade necessária com `/api/`.
  Consultar código e schemas atuais; o OpenAPI legado não descreve toda a v2.
- Saída: matriz e contrato documentados, incluindo lacunas que dependem da API.

### 1. Fundação Flutter e execução remota reproduzível

- Criar o projeto Android Flutter em `mobile/` e o ambiente Docker no Jatobá.
- Configurar navegação, tema compartilhado, localização inglês/pt-BR e limites
  entre apresentação, rede e persistência.
- Usar uma identidade de desenvolvimento distinta para instalar lado a lado
  com o app atual. Planejar identidade, assinatura e versionamento de produção
  antes de qualquer tentativa de atualização sobre uma instalação existente.
- Disponibilizar comandos remotos para `dart format --output=none
  --set-exit-if-changed .`, `flutter analyze`, `flutter test --coverage` e
  `flutter build apk --debug`, executados dentro do container em `mobile/`.
- Saída: APK de fundação compilado, análise e testes aprovados, comandos e
  versões registrados. Isso não representa conclusão da migração funcional.

### 2. Autenticação e seleção de criança

- Implementar endereço do servidor, login, armazenamento seguro da sessão,
  restauração, expiração, logout e seleção de criança.
- Preservar instalação em servidor próprio e subcaminhos de URL quando
  suportados pelo contrato. Definir tratamento de HTTP local e erros TLS.
- Validar credenciais inválidas, ausência de crianças, falta de permissão,
  servidor indisponível e reconexão. Não registrar segredos nos logs.
- Saída: sessão e seleção funcionando contra backend de teste, com testes
  unitários, de widgets e integração conforme o comportamento.

### 3. Paridade dos registros e timers

- Migrar fraldas e notas, depois timers e registros de alimentação, sono,
  tummy time e extração, seguindo a matriz da fase 0.
- Preservar ações rápidas, opções de alimentação, valores nulos, unidades,
  datas/fusos, rascunhos e associação entre timers e atividades.
- Reconciliar timers com o servidor ao retomar o app; tratar ações de outros
  cuidadores, falha de envio e toque repetido sem criar registros duplicados.
  Não introduzir reenvio automático de escritas sem garantia de idempotência.
- Migrar histórico paginado, exclusão e acesso à edição web.
- Saída: fluxos principais comparados ao legado e validados ponta a ponta.

### 3A. Quick Medication Logging — prioridade do novo Android

- Especificação: [.spec/features/001-quick-medication-logging/spec.md](.spec/features/001-quick-medication-logging/spec.md).
  O número da feature é um identificador, não altera a ordem das fases.
- Mostrar Medicações de hoje na tela principal da criança, com remédio,
  quantidade/unidade cadastrada, horário previsto e estado da dose.
- Preservar a rapidez observada na web: **Dei agora → Confirmar administração**,
  em dois toques a partir do cartão, sem digitar dados ou abrir o cadastro.
  Oferecer **Já dei antes** separadamente para informar o horário real.
- Reutilizar tratamentos e ocorrências da API; mostrar Dada e horário real
  somente após confirmação do servidor. Não criar um histórico independente.
- Incluir próximas doses e histórico; preservar intenção explícita para dose
  antecipada, idempotência, conflitos entre cuidadores e horário do servidor.
- Começar este incremento após a fundação e a autenticação; ele pode ser
  entregue junto da fase 3 e não depende da migração completa do calendário.
- A implementação da interface está autorizada. Para validar a administração de
  uma dose, usar um tratamento cadastrado no servidor de testes do Jatobá e
  conferir no app o estado retornado pela API após a confirmação.

### 4. Interface e recursos complementares

- Concluir QR, configurações, ajuda, créditos e traduções identificados no
  inventário. Preservar licenças e atribuições de imagens e bibliotecas.
- Validar uso com uma mão, legibilidade, fonte ampliada, leitor de tela,
  contraste, teclado e telas pequenas, com estados de carregamento, vazio,
  erro e sucesso. Verificar visualmente os temas claro e escuro implementados.
- Medicações e confirmação rápida de doses fazem parte do novo Android por
  solicitação explícita do usuário. Executar o incremento 3A sem alterar
  a mecânica preservada de amamentação, alimentação e demais registros.
- A migração completa do calendário, edição de tratamentos e demais recursos
  web permanece em incrementos separados; não presumir que já estão migrados.
- Saída: checklist visual e funcional com evidências das telas examinadas.

### 5. Transição e entrega

- Validar atualização, assinatura, identidade, versão e migração de dados
  locais em uma instalação de teste antes de substituir o app anterior.
- Produzir APK de homologação e relatórios no Jatobá. Build aprovado não
  substitui instalação e teste real; registrar separadamente cada evidência.
- Só remover o legado depois da paridade e da validação da transição,
  preservando o backup. Publicação em loja fica fora desta etapa de planejamento.
- Saída: aplicativo Flutter funcional, critérios atendidos e procedimento de
  recuperação documentado, incluindo limites de compatibilidade dos dados.

## Acompanhamento e validação

- Ao implementar, detalhar cada fase em `.spec/features/NNN-english-name/`,
  com `spec.md`, `plan.md` e `tasks.md`; manter este plano geral atualizado.
- Registrar comando remoto, revisão dos fontes, imagem Docker, resultado,
  artefatos e pendências. Não marcar fases concluídas apenas pela criação de arquivos.
- Testar regras, serialização, autenticação, paginação e erros em isolamento;
  testar interações com widgets e jornadas essenciais com integração Android.
- Mudanças somente documentais exigem revisão de conteúdo e diff; não executar
  build nem criar testes artificiais para validar este plano.

Estado atual: backup verificado; fundação Flutter e interface de demonstração
entregues com APK debug, análise estática, 20 testes e prévias renderizadas no
Docker do Jatobá. Visual novo com ícones originais preservados. Evidências em
[Flutter Interface Foundation](.spec/features/002-flutter-interface-foundation/tasks.md).
Integração real com API v2, login configurável e cor da fralda implementados
na feature 003; análise, 25 testes e contrato HTTP integrado aprovados; APK
0.2.0+2 gerado e entregue por download LAN. O servidor de
testes existente no k3s foi verificado; testes com escrita usam container e banco
separados, da mesma imagem do backend implantado. Paridade completa, validação
instrumentada Android e migração de dados locais continuam pendentes.
O usuário autorizou acesso ao k3s pela LAN: endpoint atual
`http://192.168.10.1:18766`, configuração/reversão em `tools/k3s/README.md`.
O endereço continua configurável no app; não foi fixado no cliente.

## Diário: acesso à plataforma web

O usuário solicitou botão visível no Diário para abrir a plataforma, preservando
acesso ao registro pela web como no legado. Implementação na feature 004:
endereço configurado no app, navegador externo e rota hash da nova interface
para o registro selecionado. Nunca transportar senha/cookies do app na URL.
O navegador pode solicitar login próprio. APK 0.2.1+3 compilado no Docker do
Jatobá, análise e 27 testes aprovados. Abertura em navegador de dispositivo real
ainda depende de validação no aparelho.

## Foto da criança

Exibir `children[].picture` da API no cartão da criança selecionada e no seletor,
com inicial do nome quando ausente ou indisponível. Atualizar ao recarregar os
dados, sem trocar ou gravar fotos no servidor. Não enviar cookies a outra origem.
Implementação e evidências na feature 005; APK 0.2.2+4, análise e 30 testes
aprovados no Docker do Jatobá. Validação no aparelho permanece pendente.

A partir de 0.2.2 a chave debug fica persistente no Jatobá, fora do checkout,
em `~/builds/babybuddy-for-android/signing/debug.keystore`. Não apagá-la,
regenerá-la nem copiá-la ao Git. O build falha se a chave não existir. As prévias
anteriores usaram chaves descartáveis diferentes; preservar rascunhos antes de
reinstalá-las. Ver diagnóstico e certificado público na feature 005.

## Contagens regressivas reutilizáveis

O usuário adicionou contagens, como “Arroto”, na plataforma e pediu a mesma
mecânica no Android. Usar `/api/v2/countdowns/` e cadastros reutilizáveis, não
inventar um cronômetro de arroto no domínio legado. O servidor determina o prazo,
conclui via worker e aceita notas posteriores; “concluído” não significa que o
bebê arrotou. Plano/contratos/evidências na feature 006. Testes com escrita somente
em backend descartável no Docker do Jatobá. Aviso visual em primeiro plano nesta
entrega; push/alarme nativo com o app fechado permanece pendente.
APK 0.3.0+5 entregue com a mesma assinatura da 0.2.2; análise, 34 testes,
2 cenários HTTP integrados e prévias claro/escuro aprovados no Jatobá.

## Personalização Maria Morgana

- Nome solicitado para o aplicativo e APK: Maria Morgana. Label Android e
  título localizado alterados nos fontes; preservar applicationId e assinatura.
- Usar a foto existente no cadastro da criança, conforme esclarecido pelo usuário.
  Foto obtida por leitura no backend k3s e incorporada sem modificar a imagem;
  enquadramento por drawable XML. Feature 007 registra o plano e a validação.
- Preparar ícones e compilar no Docker do Jatobá,
  validar nome/ícone/assinatura e entregar `Maria-Morgana.apk` pela LAN.
  A foto do launcher é fixa no APK; atualizar o cadastro não a troca automaticamente.
- APK 0.3.1+6 entregue como Maria-Morgana.apk; análise e 34 testes aprovados,
  nome/ícone compilados e assinatura persistente verificados no Docker Jatobá.
  Conferência visual no launcher do aparelho permanece pendente.

## Eventos e notificações Android

- Feature 008: tela nativa de eventos por mês/criança, criação, edição e
  cancelamento via API v2; agenda de remédios a partir dos tratamentos existentes.
- Preferência do usuário: remédios no horário e eventos 15 minutos antes.
  Alarmes locais Android, permissão de notificações e opção de alarmes exatos.
  Restaurar após reboot/atualização, cancelar no logout e remover lembretes
  de doses já dadas e eventos cancelados ao sincronizar.
- Sincronizar todos os filhos acessíveis, independentemente da seleção na tela.
  Janela de três dias da API, renovada ao abrir/atualizar e em primeiro plano;
  até 256 alarmes, com horizonte conservador mostrado na tela.
  Não há push ou consulta à API com app fechado nesta entrega; alterações
  feitas na plataforma exigem sincronização. Não marcar entrega real de
  notificação como validada apenas pelo build/testes Dart.
- APK 0.4.0+7 entregue, assinatura preservada. Análise, 40 testes, três
  contratos HTTP e prévias claro/escuro aprovados no Docker do Jatobá.
  Teste de entrega de notificações no aparelho permanece pendente.

## Referências técnicas

### Diagnóstico do servidor público — 29/11/2026

O usuário passou a usar `https://babybuddy.gcl.app.br/`. GET da sessão responde
200, mas login do APK e navegador responde 403. Diagnóstico no Docker Jatobá,
com formulário clássico vazio e CSRF anônimo válido (sem tentar credenciais ou
gravar cuidados), confirmou a resposta: origem HTTPS ausente nas origens
confiáveis. Isso não prova que essa variável fosse necessária antes: a mesma
origem é aceita sem CSRF_TRUSTED_ORIGINS quando Django reconhece HTTPS.
O usuário confirmou que nunca precisou informá-la. A imagem LinuxServer antiga
usa Nginx → Gunicorn em 127.0.0.1:3000; a nova recebe o proxy externo diretamente
em :8000, e os logs mostram 10.11.0.6. Gunicorn confia por padrão apenas em
127.0.0.1/::1 para interpretar HTTPS encaminhado. Hipótese principal: mudança
no reconhecimento de HTTPS após remover Nginx interno; confirmar cabeçalhos e
configuração efetiva do proxy ativo antes da correção. Reprodução isolada na
imagem antiga confirmou origem aceita com HTTPS reconhecido e rejeitada como
HTTP, mantendo a lista de origens confiáveis vazia. Adicionar a origem pode
resolver o sintoma, mas não comprova a causa da regressão.
Destino de produção ainda não identificado nesta conversa; nenhuma
configuração desse servidor foi alterada. Não contornar CSRF no APK nem fixar
esse endereço no cliente. Validar novamente após a configuração ser aplicada.

- [Arquitetura Flutter](https://docs.flutter.dev/app-architecture/guide)
- [Testes Flutter](https://docs.flutter.dev/testing/overview)
- [Build e distribuição Android](https://docs.flutter.dev/deployment/android)

## Sincronização estável e oferta de notificações

Feature 009: usar a amamentação como referência e preservar seu funcionamento.
Contagens devem manter relógio, controles e dados durante atualização em segundo
plano; impedir que leituras antigas sobrescrevam ações novas. Não confundir
sincronização com gravação. Oferecer notificações no primeiro acesso autenticado,
respeitar recusa e conservar configurações em Eventos. Validação em andamento;
WebSocket não faz parte desta correção de estado da interface.

## Notificações de contagens

Feature 010 corrige a ausência de contagens no agendamento Android. Início
confirmado agenda e cancelamento remove o alarme específico sem apagar remédios
ou eventos. Notificar prazo encerrado, sem afirmar realização do cuidado. Manter
identidade do aviso entre running/completed e respeitar permissões. Na tela de
Contagens, oferecer ativação e acesso a alarmes exatos. Testes nativos Robolectric
no Docker Jatobá complementam os testes Dart, sem substituir entrega no aparelho.

Feature 010 entregue no APK 0.4.2+9: análise, 50 testes Dart e 3 testes nativos
Robolectric aprovados no Docker Jatobá; assinatura preservada e download LAN
verificado. Confirmação da notificação no aparelho físico permanece pendente.

## Resumo diário

Feature 011: aba Resumo por criança. O usuário definiu que mamadas conta toda
alimentação junta. Incluir fraldas, sono, extração, tempo de bruços e anotações;
quantidade diária e tempo desde último registro, inclusive anterior ao dia.
Contagem pelo início, dia no fuso do aparelho explícito, duração recortada ao dia.
Usar dados completos da API de gráficos, não apenas primeira página do Diário.
Preservar ícones, permissões, sincronização sem apagar conteúdo e fluxo de cuidados.

## Resumo diário e alertas de intervalo — features 011 e 012

- Nova aba Resumo: quantidade diária e tempo desde último cuidado, por criança.
  Toda alimentação é contada junta. **O intervalo de alimentação começa na
  finalização**, não no início. Timer ativo não reinicia o intervalo.
- Quantidade diária usa início do registro e dia no fuso do aparelho; duração é
  recortada ao dia e une sobreposições. Dados completos via activity-charts e
  último registro por tipo via histórico, sem truncar na primeira página.
- Alertas configuráveis de alimentação e fralda, independentes e por criança/
  servidor/usuário neste aparelho. Desativados inicialmente, sem intervalo
  sugerido. Usuário informa horas e minutos em campos separados. Novo registro confirmado reinicia o prazo.
- Uma notificação por registro/intervalo, com permissão Android e alarme local.
  Alterações de outros aparelhos dependem de sincronização; manter esse limite
  visível. Nunca declarar teste físico de notificações com base em Robolectric.
- Planos: `.spec/features/011-daily-care-summary/` e
  `.spec/features/012-care-interval-alerts/`. APK 0.5.0+10 entregue na LAN;
  análise, 67 testes Dart/widgets e 4 Robolectric aprovados no Docker Jatobá.
  Prévia claro/escuro e assinatura conferidas; entrega no aparelho pendente.

## Cores dos intervalos no Resumo — feature 013

O tempo desde alimentação/fralda usa o intervalo salvo por criança: cor atual
abaixo de 80%, amarelo de 80% até o limite, vermelho após ultrapassar. Percentuais
80%/30% do pedido se sobrepõem; interpretação de 80% comunicada, sujeita à resposta
à pergunta de esclarecimento. Sem intervalo/registro, manter cor atual. Indicador
visual independe da permissão de notificações; alimentação continua desde o fim.
Plano e validação em `.spec/features/013-summary-interval-colors/`.

Feature 013 entregue no APK 0.5.1+11: análise, 71 testes Dart/widgets e 4 testes
Robolectric aprovados no Docker Jatobá; prévias claro/escuro e assinatura
conferidas, download LAN HTTP 200. Cache Maven persistente no runner evita baixar
a dependência Android do Robolectric a cada container. Sem teste físico nesta entrega.

## Notas, tags e anexos — feature 014

Integrar melhorias atuais da API em notas: sugestões de tags com categoria/cor,
nomes livres, anexos múltiplos privados e leitura/edição pelo Diário. Preservar
atalho/ícone e rascunhos por conta/criança. Multipart com CSRF/sessão, arquivos em
fluxo, limites da API (20 por envio, 10 MB cada e 90 MB totais), uploads_enabled e permissões.
Seletor Android sem acesso amplo ao armazenamento; nunca passar sessão na URL.
Não reenviar automaticamente nota/anexos após resposta incerta. Plano e evidências
em `.spec/features/014-note-tags-and-attachments/`. API/web fora do escopo de edição.

Feature 014 entregue no APK 0.6.0+12: notas com tags por categoria/cor, anexos,
rascunhos e abertura/edição pelo Diário. Análise, 81 testes Dart/widgets, 7 testes
nativos e contrato HTTP específico de notas aprovados no Docker Jatobá. Prévias
claro/escuro e assinatura igual à 0.5.1 conferidas; download LAN disponível.
Contrato validado com fontes da API `1af88ab0` em backend sintético descartável,
sem alterar API/web ou banco da família. Limites: 20 arquivos por envio, 10 MB
cada, 90 MB totais. Teste físico do seletor e da abertura externa permanece
pendente; execução completa dos contratos HTTP não foi concluída nesta entrega.

## Catálogo de alimentos — feature 020

Trazer busca e favoritos por criança, múltiplos alimentos por refeição, quantidade/
unidade por alimento e avaliação opcional 1–5. Consumir o formulário da API atual;
criar novos alimentos somente junto com a refeição. Preservar timer e rascunhos,
com unidades e porções por conta/criança. Conversão de unidades feita pelo servidor.
Amamentação conserva escolhas de lado e duração; fórmula/fortificado usam volume
com mamadeira e alimentos usam com ajuda/sozinho, conforme contrato atualizado.
Detalhes em `.spec/features/020-food-catalog/`. Relatórios/resumo analítico da web
são separados deste incremento de registro. Validação física permanece necessária.

Feature 020 entregue no APK 0.9.0+16: 107 testes Dart/widgets, sete nativos,
contrato HTTP de alimentos e prévias claro/escuro aprovados no Docker Jatobá.
Análise sem problemas, assinatura preservada e download LAN HTTP200 conferidos.
Validação em aparelho físico ainda pendente.

## Registro direto de comida — feature 021

Pedido explícito: chamar de Comida e oferecer botão com o ícone original de
alimentos na tela inicial, abrindo o formulário com tipo definido, sem timer.
O formulário direto usa rascunho próprio por criança/conta e não altera timer
nem rascunho de amamentação. A API recebe `solid food`, start=end no instante
atual do servidor e nenhum timer_id; não há duração cronometrada. Catálogo,
método, porções, unidades, avaliações e notas permanecem disponíveis.
Plano/evidências em `.spec/features/021-quick-food-entry/`.

Feature 021 entregue no APK 0.9.1+17: análise, 110 testes Dart/widgets, sete
nativos e contrato HTTP aprovados no Docker Jatobá. Botão/formulário conferidos
em prévias claro/escuro; assinatura preservada e download LAN HTTP200.
Validação no aparelho permanece pendente.

## Botão Banho e último seio — feature 022

Tempo desde o último banho deve ficar dentro do mesmo botão clicável, sem cartão
externo redundante. Ao escolher Ambos na amamentação, mostrar Último seio opcional
com Esquerdo/Direito; tocar novamente limpa. Preservar a escolha no rascunho por
conta/criança, inclusive ao fechar/retomar. Enviar last_breast left/right apenas
para Ambos, sem levar uma escolha antiga para outro método. Não descartar escolha
explícita se o servidor não oferecer esse campo. Plano/evidências na feature022.

Feature 022 entregue no APK 0.9.2+18: análise, 112 testes Dart/widgets, sete
nativos e contrato HTTP last_breast aprovados no Docker Jatobá. Prévias
claro/escuro inspecionadas, assinatura preservada e download LAN HTTP200.
Teste da nova versão no aparelho permanece pendente.

## Aba Marcos — feature 023

Marcos entre Remédios e Diário no menu inferior. A referência à plataforma é o
visual dos cards e o destaque vermelho, não a seleção de sua janela móvel.
Pendentes acumulam todos os marcos já aplicáveis e ainda não atingidos até o
fim do período; atingidos são filtrados pela data real da conquista dentro do
período. Período mensal, atual limitado a hoje, com navegação para meses anteriores.
Usar também reports/milestones-achieved para não perder conquistas recentes de
marcos antigos que milestones/ pode omitir. Cards vencidos: borda, título e estado
vermelhos, além de texto/ícone. Manter resumo da tela Hoje e ações existentes.
Sem mudanças na API/web. Plano e evidências em `.spec/features/023-milestones-tab/`.
A feature023 mantém os dois botões pedidos: registro rápido em hoje e Visto antes
com data escolhida, inclusive ao consultar meses anteriores. Não usar o fim do
período consultado como data automática da conquista.

Feature 023 entregue no APK 0.10.0+19: análise, 114 testes Dart/widgets, sete
nativos e contrato HTTP de períodos aprovados no Docker Jatobá. Prévias com
vermelho/dois botões e navegação inspecionadas; assinatura preservada e download
LAN HTTP200. Validação no aparelho permanece pendente.

## Intervalos no perfil da criança — feature 024

O perfil agora é a fonte dos intervalos de alimentação e fralda. Ler
feeding_interval_minutes, diaper_interval_minutes e diaper_daily_target do
dashboard; meta diária equivale a 1440/meta minutos, preservando frações.
Campos vazios desativam o alerta. Preferências locais antigas não prevalecem.
Sincronizar todos os filhos acessíveis e remover os alarmes desativados/removidos.
Alimentação continua desde o fim do registro. Cores do Resumo usam esses valores
mesmo com notificações Android desativadas; permissão e oferta permanecem locais.
A tela de intervalos apenas apresenta o perfil e a permissão Android. Mudanças
na plataforma exigem sincronização; não há leitura com o app fechado.
Plano e evidências em `.spec/features/024-profile-care-intervals/`.

Feature024 entregue no APK0.11.0+20: análise,118 testes Dart/widgets, sete
nativos e contrato HTTP de perfis aprovados no Docker Jatobá. Prévias claro/escuro
inspecionadas, assinatura preservada e download LAN HTTP200. Notificações no
aparelho físico permanecem pendentes de validação.

## Caixa de notificações — feature 025

Sino no topo ao lado do menu, com contador de não lidas. Histórico das últimas100
notificações emitidas pelo Android desde esta versão; não há API de inbox/read
status no backend inspecionado. Registrar após publicação nativa, sem inventar
histórico a partir de agendamentos. Lista por conta/servidor, mais recentes
primeiro, título/conteúdo/data e Marcar como lida persistente. Leitura não salva
cuidados ou doses e não altera alarmes. Desativar notificações preserva histórico;
logout limpa. Sincronização dos alarmes não apaga histórico. Detalhes na feature025.

## Idiomas da plataforma — feature 026

Oferecer as 28 opções da plataforma em um select compacto, inclusive no login.
Inglês fonte e português brasileiro existente preservados; variantes regionais
explícitas e hebraico RTL. Seleção persistida no aparelho e usada no cabeçalho
Accept-Language e nos lembretes nativos. Catálogos novos reaproveitam gettext da
plataforma e tradução automática inicial para mensagens exclusivas do Android;
revisão por falantes permanece pendente. Não traduzir conteúdo dos cuidadores.
Plano e evidências em `.spec/features/026-platform-languages/`.

Feature025 entregue no APK0.12.0+21: análise sem problemas,120 testes Dart/widgets,
nove testes nativos e quatro prévias claro/escuro aprovados no Docker Jatobá.
Assinatura preservada, download versionado HTTP200. Snapshot testado anterior
à integração concorrente026 de idiomas, cujas alterações locais foram preservadas.
Emissão/retomada e leitura em aparelho físico permanecem pendentes.


Feature026 entregue no APK0.13.0+22: 28 opções no select, catálogos de 333
mensagens, análise sem problemas,151 testes Dart/widgets,10 testes nativos e
prévias claro/escuro aprovados no Docker Jatobá. Assinatura preservada e download
versionado HTTP200. Snapshot anterior às alterações concorrentes de alertas da
0.14, que foram preservadas no checkout. Tradução automática com correções
pontuais; revisão linguística completa e teste no aparelho pendentes. Novas
mensagens devem entrar em todos os catálogos. O runner regenera l10n antes dos
testes para não validar textos gerados antigos.

## Alertas no topo de Hoje — feature 027

Hoje passa a reunir os cards em alerta, abaixo da identificação da criança:
doses não dadas a partir de15 minutos antes, intervalos vencidos de alimentação/
fralda e marcos com prazo vencido ainda não atingidos. Pergunta opcional enviada
sobre incluir também marcos dentro do prazo; por enquanto usar apenas vencidos,
conforme interpretação comunicada. Retirar os blocos gerais de remédios e marcos
de Hoje, mantendo Remédios/Marcos no menu inferior e os cuidados rápidos.

Doses antigas não podem desaparecer na virada do dia: consultar tratamentos
paginados e seus calendários, incluindo meses anteriores e margens para fusos,
sem usar apenas upcoming de hoje. Confirmação continua Dei agora/Confirmar ou
Já dei antes. Marcos conservam marcar hoje/data anterior. Alimentação conta
desde a conclusão; fralda usa intervalo/meta do perfil. Atualizar ao retomar,
a cada minuto em primeiro plano e após operação confirmada, sem gravar cuidados
por sincronização. Erro mantém os últimos cards com aviso. Planos na feature027.

Feature027 entregue no APK0.14.0+23: análise sem problemas,155 testes Dart/widgets,
dez nativos e contrato HTTP de dose antiga aprovados no Docker Jatobá. Quatro
prévias claro/escuro conferidas; assinatura preservada e download LAN HTTP200.
Os28 idiomas da feature026 estão incluídos, com novas mensagens em todos os
catálogos. Teste no aparelho físico permanece pendente.

## Pular dose de remédio — feature 028

Autorização explícita de 01/12/2026 inclui alterações da API no projeto irmão
para esta feature (041 no backend). Pular → Confirmar que não foi dada grava
status skipped em DoseAdministration, sem criar Medication. Apenas a ocorrência
é resolvida; tratamento/próximas doses preservados. Card permanece em Remédios/
calendário como Não dada e sai de Alertas após resposta confirmada. Remover seu
alarme imediatamente, sem depender de uma recarga da API. Permissões, CSRF,
assinatura do tratamento, unicidade, conflitos e idempotência preservados.
API antiga sem can_skip não oferece o botão. Publicação do backend é separada
à implementação; requer migração careplans.0005. Planos/evidências na feature028.

Feature028 entregue como APK0.14.1+24: análise,160 testes Dart/widgets,11 nativos,
contrato HTTP com API nova e seis prévias aprovados no Docker Jatobá. Backend
SQLite/PostgreSQL, upgrade e concorrência validados; unitários com100% no escopo
alterado. Assinatura preservada e download LAN HTTP200. API ainda não publicada;
o botão depende dessa atualização. Validação no aparelho permanece pendente.

Publicação posterior confirmada em01/12/2026: API1.0.12 disponibilizou Pular dose;
a pedido do usuário, versão principal passou para3.0.0 mantendo /api/v2/.
Tag v3.0.0, commit edcc091ede4f989e31bb47a723848c0c66adcf53,
workflow46642952784 com imagem/deploy aprovados. API pública documenta skip;
frontend público com novo buildId bebb8f64-6044-44c9-8192-0b523e05ac21 e estado
Não dada. Evidências em artifacts/skip-dose/public-3*. Sem escrita em produção.

## Atividades, Resumo/Diário e calendário semanal — feature029

Menu inferior: Hoje, Remédios, Marcos, Atividades, Resumo. Diário segue o Resumo
na mesma tela; atalho de cuidados recentes abre essa seção. Atividades oferece
um botão por definição ativa, preservando iniciar/concluir e rascunhos; orientações
ficam expansíveis. Cadastro da atividade e troca da criança refletem os atalhos.
Idade abaixo do nome vem de birth_date do perfil, com meses/anos de calendário.
Ícone no topo abre semana navegável e criação de evento na data selecionada.
Eventos entram em Alertas uma hora antes, até o fim; sem término, até meia-noite
local (interpretação comunicada). Notificação Android de eventos continua15min
antes: este pedido alterou a exibição em Hoje. Sem novas alterações de API/web.

APK0.15.0+25 entregue na LAN:167 testes Dart/widgets,11 nativos, contrato HTTP
sintético e dez prévias claro/escuro aprovados no Docker Jatobá. Após ajuste visual,
sete testes pertinentes, incluindo troca da criança, e análise passaram novamente.
Assinatura preservada; manifesto dos233 fontes e hashes conferidos. Download
Maria-Morgana-0.15.0.apk HTTP200. Plano/evidências na feature029; uso no aparelho
e entrega real de notificações permanecem pendentes.

## Tablet Android — feature030

Mesmo aplicativo e assinatura para celular/tablet. Layout depende da janela:
menu lateral desde840dp, inferior abaixo disso; duas colunas de cuidados/doses/
resumo desde760dp úteis, ampliando esse limite com a fonte. Alturas naturais,
sem esconder escolhas ou acrescentar toques. Estado de atividades e formulários
preservado na rotação; janela dividida usa versão compacta. Calendário até960dp,
formulários inferiores até640dp e telas auxiliares até840dp.
Android mínimo10 preservado. Plano/evidências na feature030. Testes de widgets
simulam retrato/paisagem/tela dividida; validação em tablet físico permanece
pendente e não deve ser inferida de build/prévias.

Feature030 entregue no APK 0.16.0+26 universal (ARMv7, ARM64, x86_64): análise,
171 testes Dart/widgets e 11 testes nativos aprovados no Docker Jatobá; 28 prévias
geradas, amostras de retrato/paisagem e dos dois temas inspecionadas. Após ajuste
visual do fundo lateral, quatro testes de tablet e prévias em paisagem repetidos.
Assinatura preservada, fontes/hashes conferidos e download LAN HTTP200.

## iOS, Windows e GitHub Releases — feature031

Pedido explícito em01/12/2026 amplia a plataforma inicial: gerar iOS/Windows e
salvar esses builds e o APK nas Releases do GitHub. Builds nativos em runners
GitHub Actions estão autorizados como exceção à execução exclusiva no Jatobá;
nada de builds/testes no computador local. iOS sem assinatura foi confirmado.
Usuário autorizou armazenar a chave Android existente no Secret
ANDROID_KEYSTORE_BASE64 do repositório; nunca inserir chave no Git/artifacts.

Mesmo app/API, com adaptadores de navegador e arquivos iOS/Windows. Alarmes e
histórico nativo de notificações continuam exclusivos do Android; não oferecer
ativação nas outras plataformas. Alertas em tela continuam funcionando.
Planos em feature031 e procedimento em tools/releases/README.md. A publicação
só é concluída após conferir jobs e arquivos efetivos da Release. Testes em
aparelhos iOS/Windows e futura assinatura Apple permanecem separados.

## Widgets Android e nome original — feature032

Nome solicitado volta a Baby Buddy, versão 3.0.0+28; preservar applicationId,
assinatura e ícone atual. Widgets por conta/servidor/criança: alimentação inicia
no widget e Parar abre o app para método, com horário de término preservado no
rascunho. Fralda oferece xixi/cocô/cor e Salvar diretamente. Comida abre formulário
pré-selecionado sem timer para completar e salvar. Atalho fixado abre a criança.

Escritas de widget usam sessão segura existente e API real, com confirmação do
servidor, bloqueio durante envio e sem reenvio automático após resposta incerta.
Nenhuma credencial é copiada para RemoteViews/intents. Widgets de outra conta ou
criança removida não podem redirecionar o registro para outra criança. Atualizar
timer consulta o servidor; não há polling contínuo com o app fechado. Testes e
builds no Docker Jatobá; teste no launcher/dispositivo real é evidência separada.
Plano e resultados em `.spec/features/032-home-widgets/`.

Feature032 entregue em APK release 3.0.0+28 na LAN: análise aprovada, suíte com
179 testes Dart/widgets e três novos cenários de navegação (nove casos pertinentes
revalidados), 16 testes nativos e três prévias Android inspecionadas. Nome,
versionCode, arquiteturas e assinatura conferidos. ADB sem dispositivos e KVM
ausente; interação real no launcher/serviço ainda pendente. Sem nova publicação
GitHub/iOS/Windows nesta entrega. Evidências completas em feature032/tasks.md.


## Cards dos widgets — feature 033

Widgets seguem o tema claro/escuro/sistema e os cards do app. Fralda oferece
xixi, cocô, todas as cores, pomada e Salvar diretamente. Alimentação e fralda
mostram tempo desde o último registro confirmado e sua data/hora; alimentação
conta desde o fim, separada do timer ativo. Intervalos do perfil: verde antes
de 80%, amarelo desde 80%, vermelho após ultrapassar; meta diária de fraldas
tem precedência. Redesenho local não consulta servidor; sincronização pelo app
ou atualizar do widget. Alarmes inexatos podem atrasar a mudança visual.

APK 3.0.1+29 compilado no Docker Jatobá, análise limpa, 184 testes Flutter
aprovados (47 condicionais ignorados), 19 nativos e prévias claro/escuro.
Assinatura preservada. Evidências em .spec/features/033-widget-care-cards/.
Validação física no launcher permanece pendente; widgets existentes podem
exigir redimensionamento ou adição novamente.

## QR App Pairing — 2026-12-01

Feature 034 adiciona conexão Android por QR/token individual, mantendo senha.
Exige backend feature 043 (`POST /api/v2/session/connect/`), ainda sem implantação
nesta tarefa. Sessões vinculadas são invalidadas por revogação/rotação. Token não
é persistido no aparelho. Validação Docker Jatobá: 195 testes Flutter, 11 unidades
direcionadas com cobertura >=95%, 19 testes nativos e integração HTTP real com
backend descartável. Prévia de login, pareamento e erro de câmera em claro/escuro.
Captura em aparelho físico continua pendente. Detalhes e APK em feature 034.

## Atualização SSE dos widgets — feature035

Usuário autorizou em02/12/2026 implementar SSE no aplicativo e no projeto irmão
(API feature046). Avisos invalidam leituras de crianças, alimentação, fraldas e
timers; consultar REST para dados confirmados. Reconexão com último ID, leituras
agrupadas, sem repetir escritas. Corrigir amostragem do relógio antes das próximas
requisições/gravação para não descontar latência do tempo desde a última troca.

Android usa serviço dataSync com notificação para widgets e recuperação periódica
via JobScheduler (15min solicitados, inexatos). Logout/último widget cancelam ambos;
limites Android/Doze continuam aplicáveis, sem promessa de SSE permanente. Não
confundir testes de parser/HTTP/Robolectric com entrega no launcher físico.
Fontes e evidências em `.spec/features/035-widget-live-updates/`. Não houve
implantação da API de produção nesta tarefa.

APK3.0.3+31 entregue na LAN, assinatura preservada e SHA256 do download conferido.
202 testes Flutter,26 nativos, contrato HTTP SSE por Nginx e análise aprovados;
ajustes finais tiveram13 testes pertinentes e análise repetidos. Backend: sete
unidades com100% de cobertura e32 regressões/integrações aprovadas. Não confundir
APK entregue com API implantada ou atualização comprovada no aparelho físico.

## WHO methodology and scientific evidence

- Every calculation, indicator, reference comparison and health interpretation
  must have a documented scientific basis and follow the applicable WHO
  methodology and recommendations. Use official WHO publications and datasets
  as the primary source whenever WHO defines the relevant method.
- Before implementing or changing a calculation, record its source URL,
  publication/version, applicable population and age range, units, formula,
  thresholds, assumptions and limitations in the feature specification. Verify
  the actual source; do not invent formulas, reference intervals or citations.
- If WHO does not define a method for the requested calculation, explicitly
  document that absence. Use an appropriate authoritative statistical or
  scientific source and identify the result as descriptive analysis, never as
  a WHO recommendation, clinical target, diagnosis or assessment of adequacy.
  Product choices such as historical windows must be identified separately
  from evidence-based clinical rules.
- Do not infer milk intake or feeding adequacy from breastfeeding duration.
  Do not present mathematical growth extrapolations as WHO growth predictions.
  Distinguish percentile display bands from clinical z-score thresholds.
- Document outlier handling, missing data, minimum sample requirements,
  corrected age, measurement posture and unit conversion whenever applicable.
  Statistical exclusions must be visible and must not delete source records or
  silently hide observations from clinical history.
- Validate formulas, reference values, boundaries and exceptional cases against
  the cited methodology with deterministic tests. Share calculations between
  web, Android and PDF; keep clients consistent with the authoritative service.

## App Updates — feature 048

Publicação de APKs na API/plataforma do projeto irmão (feature 054), autorizada
em 04/12/2026. Administradores enviam APK e novidades, revisam rascunho e publicam
ou retiram. Consulta/download autenticados pelo servidor configurado no app;
sem cookies na URL ou redirecionamento a outra origem. Atualização opcional,
consulta ao abrir e em Configurações, download com progresso e instalação
confirmada pelo Android. Conferir SHA256, pacote, versão crescente e certificado;
Android verifica a assinatura integral. Preservar assinatura existente e dados.
A primeira versão com o recurso requer instalação manual. Implementação e testes
não significam API implantada nem instalação/inspeção visual no aparelho.
Evidências em `.spec/features/048-app-updates/` e na feature 054 do backend.

## Idioma sincronizado — feature 049

Preferência do perfil compartilhada com a plataforma. App lê ao conectar,
retomar e a cada 30 segundos em primeiro plano; seleção autenticada grava o
perfil antes de aplicar. Login mantém idioma local. Endpoint exige formulário
completo; conservar valores atuais dos outros campos. Página web já aberta
necessita nova consulta de sessão/recarregamento. Evidências na feature049.

## Abas da área Resumo — feature 050

Ordem Cuidados | Resumo | Diário | Métricas. Cuidados mostra contagens/intervalos;
Resumo mostra CareInsights; Diário tem histórico e suas ações; Métricas conserva
medidas. Ver todos dos cuidados recentes abre Diário diretamente. Não alterar
cálculos. Plano e evidências em `.spec/features/050-summary-section-tabs/`.

## Menu Mais — feature 051

Botão + superior abre menu lateral, nome centralizado e engrenagem em configurações.
Itens confirmados: Perfil da criança, Estoque de fraldas, Relatórios PDF, Métricas
 e Intercorrências. Complementa os acessos atuais, sem remover atalhos Hoje/Resumo.
Perfil, estoque e PDF usam os contratos existentes com permissões da sessão;
sem reenvio automático de escritas incertas. Plano/evidências na feature051.

## Estoque nos cuidados e resumo — feature052

Card de estoque nas abas Cuidados e Resumo, com ícone original e estilo dos cards,
saldo do tamanho atual, média e duração estimada do servidor. A média pertence à
criança e independe do tamanho: P→M troca saldo sem reiniciar histórico. Backend
feature055 usa até7dias disponíveis, desde a primeira troca, sem mínimo de7dias.
Cada nova troca confirmada desconta uma unidade do tamanho ativo; editar não baixa
novamente. Correção autorizada do perfil real selecionouP preservandoP47/M106;
sem baixa retroativa. Implantação da fórmula e teste Android conectado são estados
separados, registrados nas respectivas tasks.

Feature052: APK3.3.1+41 ARM64 compilado e entregue na LAN, assinatura preservada;
análise e8testes pertinentes aprovados. Backend3.2.2 publicado e verificado:38trocas
em7dias, P47/M106 preservados, autonomia8,65789dias. Sem dispositivoADB; fluxo
Android conectado e inspeção visual física permanecem pendentes.

## Revisão de espaçamento — feature053

Revisar margens entre ações/campos/cartões e runSpacing nas escolhas que quebram
linha. Preservar atalhos, ordem e mecânica dos cuidados. Não aplicar margem global
que duplique AdaptiveCards. Plano/evidências em `.spec/features/053-layout-spacing-review/`.
Usuário autorizou commit de todas as mudanças e lançamento após validação.

Feature053 entregue no APK3.3.2+42: análise sem problemas,267 testes aprovados e
59 condicionais ignorados no Docker Jatobá. Assinatura preservada; publicação
AppRelease3 e download autenticado verificados. Commit inclui também feature052.
Inspeção visual do app Android conectado permanece pendente.

## Extração durante a amamentação — feature054

Usuário autorizou em 05/12/2026 implementar no app e no projeto irmão (backend
feature056). Opção Extração no outro peito: lado, ativa/passiva e quantidade mL,
sem somar à ingestão. API salva mamada/extração/tags/consumo de timer atomicamente.
Sem timer específico de extração, registrar quantidade no fim da mamada, sem
inferir duração. Rascunho opcional preservado por conta/criança; sem reenvio
automático. Cliente antigo/sem permissão não pode descartar uma escolha explícita.
Em Ambos, o lado extraído é escolhido; na mamada unilateral, deve ser o oposto.
Plano/evidências na feature054. Implantação da API e teste no aparelho são estados
separados da implementação, testes HTTP e compilação do APK.

## Histórico de notificações e previsão — feature055

Histórico local Android conserva notificações por menos de72h desde a emissão,
lidas ou não; limpeza persistida ao consultar/gravar, com contador correspondente.
Cartões separados por12dp. Remédios usa Próximas30horas pelo relógio do servidor,
preservando também registros do dia e filtro de três dias, sem alterar alarmes,
API ou confirmação de doses. Plano/evidências na feature055; validação visual
no fluxo Android conectado deve ser registrada separadamente dos testes/build.

## Sincronização silenciosa — feature056

Remover as barras da tela Hoje e não bloquear controles durante reload por eventos.
API/app já usam SSE em care-events; não foi implementado WebSocket. Leituras são
agrupadas e resultados antigos descartados após ação/troca de criança. Gravações
mantêm busy para impedir duplicação. Alertas acompanham dataRevision. Evidências
em .spec/features/056-quiet-live-sync/; teste físico continua separado.

## Consulta e registro offline — feature057

Usuário confirmou consulta e registro offline em 05/12/2026 e autorizou incluir
as alterações necessárias na API do projeto irmão. Depois, autorizou publicar
a nova API e o app em 05/12/2026.
Persistir registros no aparelho e sincronizar com identificação durável para
impedir duplicação; preservar horários, contas, crianças e mecânica dos cuidados.
Estado local pendente não equivale à confirmação do servidor. Plano e evidências
em .spec/features/057-offline-care/. API 3.4.0 implantada e app 3.5.0+45
publicado no atualizador; download, assinatura e oferta de atualização verificados.
Homologação automatizada concluída; validação física permanece pendente.

## Ícone de sincronização pendente — feature058

Por solicitação de 05/12/2026, mostrar somente a nuvem junto dos controles do
topo enquanto houver operações pendentes. Remover a faixa permanente de dados
locais; consultas em cache não mantêm o indicador visível. Ao sincronizar todas
as operações, a nuvem desaparece. Preservar painel de pendências e correções.
O usuário esclareceu: nuvem ao lado do botão “+”, à esquerda, preservando o
nome no centro. Plano e evidências em .spec/features/058-pending-sync-icon/.

## Previsão de tamanho e assadura — feature059

Pedido de 05/12/2026: estimar a mudança de tamanho da fralda a partir do peso
e de faixas de referência; registrar assadura opcional leve, moderada ou intensa.
Proposta em `.spec/features/059-diaper-size-forecast-and-rash/`. A API atual tem
uso de pomada, mas não intensidade de assadura nem previsão de tamanho. Usuário autorizou em 05/12/2026
a implementação no app e na API do projeto irmão. Referência definida pelo
usuário: média dos pesos mínimos e média dos pesos máximos das tabelas consultadas,
por tamanho. Não alterar automaticamente tamanho ativo ou estoque.
Implementado no app e na API (backend feature058, migração core.0062).
APK 3.6.0+48 ARM64 compilado com assinatura preservada no Docker Jatobá:
303 testes Flutter, 32 nativos e 3 contratos HTTP aprovados; backend validado em
SQLite/PostgreSQL, cobertura unitária 100% no escopo alterado. API 3.5.0 implantada
e APK 3.6.0+48 publicado no atualizador em 05/12/2026 (release 9). Contrato ativo,
leitura do banco, download com hash idêntico e oferta de atualização conferidos.
Validação física conectada permanece pendente.
Evidências na feature059 do app e feature058 do backend.

Correção em 05/12/2026: o usuário rejeitou o corte de 30 dias. API 3.5.1 agora
retorna data/prazo da mudança sem esse corte ou expiração de pesagens. App 3.6.1+49
mostra tamanho atual → próximo, prazo e data em destaque, sem as datas intermediárias.
Publicado como release 10; resposta ativa P → M em 84 dias, 27/02/2027, download,
assinatura e oferta de atualização verificados. Backend: 1.200 testes e matriz
Python 3.11–3.14 aprovados; Flutter: 303 testes e três contratos HTTP aprovados.
O término do estoque não tem corte futuro e sua regra foi preservada. Cólica foi
cadastrada no catálogo da instalação a pedido do usuário (tipo 6), sem criar
ocorrência para uma criança. Validação física da nova versão segue pendente.

Em 05/12/2026, a pedido do usuário, o peso estimado passou para a área de Peso,
separado da última medição real e sem criar pesagem nem ponto na série medida.
Removido esse valor do card de fraldas; fórmula e data da troca preservadas.
API 3.5.3 implantada com catálogos pt/pt_BR compilados; APK 3.6.2+50 publicado
como release 11. Valor localizado, previsão de fraldas, download/hash, assinatura
e oferta de atualização conferidos. Docker Jatobá: 305 testes Flutter, três
contratos HTTP e 29 unitários backend aprovados. CI backend: 1.204 testes e
matriz Python 3.11–3.14 aprovados. Validação física da tela conectada pendente.

## Atualizar aviso junto da alimentação — feature060

O usuário esclareceu que vê a alimentação nova na própria tela do app, mas
recebe aviso baseado no horário antigo. Reconciliar os intervalos ao aceitar
a recarga, antes de exibir a revisão, para todas as crianças acessíveis à conta.
Usar o fim da alimentação salva; timer ativo não reinicia prazo. Não reaplicar
âncora antiga enquanto busca a nova; agenda/contagens/estoque não devem bloquear
a atualização desse aviso. Uma leitura invalidada não satisfaz a nova solicitação
de sincronização. Sem mudança na política offline ou promessa de push com app
fechado. Feature060 validada no Docker Jatobá: 309 testes Flutter, 33 nativos e
análise aprovados. APK 3.6.3+51 publicado como release 12 em 06/12/2026;
download/hash/assinatura e oferta de atualização conferidos. API/web sem mudanças.
Validação física pendente.

Fraldas também usam a reconciliação compartilhada da feature060, já publicada
na 3.6.3+51. Confirmado em 06/12/2026 com regressões específicas para duas contas,
duas crianças, intervalo/meta diária e cancelamento do aviso visível, preservando
alimentação/remédios. Docker Jatobá: 21 testes Dart e sete nativos selecionados
aprovados; sem mudanças de produção ou novo APK. Evidências na feature060.
