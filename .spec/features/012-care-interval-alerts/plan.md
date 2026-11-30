# Implementation Plan

- CareGapSettingsScreen acessível pelo sino no Resumo e pelas Configurações.
- CareGapStore usa SessionStorage e serializa alterações para preservar as
  escolhas de outra criança e impedir gravação de refresh invalidado.
- latestCareRecord compartilha a regra do resumo: maior end_at concluído no
  gráfico completo; fallback no histórico paginado com at + duration_seconds.
  Histórico é ordenado por início, portanto examinar todas as páginas no fallback.
- ReminderService compõe alertas com a agenda existente, corrige diferença entre
  relógios, reconcilia registros de todas as crianças configuradas. Leituras
  inválidas não substituem o agendamento anterior. Novos registros confirmados
  invalidam refresh em voo e substituem somente alarmes de intervalos.
- Alarmes Android usam chave por conta/criança/tipo/registro/intervalo. Repetir
  sincronização não repete notificação entregue. Remover/desativar cancela o alarme.
- Nenhuma alteração na API ou web. Testes apenas sintéticos no Docker Jatobá.
- Entrega conjunta com feature 011 no APK 0.5.0+10, preservando assinatura.
