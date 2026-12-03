# Implementação

O formulário recebe o tipo e o identificador do registro. A edição consulta e atualiza o endpoint de detalhe e verifica a criança. O rascunho é específico do registro. Antes de salvar, reler os dados e preservar os campos que ficaram intactos, inclusive tags. Uma divergência em campo alterado é informada antes do envio. A API não fornece atualização condicional atômica. Recarregar o histórico e os dados do Resumo após a confirmação.
