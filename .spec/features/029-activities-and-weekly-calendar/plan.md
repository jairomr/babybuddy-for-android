# Technical Plan

- Preservar cinco posições: Hoje, Remédios, Marcos, Atividades, Resumo.
- Resumo seguido do Diário, preservando paginação, edição, anexos e abertura web;
  atalho de recentes abre diretamente a seção Diário na aba conjunta.
- Reutilizar ActivityStore/ActivityScreen com apresentação embutida e atalhos por
  definição, sem repetir regras de timers/rascunhos/versões.
- Guardar birth_date por criança em ApiCareStore. Idade de calendário em anos,
  meses e dias, calculada no fuso do aparelho, com meses curtos/ano bissexto.
- EventsStore lê calendários necessários para a semana, deduplica sobreposições,
  mantém estado em falha e preserva permissões. Calendário semanal com dia
  selecionável e formulário existente, preenchendo data selecionada.
- TodayAlertsStore lê eventos do mês atual/próximo quando necessário, independente
  da permissão de remédios, e filtra intervalo de uma hora/termino/fim do dia.
- Localizar todas as mensagens nos catálogos existentes; testes de regra,
  navegação/widgets e contrato HTTP em backend descartável no Docker Jatobá.
