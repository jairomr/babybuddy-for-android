# 062 — Diaper Brand Weight Limits

Status: implemented locally; connected Android visual verification pending.

O perfil da criança permite escolher faixas padrão ou personalizadas, informar
marca/modelo e editar mínimos/máximos em kg para os sete tamanhos. Restaurar padrão
limpa a personalização ao salvar. Reutiliza o contrato da feature 060 do backend.

A previsão distingue referência personalizada da média comercial e mostra a marca.
Cálculos, validação e autorização permanecem no servidor; não há extrapolação local.
Faixas abertas são aceitas. O máximo informado substitui o máximo médio no cálculo
existente; o mínimo é apenas uma referência de tamanho, não um alvo clínico.
