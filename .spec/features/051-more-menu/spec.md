# More menu

## Pedido confirmado
Integrar a proposta do Penpot: + à esquerda abre menu lateral Mais, título
centralizado e configurações com engrenagem. Manter Criança, Métricas e
Intercorrências; acrescentar Estoque de fraldas e Relatórios PDF para completar
os recursos ausentes no app. Preservar atalhos Hoje e Métricas no Resumo.

## Contratos
- Perfil: GET/POST multipart workspace/resources/children/{id}/, campos atuais
  projetados pela API, permissão can_change, foto somente se uploads_enabled.
  Releitura antes de salvar, preservando campos não editados e detectando conflito
  nos campos editados. Limite de foto 10 MB; seletor nativo sem acesso amplo.
- Estoque: children/{id}/diaper-inventory/, profile/ (size, alert_days), stock/
  (size, quantity, operation add/set, note). Usar permissões can_configure e
  can_adjust; saldo, tamanhos, histórico e estimativas calculados no servidor.
- PDF: GET/POST pdf-reports/, child_id, days 7/30/90, end_date, language.
  Estados queued/analyzing/ready/failed, refresh em primeiro plano, download
  autenticado na mesma origem e abertura pelo visualizador de PDF do aparelho.
- Nenhuma fórmula científica nova. Estoque e PDF reutilizam resultados do
  servidor, sem reinterpretar indicadores. Não alterar API/web.
- Sem reenvio automático de escritas após resposta incerta; exigir reconciliação.

Textos novos têm fonte inglesa e tradução pt-BR. Demais idiomas preservam os
catálogos existentes e usam inglês para os novos textos até revisão linguística.
