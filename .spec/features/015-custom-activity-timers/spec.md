# 015 — Custom Activity Timers

- Status: specified — backend foundation in progress; Android implementation pending
- Created: 2026-11-30
- Reference: `b969d8d`

## Objective

Integrar o sistema próprio de atividades personalizadas do servidor ao Android:
cadastrar uma atividade reutilizável, associar categoria e áreas de desenvolvimento,
selecionar criança, dar Start e finalizar salvando início, término e duração.
Cada repetição gera outra realização. Preservar a mecânica dos cuidados atuais.

Feature de servidor: `/home/jairomr/projetos/babybuddy/.spec/features/022-custom-activities/`.
O usuário autorizou ampliar o plano para Android e iniciar o trabalho nos dois projetos.
Não alterar amamentação, sono ou outras atividades nativas como efeito colateral.

## Requirements

- Catálogo de atividades com categoria principal e várias áreas editáveis.
- Start confirmado pelo servidor, término salvo na finalização e duração calculada.
- Fechar/reabrir aplicativo recupera realizações em andamento da conta/criança.
- Respostas/campos próprios e notas no encerramento; preservar rascunhos.
- Repetir atividade reutiliza o cadastro e preserva registros anteriores.
- Registro manual de início e término; respeitar permissões e fuso.
- Idempotência de início/finalização, bloqueio de duplo toque e reconciliação de falhas.
- Não introduzir contagem regressiva, meta de duração ou avaliação de desenvolvimento.
- Inglês como fonte e pt-BR via localização; tema claro/escuro e ícones compartilhados.

## Acceptance

- [ ] Registrar Brincar com bola e iniciar/finalizar para uma criança.
- [ ] Recuperar cronômetro após morte do processo, sem reiniciar o horário.
- [ ] Repetir sem sobrescrever o histórico anterior.
- [ ] Trocar criança sem misturar execução, rascunhos ou respostas de rede antigas.
- [ ] Testar resposta incerta, retry idempotente, permissões e servidor incompatível.
- [ ] Validar controles e toques contra fluxo atual; testes/widgets não substituem teste físico.
- [ ] Testes e cobertura >=95% das linhas novas/alteradas no Docker Jatobá.
- [ ] Disponibilizar APK somente após análise/testes e registrar limitações reais.
