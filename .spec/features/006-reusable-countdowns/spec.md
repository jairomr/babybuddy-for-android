# Reusable countdowns

Trazer ao Android a contagem regressiva da plataforma, incluindo motivos livres
como “Arroto”. Não confundir com cronômetros tradicionais: o servidor conclui o
registro quando o prazo termina; isso não confirma que o bebê arrotou.

- Cadastros reutilizáveis: motivo, minutos inteiros (1–1440), editar/arquivar.
- Iniciar em um toque para a criança selecionada, com UUID persistido por tentativa.
- Tempo restante, progresso, prazo, sincronização em primeiro plano e ao retomar.
- Aguardar confirmação do servidor ao zerar. Cancelamento preserva histórico.
- Histórico paginado, duração efetiva e notas posteriores com controle de versão.
- Acesso na tela inicial e no Diário. Ícone de ampulheta como na web.
- Falhas não apagam preenchimento nem causam reenvio automático de escritas.

Escopo desta entrega: contagem/registro no servidor e aviso visual no app aberto.
Push/alarme nativo com o aplicativo fechado não está implementado. O prazo e o
histórico continuam independentes do aplicativo, pelo worker do servidor.
