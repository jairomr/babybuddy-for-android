# 062 — Plan

- Agrupar campos projetados pelo servidor em `DiaperBrandFields`, reutilizando o
  renderizador do perfil e `MoreStore.saveProfile` (verificação de concorrência).
- Mostrar marca/faixas quando o modo é personalizado. Teclado numérico decimal.
- Preservar valores durante a alternância de modo; a restauração ocorre no servidor
  apenas ao salvar, sem alterar dados de outras crianças.
- Apresentar referência personalizada e ausência de máximo na previsão, com as
  novas mensagens em todos os 32 catálogos. Rótulos do formulário vêm do Django.
- Testar componentes isolados, tela com API fake e integração real separada em
  Docker Jatobá. Teste de widget não substitui inspeção no Android conectado.
