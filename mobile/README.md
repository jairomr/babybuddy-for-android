# Baby Buddy — Flutter Android

Aplicativo Flutter Android com visual novo e ícones preservados. A versão 3.0.2+30
abre no login: informe **endereço do seu servidor, usuário e senha**, ou escolha
**Conectar com QR ou token**. No servidor, crie uma conexão em **Aplicativos
conectados**; no Android, leia o QR ou cole o token, confira o servidor e toque
em **Entrar**. A câmera exige permissão; a entrada manual não exige câmera.

O pareamento exige a feature backend 043 Mobile App Pairing. O app armazena a
sessão no armazenamento seguro, sem guardar o token original. Revogar a conexão
ou substituir o token invalida suas sessões na próxima chamada, sem afetar os
outros aplicativos do usuário.
Usa a API v2 do projeto irmão para crianças, cuidados, timers, diário e doses.
A entrada normal não oferece dados fictícios.

Veja o [README principal](../README.md) para telas de exemplo, pré-requisitos,
passo a passo de build e limitações de assinatura de produção.

## Build e verificações

Consulte o [passo a passo com Docker](../README.md#build-the-flutter-apk) no
README principal. A imagem Flutter é fixada por digest; o container executa
formatação, análise, testes Flutter, testes nativos Android e build debug ARM64.

- APK: `build/app/outputs/flutter-apk/app-debug.apk` dentro de `mobile/`.
- Cobertura: `coverage/lcov.info` dentro de `mobile/`.
- Prévias: `test/previews/` dentro de `mobile/`, com a ação `preview`.

Não é necessário instalar Flutter/SDK Android no host. Preserve o volume de
assinatura e caches entre builds. Para atualizar um APK existente, use a mesma
chave de assinatura. O aplicativo exige ARM64, Android 10/API 29 ou posterior.

## Recursos e limitações

- Contagens regressivas reutilizáveis (por exemplo, arroto): motivo/duração,
  iniciar, prazo/progresso, cancelar, histórico paginado e notas após o término.
  Abra **Contagens regressivas** na tela inicial; o Diário também oferece atalho
  para o histórico. O servidor mantém o prazo mesmo com o app fechado.
  Alarme local Android após sincronização, sujeito às permissões; não há push
  ou consulta de rede com o app fechado. Entrega no aparelho ainda exige validação.
- Iniciar/concluir timers; registrar alimento/método, notas e quantidade opcional.
- Fralda com xixi/cocô e cor opcional, enviada ao servidor e relida no Diário.
- Medicações reais em dois toques, horário anterior e confirmação de antecipação.
- Crianças e fotos do servidor, histórico paginado, atualização ao retomar e botão Atualizar.
  Foto no cartão e no seletor; ausência ou falha de carregamento mantém a inicial.
- Sessão e rascunhos criptografados; senha não persistida. Sair/trocar servidor nas
  configurações. Um servidor com somente a API legada `/api/` não é suportado.
- Nomes de timers legados reconhecidos (inclusive `-bbapp:N`). Novo login é
  necessário: armazenamento privado do app Kotlin não é importado.
- Sem reenvio automático de escritas. Se a resposta não chegar, conferir histórico
  antes de reenviar um cuidado. Doses têm UUID persistido para repetição idempotente.
- Diário com botão Abrir plataforma e ação por registro na nova web, pelo navegador
  externo. O navegador pode pedir login próprio.
- Notas têm tags por categoria/cor, anexos privados, rascunhos e edição nativa
  pelo Diário: até 20 arquivos, 10 MB por arquivo e 90 MB por envio.
- Resumo diário e alertas de intervalo de alimentação/fralda estão disponíveis.
- QR e partes de exclusão/edição nativa continuam pendentes; a edição de notas
  já está implementada. Validação instrumentada Android permanece separada.

O teste de contagem aguarda a expiração real de um minuto pelo worker isolado.

As ações `api` e `notes-api` do container exigem um backend sintético isolado.
Consulte o README principal para rede, nome do container e limites dessa validação.
Não apontar testes com escrita para um servidor familiar.

Os ícones Flaticon são baixados **no Docker** pelo script versionado e não entram
no Git, seguindo o legado. Os mesmos desenhos e créditos são mantidos. Ícones
livres de amamentação estão em `assets/icons/`. A tela de créditos preserva as
atribuições originais. A compilação depende de acesso às fontes desses recursos.

O código Android original continua em `../app/`; o backup está descrito em
[AGENTS.md](../AGENTS.md). Paridade e migração completa seguem o plano geral.

## Assinatura de homologação

Os builds de homologação usam chave debug persistente, fora do checkout.
Se a chave estiver ausente, restaurá-la antes de executar o build;
não gerar outra silenciosamente. As versões 0.2.0/0.2.1 usaram certificados
diferentes e não aceitam atualização por cima: salvar rascunhos antes de reinstalar
a prévia. Registros enviados ficam no servidor; será necessário entrar novamente.

## Eventos e lembretes

Na tela inicial, abra **Eventos** para consultar meses, criar, editar ou cancelar
um compromisso. O calendário também mostra os remédios dos tratamentos existentes.
Ative **Lembretes de remédios e eventos**, autorize notificações e permita alarmes
exatos nas configurações do Android para evitar atrasos do agendamento inexato.

Remédios avisam no horário; eventos, 15 minutos antes. Eventos cadastrados a menos
de 15 minutos do início geram aviso logo após sincronizar. Nenhum aviso registra
uma administração: confirme o remédio na tela de medicações depois de dar a dose.

A projeção inclui todas as crianças acessíveis e os próximos três dias da API.
Abra/atualize o aplicativo diariamente para renovar os avisos e incorporar
alterações de outros cuidadores. Não existe push/consulta de rede com app fechado:
nesse estado, o Android entrega os avisos já sincronizados. O app mostra o horizonte
conservador de cobertura (36 horas, ou menos se atingir o limite de 256 alarmes).
Sem conexão, mantém a última agenda; ao sair da conta, apaga todos os lembretes.
Reiniciar o celular ou atualizar o APK restaura os alarmes ainda válidos.

Validação em aparelho (app fechado, reboot, som, permissões e economia de bateria)
é separada da análise, testes Dart e compilação. Ver feature 008 para evidências.

### Widget live updates

Servers advertising `care_events_supported` in the session endpoint provide
`/api/v2/care-events/`. The app and Android widget service reconnect with the last
revision and reload authoritative REST data on changes. No care writes are retried.

The widget service displays a synchronization notification and stops after five
hours or an Android timeout. A persisted JobScheduler request recovers widget data
approximately every15minutes; Android may delay it. Opening the app starts live
synchronization again. Logout or removing all widgets cancels background work.
Old servers use REST recovery until the backend SSE feature is deployed.

See `.spec/features/035-widget-live-updates/` in the repository root. Physical
launcher, suspension, reboot and notification behavior need device validation.
