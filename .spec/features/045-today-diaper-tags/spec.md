# 045 — Today Diaper Tags

Status: implemented locally — connected visual verification pending. Created: 2026-12-04.

Implementação autorizada para adicionar tags opcionais ao cartão de fraldas do
Hoje: cinco mais usadas e busca rápida no catálogo inteiro. Frequência vem da
API, contando trocas salvas em toda a instância, não apenas a página de histórico
carregada no aparelho. Empates são resolvidos pelo nome. Tags sem uso completam
as opções quando necessário, até cinco.

Busca local ignora caixa e acentos. Seleção múltipla, remoção e chips selecionados
permanecem no cartão; nenhum passo adicional é obrigatório para salvar a troca.
Preservar rascunho em falhas e separar crianças. Não transportar seleção para
a próxima troca depois do sucesso. Usar o contrato existente de tags e respeitar
campo ausente/desabilitado; não descartar silenciosamente seleção não suportada.

Fonte inspecionada: branch `feature/multiplatform-releases`, HEAD
`0cee2e91e5093be97375ca6361e94a70d82a8f08`, com alterações preexistentes.
O cartão não oferecia tags; o histórico já renderizava as tags recebidas.

Servidor: feature 052 em `../babybuddy`. Campo aditivo `usage_count` nas sugestões
de tags da API Ninja existente. Servidor antigo permite busca/seleção, mas não
oferece ranking por frequência; atualizar servidor e app para a experiência completa.

Critérios: cinco opções ordenadas, busca além das cinco, seleção/remoção,
salvamento e restauração, erro/retry, vazio, permissões e não regressão dos
cuidados rápidos; cobertura unitária >=95% do código novo/alterado e verificação
visual conectada registrada separadamente.

Não inclui transições automáticas de timers ou extração simultânea, ainda
planejadas na feature 051 do servidor.
