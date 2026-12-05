# Pending Sync Icon

## Pedido

Em 05/12/2026, substituir a faixa permanente de dados locais por apenas uma
nuvem ao lado dos controles do topo. Mostrar somente enquanto houver dados
pendentes de sincronização e esconder assim que estiverem atualizados.

## Comportamento

- Sem faixa, texto ou contador visível no topo.
- Nuvem antes do calendário, apenas quando a fila persistente não estiver vazia.
- Cache de consultas e ausência de internet sem pendências não exibem o ícone.
- Conflitos, rejeições e envios aguardando autenticação mantêm o acesso à fila.
- Tocar na nuvem conserva detalhes, sincronização e correção existentes.
- Tooltip localizado mantém estado e quantidade para acessibilidade.

API e mecânica de registro permanecem as existentes.
