# Bath button and last breast

Pedido: tempo desde o último banho dentro do próprio botão; ao selecionar Ambos
na amamentação, permitir escolher o último seio. Manter rascunhos e integração API.

Banho: um único botão com ícone, título e tempo, sem cartão externo redundante;
tocar no texto do tempo também abre o banho. Manter vazio, permissões e atualização.
Amamentação: Ambos → Último seio (opcional) → Esquerdo/Direito. Tocar novamente
limpa. Ao fechar/retomar, escolha persiste por criança/conta. Trocar para um seio
oculta a escolha, sem enviar valor incompatível; voltar a Ambos conserva rascunho.
Sem nova etapa obrigatória. API recebe last_breast left/right apenas para Ambos;
outros métodos recebem vazio para o servidor inferir quando aplicável. Servidor
sem esse campo deve recusar envio de escolha explícita, preservando rascunho.
