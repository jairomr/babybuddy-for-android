# Intercorrências e métricas

Pedido de 02/12/2026: implementar a proposta aprovada sobre o aplicativo atual.
Preservar Baby Buddy, tema, ícones e mecânica dos cuidados; API/web fora do escopo.

- Hoje: botão Intercorrência após Nota/Banho, formulário direto por criança.
- Situação do catálogo da API; intensidade opcional sem padrão; horário e notas.
- Resumo: seletor Cuidados/Métricas, preservando acesso ao Diário.
- Métricas: peso, altura, perímetro cefálico, temperatura e IMC, último registro,
  data/unidade, Registrar e evolução/histórico ao tocar no cartão.
- Unidades/defaults/permissões conforme formulário do servidor. Conversão na API.
- Datas simples preservadas como calendário; instantes enviados com fuso explícito.
- Rascunhos por conta/servidor/criança/recurso; sem reenvio após resposta incerta.
- Histórico paginado e evolução pela API de relatórios, sem confundir IMC calculado
  pelo servidor com medição manual. Sem interpretação clínica de gráficos.
- Inglês fonte, português brasileiro e cobertura dos catálogos existentes.
- Builds, formatação, testes e prévias somente no Docker Jatobá.
