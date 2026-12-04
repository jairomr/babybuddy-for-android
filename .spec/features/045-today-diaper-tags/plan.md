# 045 — Technical Plan

`QuickDiaperTags` encapsula apresentação e pesquisa sobre o catálogo de tags,
reutilizando serialização de tags e normalização de busca existentes. `CareDraft`
guarda seleção por criança; `ApiCareStore` lê o formulário e envia o valor pelo
mesmo endpoint da troca, com persistência de rascunhos e limpeza após sucesso.

Uma leitura do catálogo por rascunho, sem tráfego por tecla nem requisições a cada
tick do Hoje. Novo rascunho após salvar atualiza sugestões. Mantém permissões e
campos definidos pelo servidor. Não muda schemas persistentes nem API legada.

Mensagens novas nos catálogos de todos os idiomas; UI usa tokens do tema e
controles Material compartilhados, sem cores fixas.

Validar com fakes nos limites de API/armazenamento, mantendo store e widget reais.
Build, formatação, análise e testes em Docker no Jatobá. Servidor testa agregação
e persistência HTTP reais separadamente. Não usar integração para atingir cobertura
unitária. Testes de widget não comprovam execução visual no aparelho.
