# Quick food entry

Pedido: trocar “Comida sólida” por “Comida” e oferecer botão com ícone na tela
inicial para registrar comida sem cronometrar. Abrir o formulário de alimentos
com o tipo já escolhido. Preservar métodos, catálogo, quantidades, avaliações e notas.

## Paridade

| Cenário | Sequência | Estado e resultado |
|---|---|---|
| Novo registro | Início → Comida → opções/alimentos → Salvar | Sem iniciar timer, tipo Food predefinido |
| Cancelar/retomar | Comida → preencher → fechar → Comida | Mantém rascunho por criança/conta |
| Amamentação em andamento | Iniciar amamentação → Comida → Salvar | Timer e rascunho de amamentação intactos |
| Falha | Salvar → erro | Rascunho preservado; sem reenvio automático |

API continua usando `solid food`; somente rótulos mudam. O contrato exige start/end:
enviar o mesmo instante atual do servidor nos dois campos, sem duração medida nem
timer_id. Sem alteração do backend. O cadastro de novos alimentos segue atômico
com a refeição. Esta mudança de mecânica foi explicitamente solicitada pelo usuário.
