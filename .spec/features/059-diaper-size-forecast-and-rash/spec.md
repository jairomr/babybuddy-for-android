# Previsão de tamanho de fralda e assadura

Pedido de 05/12/2026: melhorar o resumo de fraldas com estimativa de mudança
de tamanho baseada no peso estimado e nas faixas de peso das fraldas; oferecer
assadura opcional leve, moderada ou intensa em cada troca.

Estado: implementação autorizada em 05/12/2026, incluindo a API no projeto irmão
(feature058 do backend). Referência definida pelo usuário: média dos mínimos e média
dos máximos das tabelas consultadas, por tamanho. Implementado e validado automaticamente; APK 3.6.2+50.
API 3.5.3 implantada e APK 3.6.2+50 publicado no atualizador em 05/12/2026;
contrato ativo, leitura do banco, download e oferta de atualização conferidos.
Validação física permanece pendente.

## Resumo

- Ampliar o card existente de fraldas em Cuidados e Resumo, preservando saldo,
  consumo diário e autonomia do estoque.
- Mostrar peso estimado e sua data, tamanho atual, faixa de peso de referência,
  próximo tamanho e prazo estimado para atingir o limite do tamanho atual.
- Para cada tamanho, calcular separadamente a média aritmética dos pesos mínimos
  e a média aritmética dos pesos máximos das tabelas consultadas. Essa é a faixa
  média de referência solicitada pelo usuário; não calcular o ponto médio da faixa.
- Identificar a faixa como média de referência e registrar marcas/linhas, fontes
  e valores usados. Comparar tamanhos equivalentes; não incluir limites ausentes
  como zero nem inventar máximo para uma faixa aberta. Sem limite superior
  disponível, não calcular prazo para ultrapassá-lo.
- Usar o máximo médio do tamanho atual como limite da previsão. As faixas podem
  se sobrepor; o mínimo médio do próximo tamanho não dispara troca automática.
- Calcular no servidor, mantendo uma única regra para os clientes. Consultar
  pesos reais da criança e reaproveitar a tendência já usada nos relatórios,
  com unidades normalizadas em kg. Peso estimado não vira uma pesagem salva.
- Prever a data de mudança sem corte de 30 dias e sem expirar pesagens por idade.
  Mostrar tamanho atual → próximo tamanho, dias estimados e data da troca em
  destaque. Não mostrar várias datas de pesagem no resumo. Recalcular quando
  chegarem novos pesos. Ganho nulo/negativo não produz data futura de aumento.
- Se o peso já atingir o limite, mostrar essa condição sem inventar data passada.
  Diferenciar última pesagem real de peso projetado para hoje.
- A previsão é uma referência de planejamento; não altera o tamanho ativo,
  saldos ou histórico de consumo. A troca de tamanho continua explícita.
- Respeitar a permissão de consultar peso; sua ausência não impede consultar
  o estoque quando este já for permitido.

## Registro de assadura

- Campo independente de “Usou pomada para assadura?”, com escolhas diretas
  Leve / Moderada / Intensa. Inicialmente sem seleção; tocar novamente limpa.
- Ausência de seleção significa não informado, não ausência comprovada de
  assadura. Nenhum nível deve ser inferido a partir do uso de pomada.
- Salvar como dado estruturado da troca: `rash_severity` como string vazia ou
  `mild`, `moderate`, `severe`. A omissão na edição conserva o valor anterior.
- Preservar rascunho por conta/criança ao fechar, retomar ou falhar o envio.
  Uma nova troca começa sem nível selecionado após concluir a anterior.
- Exibir o nível no Diário e permitir edição/limpeza no formulário existente.
  Não adicionar etapa obrigatória para registrar uma troca sem essa informação.
- Preservar a fila offline e a identificação durável da operação. Uma leitura
  em cache ou registro pendente não representa confirmação do servidor.
- Servidor antigo não pode descartar silenciosamente uma escolha explícita.
  Clientes antigos que omitem o campo ao editar não devem apagar o nível salvo.

## Evidências de contrato inspecionadas

- `core.models.DiaperChange` possui `rash_cream`, mas não intensidade de assadura.
- `api_v2/diaper_inventory.py::InventorySummary` não tem projeção de peso/tamanho.
- `reports/care_analysis.py::growth_change` compara as duas últimas datas
  distintas e projeta a variação diária por 30 dias desde a última medição.
- Flutter: `DiaperStockCard`, `CareScreen.diaperCard`, `ApiCareStore` e o editor
  de registros são os pontos de integração, com rascunhos e envio offline.

Fontes de referência consultadas em 05/12/2026; tabela consolidada e fórmulas
registradas na feature058 do backend:

- https://www.pampers.com.br/bebe/trocando-fralda/como-saber-qual-tamanho-de-fralda-usar
- https://www.huggies.com.br/fraldas

## Aceite

Validar cálculos, limites, unidades, permissões, seleção/limpeza, restauração do
rascunho, edição com omissão do campo, compatibilidade e sincronização offline.
Análise, testes e build somente no Docker Jatobá. Validar o fluxo normal do app
conectado ao backend de testes, com registros sintéticos. Documentar eventual
ausência de dispositivo ou servidor; testes isolados não comprovam esse fluxo.


## Paridade do registro rápido

| Cenário | Sequência e resultado |
| --- | --- |
| Troca sem assadura informada | Xixi/cocô → Salvar; nenhuma escolha nova obrigatória; campo vazio. |
| Informar intensidade | Escolher um dos três chips → Salvar; um toque opcional adicional. |
| Limpar escolha | Tocar novamente no chip selecionado; volta a não informado. |
| Fechar/retomar | Rascunho por conta/criança conserva o nível até salvar. |
| Salvar com sucesso | Próxima troca começa sem nível selecionado. |
| Falha/servidor antigo | Escolha explícita preservada; nunca omitida silenciosamente. |
| Offline | Fila conserva nível, horário e chave; Diário indica pendente e usa rótulo em cache. |
| Edição | Carrega o nível salvo e permite trocar/limpar; mantém a leitura de conflito existente. |

As sequências acima são critérios e cobertura automatizada; comparação no fluxo
Android conectado permanece pendente por falta de dispositivo disponível.

## Correção solicitada em 05/12/2026

O usuário rejeitou o limite de 30 dias: a finalidade é prever quando trocar,
inclusive quando distante. O modelo linear existente continua usando as duas
últimas datas medidas; muda a disponibilidade da previsão e a apresentação.
Exemplo de regressão: 3,2 kg em 27/11 e 3,45 kg em 03/12, consultados em 05/12,
produzem P → M em 84 dias, 27/02/2027, no limite médio de 7 kg.
O consumo do estoque segue sem limite futuro: saldo / média diária de até sete
dias de histórico. App 3.6.1+49 publicado e API 3.5.1 implantada; data de troca conferida no servidor.

## Local da estimativa de peso — 05/12/2026

O usuário esclareceu que peso estimado pertence a Peso. Remover esse valor do
card de fraldas; preservar a previsão de troca, sem mudar sua fórmula.
O relatório de Peso deve mostrar a estimativa na data consultada ao lado da
última medição real, na unidade do perfil, sem gravá-la como pesagem ou ponto
medido no gráfico. Usar os insights já recebidos pela tela de Peso, sem depender
de estoque configurado ou permissão de fraldas. App 3.6.2+50/API 3.5.3 publicados;
contrato ativo, download e oferta de atualização conferidos. Validação física pendente.
