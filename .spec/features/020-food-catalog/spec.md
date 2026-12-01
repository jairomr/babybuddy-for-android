# Food catalog and feeding quantities

Trazer o catálogo de alimentos atual da plataforma para o fluxo nativo de alimentação.
Busca sem distinção de caixa/acentos, favoritos por criança na ordem do servidor,
novos nomes criados somente ao salvar a refeição, múltiplos alimentos com quantidade,
unidade e avaliação opcional 1–5 removível. Até 50 alimentos e nomes de 120 caracteres.
Unidades oferecidas pelo perfil no formulário; conversão para L/g feita pelo backend.
Amamentação registra duração, fórmula/leite fortificado usam mamadeira e volume;
alimentos usam alimentação pelo cuidador ou pela criança, conforme contrato atual.
Não alterar API/web. Preservar timers, notas, atalhos e rascunhos por conta/criança.

## Paridade

| Cenário | Antes | Novo | Cancelar/retomar e resultado |
|---|---|---|---|
| Amamentação | Iniciar → concluir → tipo/lado → salvar | Mesma sequência; sem quantidade incompatível com API | Timer continua e escolhas conservadas; duração confirmada pelo servidor |
| Fórmula/fortificado | Iniciar → concluir → tipo/método/quantidade opcional → salvar | Mesmo fluxo, unidade explícita do perfil e mamadeira | Rascunho conservado; quantidade convertida pelo servidor |
| Alimentos | Tipo sólido + método + quantidade/notas | Acrescenta busca/favoritos, porções/unidades/avaliações opcionais | Sem etapa obrigatória nova; catálogo criado junto com registro |
| Falha de envio | Timer e rascunho permanecem | Mantido | Nenhum reenvio automático |

Resumo analítico/relatórios de alimentação da web em desenvolvimento não integram
este incremento de cadastro e registro de alimentos.
