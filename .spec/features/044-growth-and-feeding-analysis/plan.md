# Technical Plan

CareInsightSections renderiza títulos e parágrafos recebidos do servidor em
cards do tema existente. CareInsights usa BabyBuddyApi (sessão e idioma atuais),
recarrega por criança/atualização do Resumo e oferece retry localizado. HealthChart
recebe o campo opcional insights do relatório existente, mantendo compatibilidade
com respostas sem esse campo. API antiga apresenta o erro existente de recurso
indisponível no resumo; restante dos cuidados segue funcionando.

Testar apresentação, estados vazio/carregamento/erro/retry, troca de criança,
atualização e temas. Executar análise, testes, formatação e build somente no
Docker Jatobá, em diretório próprio. Verificação no aparelho é separada.
