# 044 — Diaper Stock Alerts

Status: implemented locally; connected/device validation pending. Created: 2026-12-04.

Integrar a previsão autoritativa do backend feature050 em Alertas de Hoje e nas
notificações Android existentes. Nunca recalcular consumo no aplicativo. Avaliar
somente estoque do tamanho atual. Aviso persistente até reposição suficiente,
conforme episódio definido pelo servidor. Respeitar permissão Android, sessão e
idioma. Servidor antigo 404 e leitura proibida 403 não quebram alertas existentes.
Não alterar atalhos de registro. Validar no Docker Jatobá; aparelho é evidência
separada. Sem deploy de produção autorizado neste incremento.


## Outcome

Alertas de Hoje e notificações Android reutilizados; servidor decide tamanho,
previsão e persistência do episódio. Job de recuperação independente de widgets.
Testes, limites e APK em tasks.md. Sem nova implantação do backend.
