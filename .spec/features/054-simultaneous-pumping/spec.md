# Optional pumping during breastfeeding

## Pedido e escopo

Em 05/12/2026 o usuário solicitou implementar a opção de extração no outro
peito no formulário de alimentação. Requisito de origem: feature 051 do
projeto backend, extração opcional com lado, método ativo/passivo e volume mL.

O registro habitual de amamentação deve conservar sua sequência de ações.
Ativar a extração não encerra a mamada nem acrescenta volume à ingestão.
Fechar e reabrir o formulário preserva o rascunho por conta/criança.

## Dependência confirmada

O formulário FeedingForm atual não oferece campos de extração associada.
Pumping oferece amount/left_amount/right_amount, mas não método ativo/passivo
nem vínculo com Feeding. Duas escritas independentes não garantem o registro
completo. O AGENTS.md permite consultar o backend, mas exclui sua alteração;
a ampliação desse escopo foi submetida ao usuário antes de editar a API.

## Critérios de aceite

- Entrada opcional na amamentação, com lado extraído, método e volume em mL.
- Sem entrada, nenhuma extração ou volume zero artificial é criado.
- Persistência conjunta no servidor, com permissão para ambos os cuidados.
- Falha preserva o rascunho; nenhuma repetição automática de escrita.
- Histórico e edição preservam os dados da extração sem duplicar registros.
- Tipo diferente de amamentação não recebe dados antigos de extração.
- Volume extraído não altera quantidade ingerida nem último seio da mamada.
- Validar no Docker Jatobá; distinguir testes isolados do fluxo conectado.

## Autorização e contrato final

Usuário autorizou alterar o backend em 05/12/2026. Implementação da API na
feature056 do projeto irmão. Campos: simultaneous_pumping, pumping_side,
pumping_method, pumping_amount_ml; o formulário anuncia disponibilidade e
permissões. Extração pontual no fim da mamada, sem duração presumida. Ambos
permite lado explícito. A escolha unilateral sugere o lado oposto ao ativar;
trocar o método conserva o rascunho e exige corrigir um lado incompatível.
Excluir a mamada preserva a extração independente; desativar na edição da
mamada remove somente a extração vinculada, mediante permissão.

## Resultado

Implementado e validado por unidades/widgets e contrato HTTP; APK3.4.0+43 entregue
com assinatura preservada. Validação visual no Android conectado permanece
pendente por ausência de destino ADB/KVM. API ainda não implantada em produção.
