# 016 — Additional Care Overview

Status: in progress. Created: 2026-11-30.

Levar intercorrências, atividades personalizadas, resumos e relatórios para o Android
sem aumentar os toques dos cuidados atuais. Integração incremental com APIs existentes;
servidor e credenciais continuam definidos no aplicativo.

Fluxos nativos: situações em escolhas diretas, registro rápido com horário atual e
notas opcionais; catálogo de atividades, Iniciar em um toque, Finalizar e salvar com
campos históricos; recuperação de realizações abertas; relatórios de contagem/duração.
Cadastros avançados de campos/orientações continuam disponíveis na plataforma web,
com atalho explícito; o uso diário não depende de abrir navegador.

Compatibilidade: ausência das novas APIs não bloqueia cuidados antigos; atualização
isolada, sem sobrescrever timers, enum CareKind ou rascunhos existentes. Preservar
identidade e assinatura do APK e todas as confirmações de medicamentos.

## Bath recording

Decisão confirmada em 2026-11-30: o único campo opcional do banho é observações.
O registro pertence à criança selecionada e contém data e horário da ocorrência,
preenchidos inicialmente com o momento atual e editáveis para registros anteriores.
Não possui duração, início/fim ou cronômetro.

Fluxo previsto: abrir Banho, conferir o horário, preencher observações se desejar e
salvar. Exibir histórico e, na visão geral, o último banho e o tempo desde ele;
quando não houver registros, mostrar um estado vazio localizado.

Critérios de aceitação pendentes de implementação e validação:

- Salvar um banho sem observações; preservar observações quando preenchidas.
- Permitir registrar horário anterior usando o fuso ativo.
- Atualizar histórico e último banho após salvar, inclusive quando o novo registro
  for anterior ao último banho existente.
- Não criar nem alterar cronômetros de outras atividades.
- Manter o formulário após falha e impedir envios simultâneos.
- Servidores sem suporte a banho continuam permitindo os cuidados existentes.
