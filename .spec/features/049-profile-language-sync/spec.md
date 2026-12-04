# Sincronização de idioma por conta

O perfil autenticado da plataforma é a preferência comum. Selecionar idioma no
app salva no perfil; mudanças na plataforma são lidas ao conectar, retomar e a
cada 30 segundos em primeiro plano. No login a preferência continua local.
Manter os 28 idiomas e seus códigos regionais. Não gravar preferências ao entrar.
Confirmar escritas antes de mudar a interface; mostrar erro sem reenvio automático.

Contrato inspecionado: GET/POST /api/v2/workspace/account/profile/. POST exige formulário
completo: ler os valores atuais imediatamente antes e alterar somente language,
usando a opção canônica do servidor. O endpoint não oferece atualização parcial
nem controle de concorrência: edição simultânea de outros campos entre GET e POST
continua sujeita à limitação do contrato. Não alterar API/web neste incremento.
A plataforma lê a preferência em uma nova consulta de sessão/recarregamento;
esta alteração não adiciona atualização instantânea à página já aberta.
