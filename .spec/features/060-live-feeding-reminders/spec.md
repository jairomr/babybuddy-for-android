# 060 — Live Feeding Reminders

Pedido de 06/12/2026: a alimentação registrada por outro cuidador já aparece na
tela, mas o usuário ainda recebe o aviso baseado no registro anterior. Atualizar
o alarme junto da informação recebida, para todas as crianças acessíveis à conta.

Ao aceitar a atualização da tela, consultar o fim da última alimentação salva,
cancelar o aviso anterior e calcular fim + intervalo do perfil. Timer em andamento
não reinicia intervalo. Mudanças de horário, exclusões e permissões devem ser
respeitadas. Preservar alarmes de remédios/eventos e mecânica dos registros.

Não reaplicar o horário em cache antes da leitura atual. A atualização do aviso
de intervalo não deve depender do sucesso de calendário, contagens ou estoque.
Uma consulta descartada por uma alteração mais nova não satisfaz a sincronização
solicitada após essa alteração. Não modificar a política offline nem prometer push
com app fechado: o usuário esclareceu que vê a mudança na própria tela do app.

API/web sem alterações. Builds e testes exclusivamente em Docker no Jatobá;
validação física separada. App 3.6.3+51 publicado em 06/12/2026 como release 12;
download/hash/assinatura e oferta de atualização conferidos. Teste físico pendente.
