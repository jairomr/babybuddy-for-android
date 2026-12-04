# 044 — Technical Plan

Leitura de alertas em módulo separado. TodayAlertsStore filtra por criança;
ReminderService sincroniza todas as crianças e usa chave estável do episódio na
infraestrutura nativa de alarmes/histórico. Consulta periódica com app fechado
reutiliza credenciais seguras, não exige widget instalado e respeita Android.
Testes de contrato/falhas/deduplicação e widgets; análise/build exclusivamente
Docker no Jatobá, diretório remoto exclusivo.
