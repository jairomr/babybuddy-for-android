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

## Troca de fralda — 06/12/2026

Pedido adicional: aplicar o mesmo comportamento à fralda. A implementação já
publicada em 3.6.3 compartilha refreshRecords, _refreshGaps e replaceCareGaps para
alimentação e fraldas. A âncora da fralda é o horário da troca, somado ao intervalo
do perfil; meta diária usa 1440/meta em minutos. Confirmar com regressões próprias:
duas contas, todas as crianças, aviso já visível, leitura antiga em andamento e
preservação de alimentação/remédios. Cenários aprovados no Docker Jatobá:
21 testes Dart e sete nativos selecionados. Os fontes de produção são idênticos
aos da 3.6.3 publicada; não foi necessário gerar ou publicar outro APK.
