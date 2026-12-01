# Plan

Consultar milestones no corte do período para pendências acumuladas. A lista da
plataforma filtra pela referência e pode omitir conquistas recentes de marcos
antigos: usar também reports/milestones-achieved (histórico completo) para filtrar
atingidos pela data real. Leitura conjunta e troca de período atômicas; em falha
preservar período/dados anteriores e mostrar erro, sem apresentar lista parcial.
Sem alterações na API/web. Instância por criança, atualização em primeiro plano,
sem apagar conteúdo durante sincronização. Vermelho para prazo de referência
ultrapassado, com texto/ícone além da cor. Sem operação de desfazer nova.
Validar no Docker Jatobá em diretório exclusivo milestones-tab-20261130;
contrato HTTP em backend descartável, prévias, APK e assinatura persistente.
