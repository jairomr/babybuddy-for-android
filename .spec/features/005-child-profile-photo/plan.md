# Plan

Preservar URL de foto no store, carregar bytes uma vez por atualização e exibir
avatar compartilhado no cartão/lista. Resolver URLs relativas segundo o servidor
configurado. Cookies somente para a mesma origem, sem seguir redirects; CDN
HTTPS pode servir foto sem receber sessão. Limite de tamanho e timeout; nenhuma
foto salva em disco. Atualizar a projeção das crianças ao recarregar os dados.
Testes/análise/build exclusivamente em Docker no Jatobá. Não modificar dados ou
fotos reais do backend para validar a interface.
