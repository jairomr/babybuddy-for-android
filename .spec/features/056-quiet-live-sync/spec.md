# Sincronização sem interrupção

Pedido: remover barras de carregamento da tela Hoje e evitar bloquear cuidados
por atualização automática. Usar eventos em tempo real existentes na API (SSE).
SSE já está integrado; não há endpoint WebSocket no contrato atual.
Gravações continuam protegidas de toques duplicados. Leituras antigas não podem
sobrescrever gravações ou seleção de outra criança. Conservar dados na falha.
