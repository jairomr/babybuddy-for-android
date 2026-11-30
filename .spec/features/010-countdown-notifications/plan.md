# Implementation Plan

ReminderService projeta contagens paginadas de todos os filhos e do servidor atual.
A janela de início de 25 horas cobre duração máxima de 24h mais tolerância de 1h
para entrega atrasada. Contagens concluídas recentes mantêm a mesma identidade,
evitando apagar o aviso na corrida entre worker e alarme. Canceladas são removidas.

Início/cancelamento usam a resposta confirmada da API para atualizar apenas aquele
alarme nativo, preservando os demais mesmo se a próxima consulta falhar. Uma escrita
invalida sincronizações antigas. O polling da tela não bloqueia controles.

Alarme nativo persiste em SharedPreferences e restaura em reboot/atualização.
Sem permissão de alarme exato o Android pode atrasar; expor configuração. Sem
permissão de notificações não prometer entrega. Logout remove agenda.

Validação Docker Jatobá: testes Dart de projeção/paginação/cancelamento/races,
widgets de configuração, testes Robolectric do receiver Android, análise e APK.
Robolectric não equivale a entrega real no aparelho. Cancelamentos feitos em outro
dispositivo com app fechado dependem da próxima sincronização; não há push nativo.
