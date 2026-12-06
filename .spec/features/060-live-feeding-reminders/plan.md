# Technical plan

- Usar a atualização recebida por ApiCareStore para reconciliar os horários dos
  alarmes antes de expor a nova revisão, respeitando término e todas as crianças.
- Reordenar ReminderService: horários atuais antes dos demais tipos de lembrete.
- Solicitação durante uma consulta invalidada aguarda e faz nova leitura.
- Cobrir mudança por outro cuidador, dois usuários/crianças, consulta antiga,
  erro de serviço não relacionado, término em vez de início e cancelamento nativo.
- Docker Jatobá: testes Dart, Robolectric, análise e APK; nenhum cuidado de teste
  na instalação da família.
