# Widget live updates and clock accuracy

Pedido: widgets devem receber mudanças automaticamente via WebSocket ou SSE e
mostrar corretamente o tempo desde a última troca.

Inspeção: widgets atuais consultam histórico ao sincronizar o app ou tocar em
Atualizar. Chronometer avança localmente sem descobrir registros novos. Não foi
encontrado endpoint WebSocket/SSE na API atual. Ampliação ao backend autorizada em 02/12/2026; implementação correspondente na
feature 046 do projeto irmão.

Correção independente: medir diferença entre relógios ao receber server_now,
antes das requisições seguintes ou do envio da troca. A latência posterior não
pode ser subtraída do tempo decorrido. Não alterar o instante salvo nem reenviar
escritas automaticamente.

## Contrato implementado

SSE informa invalidação de crianças, fraldas, alimentação e timers. Cliente relê
REST, mantém último ID entre reconexões e agrupa eventos durante leitura em curso.
Sem reenvio de escritas. Sessão/escopo são verificados também no processo Android.

App aberto assina SSE. Widgets usam um único serviço dataSync com notificação,
iniciado ao abrir/sincronizar ou configurar widgets. O Android pode interrompê-lo;
limite preventivo de cinco horas e tratamento de onTimeout. JobScheduler persistido
solicita reconciliação a cada 15min, sujeito a bateria/rede/Doze; não é tempo real.
Logout e remoção do último widget cancelam o serviço/job. Backend antigo sem a
capacidade SSE mantém a consulta de recuperação. Não há FCM nem garantia de entrega
com processo forçadamente parado. Preservar rascunhos e estados de envio incerto.
