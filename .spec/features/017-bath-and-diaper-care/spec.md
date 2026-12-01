# 017 — Bath and Diaper Care

Status: completed — preview; physical device validation pending. Created: 2026-11-30.

Registrar banho com data/hora editável e somente observações opcionais, sem timer.
Atalho nativo após Notas, resumo do último banho e histórico paginado na tela.
Troca de fralda mantém escolhas atuais e recebe Sim/Não para pomada contra assadura,
com Não inicialmente selecionado. Preservar rascunhos por criança/conta/servidor.

Compatibilidade: servidor antigo continua aceitando trocas sem o novo campo. Se Sim
for escolhido e o servidor não suportar o campo, preservar rascunho e informar erro.
Registros antigos sem informação continuam desconhecidos no servidor.

API/web em feature 026 do repositório Baby Buddy, autorizadas pelo usuário junto
desta tarefa. Incremento separado da feature 016, que permanece em andamento.

Aceite: testes unitários >=95% do escopo novo, regressões, contrato HTTP isolado,
prévia claro/escuro, APK com assinatura preservada. Teste em aparelho físico separado.
