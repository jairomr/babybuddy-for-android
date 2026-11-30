# Open platform from journal

O usuário pediu abrir a plataforma pelo Diário, como no app antigo. No legado,
TimelineEntry.longClick abre entryUserPath via Intent.ACTION_VIEW.

Adicionar botão visível no Diário para o servidor configurado e ação por registro
com edição disponível. Usar a rota real da interface web atual:
`#/entries/{kind}/{id}` (frontend/app/lib/workspace.ts, entryPath), preservando
subcaminho do servidor. Não abrir caminhos clássicos como `/changes/1/` no frontend
Nuxt, que utiliza hash routing. Navegador externo, sem transportar credenciais;
o navegador pode solicitar seu próprio login. Não fixar endereço do k3s no app.
