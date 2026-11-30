# Quick Medication Logging

Estado: planejada em 29/11/2026; interface de demonstração iniciada na
feature 002 após autorização do usuário. Integração real ainda não iniciada.

## Objetivo

Permitir marcar rapidamente que um remédio foi dado, com a mesma facilidade
dos registros atuais de cuidados. Acrescentar medicações ao novo Android
sem modificar a mecânica de amamentação, alimentação, timers e fraldas.

## O que existe na nova interface

Inspeção em 29/11/2026 do código em `/home/jairomr/projetos/babybuddy`, branch
`feature/nuxt-workspace-migration`, commit `86290377`, checkout limpo na consulta.
Também foram examinadas as telas Visão geral e Medicações em
`http://127.0.0.1:3000/`, inclusive a abertura e o cancelamento da confirmação.
Nenhuma administração foi registrada. Dados pessoais exibidos não são fixtures.

| Recurso | Evidência e situação |
| --- | --- |
| Medicações de hoje | Visível na Visão geral, com criança, remédio, quantidade/unidade, horário previsto e situação |
| Próximas doses | Medicações mostra três dias locais, Tratamentos, Novo tratamento e aba Histórico |
| Dei agora | Abre confirmação no próprio cartão; Confirmar administração envia a gravação |
| Já dei antes | Oferecido na lista; código implementa preenchimento do horário real |
| Dada | Horário real e link Ver registro visíveis para uma ocorrência já confirmada |
| Tratamentos | Código oferece nome, quantidade/unidade, instruções opcionais, início/fim, intervalo ou horários diários e fuso |
| Calendário | Código oferece mês e agenda diária, compartilhando a confirmação de doses; não foi inspecionado visualmente nesta rodada |

Push, estado Não dada e correções auditadas completas continuam pendentes nas
especificações web. Não tratá-los como recursos disponíveis para reutilização.

## Interação proposta no Android

1. Na tela principal da criança, mostrar **Medicações de hoje**, sem esconder
   os atalhos atuais de alimentação e cuidados. Cada cartão identifica criança,
   remédio, quantidade/unidade cadastrada, horário previsto e orientações existentes.
2. **Dei agora** abre uma confirmação compacta no próprio contexto, mantendo
   esses dados visíveis. **Confirmar administração** salva: dois toques a partir
   do cartão, sem digitação nem navegação até o cadastro do tratamento.
3. Durante envio, bloquear novo envio daquela ocorrência. Após sucesso,
   mostrar **Dada às …** e acesso ao registro, atualizando lista e histórico.
4. **Já dei antes** permite informar data/hora real. Não alterar o horário
   previsto nem recalcular as doses seguintes a partir dessa confirmação.
5. Para uma ocorrência futura, destacar a antecipação na confirmação e exigir
   intenção explícita antes de enviar `confirm_early=true`. Não usar um campo
   oculto ou considerar a simples abertura do cartão como confirmação.
6. Cancelar fecha a confirmação sem gravação. Abrir o app, visualizar uma dose
   ou receber uma futura notificação nunca significa que o remédio foi dado.

Usar os dados do tratamento existente; não exigir que se redigite nome,
quantidade ou unidade a cada dose. O fluxo registra o que foi administrado;
não calcula doses, converte unidades nem altera orientações cadastradas.

## Escopo e limites

- Entrega inicial: doses de hoje, próximas doses de três dias locais,
  confirmação agora/anterior, estado persistido e consulta ao histórico.
- Reutilizar os tratamentos cadastrados na web. Cadastro/edição completos no
  Android e calendário mensal são incrementos posteriores; a confirmação
  rápida não deve depender de concluí-los.
- Não adicionar registro avulso como atalho principal: a nova web organiza o
  fluxo por tratamento/ocorrência e mantém administrações antigas no histórico.
- A API de hoje inclui pendências do próprio dia, não todas as pendências de
  dias anteriores. Não exibir “nenhuma dose pendente” global com base nela;
  oferecer consulta de datas anteriores via calendário em etapa própria.
- Lembretes Android, ação por notificação, widgets da tela inicial, operação
  offline automática, confirmação em lote e desfazer/corrigir não estão incluídos.

## Critérios de aceite futuros

- [ ] Dose visível da criança selecionada pode ser confirmada em dois toques,
      sem redigitar dados e sem mudar os atalhos de amamentação/alimentação.
- [ ] Nome, quantidade/unidade, criança e horário previsto permanecem visíveis
      durante a confirmação; várias doses do mesmo remédio não se confundem.
- [ ] Dei agora usa hora do servidor; Já dei antes preserva o horário informado,
      com fuso explícito, e o servidor rejeita horário real futuro.
- [ ] Dose antecipada exige intenção explícita e não muda a programação seguinte.
- [ ] Cancelar não grava; Dada só aparece após persistência confirmada.
- [ ] Toque duplo, timeout/repetição e dois cuidadores não criam duplicação;
      conflito atualiza o cartão e informa o resultado atual sem sobrescrever.
- [ ] Falta de rede, sessão expirada e permissão insuficiente não mostram sucesso
      falso; uma falha ao recarregar após sucesso não permite nova administração.
- [ ] Trocar de criança descarta respostas antigas e mantém qualquer confirmação
      pendente vinculada à criança e ocorrência originais.
- [ ] Datas, quantidades, rótulos, fonte ampliada e temas são verificados em pt-BR;
      estados e ações são acessíveis e não dependem só de cor.
- [ ] Testes e APK são produzidos em Docker no Jatobá, com evidências separadas
      de teste unitário, widget e execução Android real.

Ver [plano técnico](plan.md) e [tarefas](tasks.md).
