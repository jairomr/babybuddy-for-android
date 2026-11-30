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
- A implementação da interface está autorizada. Na demonstração, identificar
  registros como simulados e nunca enviar administrações ao backend real.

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
