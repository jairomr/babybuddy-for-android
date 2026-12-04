# 047 — Ongoing Treatment Alerts

Status: in progress. Created: 2026-12-04.

Implementação solicitada: tratamentos sem fim, ativação que liga alertas e
desativação que os interrompe. O usuário confirmou repetição pelo intervalo
cadastrado enquanto ativo e acrescentou medicamentos sem horário ou prazo,
apenas para registrar administração.

Três modos definidos pelo servidor: horário fixo, se necessário com lembretes e
somente registro sem lembretes. O último oferece Dei agora/Já dei, sem agenda.
Nenhum modo infere prescrição, intervalo, febre ou dose pelo nome do medicamento.

Adicionar Tratamentos na aba Remédios, com criação/edição nativa reutilizando
o editor existente, estado, data final opcional, ativação e registro livre.
Preservar sequência de confirmação e histórico. Lembretes se necessário não
recebem rótulo de dose atrasada. O servidor deixa de apresentar lembretes opcionais
antigos quando chega a próxima ocorrência, sem apagar administrações reais.

Backend relacionado: feature 053 de `../babybuddy`. Contratos novos exigem
atualização do servidor; registros e agendas tradicionais continuam funcionando.
Ativação não concede permissão de notificação ao Android nem promete entrega
quando o aparelho está desconectado/forçado a parar.

Critérios: três modos, ausência de data final, toggle, sincronização de alarmes,
registro manual idempotente, falhas/rascunho, idiomas, testes e cobertura >=95%.
