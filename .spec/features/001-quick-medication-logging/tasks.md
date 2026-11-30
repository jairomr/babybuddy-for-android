# Quick Medication Logging — tasks

## Planejamento concluído em 29/11/2026

- [x] Examinar o código atual do frontend, projeções e confirmação na API.
- [x] Abrir Visão geral e Medicações na interface existente; observar Dada,
      Dei agora, Já dei antes e a confirmação compacta; cancelar sem salvar.
- [x] Registrar fontes, limitações e diferenças entre proposta e implementação web.
- [x] Incluir confirmação rápida como requisito do novo Android em AGENTS.md.
- [x] Documentar interação, contrato, dependências e critérios de aceite.

## Demonstração e implementação real

A feature 002 contém cartões e confirmação em dois toques com dados fictícios,
isolados na sessão. Os itens abaixo continuam pendentes para a integração real;
testes da demonstração não comprovam persistência/idempotência da API.

- [ ] Fundação Flutter, ambiente Docker no Jatobá e sessão autenticada.
- [ ] Modelos, repositório e contratos testados com dados sintéticos.
- [ ] Medicações de hoje na home, próximas doses e filtro por criança.
- [ ] Dei agora em dois toques, Já dei antes e antecipação explícita.
- [ ] Idempotência, recuperação após timeout/reinício e concorrência.
- [ ] Histórico e apresentação do resultado persistido.
- [ ] Localização pt-BR, acessibilidade e comparação visual.
- [ ] Testes unitários/widgets e integração Android em backend isolado.
- [ ] APK e relatórios gerados em Docker no Jatobá.

Verificação desta etapa: revisão documental e whitespace. Nenhum build,
teste automatizado, alteração da API/web ou gravação de administração realizada.
Inspeção do navegador foi somente de leitura e abertura/cancelamento de formulário;
não comprova o funcionamento ponta a ponta de uma confirmação.

## Atualização — integração real na feature 003

Login configurável, leitura dos tratamentos, confirmação com assinatura/UUID,
horário anterior e histórico foram implementados. Contrato HTTP validado com
Django real isolado, incluindo resposta perdida/repetição sem duplicação.
APK 0.2.0 entregue. Os itens acima descrevem o marco anterior; validação
instrumentada Android, acessibilidade completa e concorrência entre cuidadores
continuam pendentes. Evidências atuais em `../003-server-connection-and-diaper-color/tasks.md`.
