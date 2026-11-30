# Flutter Interface Foundation

Autorizada em 29/11/2026: iniciar o desenvolvimento da nova interface gráfica,
com liberdade para mudar o tema e requisito de manter os ícones conhecidos.

## Entrega

App Flutter Android independente em `mobile/`, com identidade de desenvolvimento
própria, navegação Hoje / Remédios / Diário, temas claro/escuro/sistema e inglês/pt-BR.
Nova direção visual: fundo quente, verde profundo, destaque pêssego para alimentação,
cartões arredondados, tipografia hierarquizada e controles com rótulos e ícones.

Esta entrega é uma prévia interativa identificada como demonstração, com crianças
e medicações fictícias. Não acessa a API nem representa uma aplicação pronta para
registrar cuidados reais. Estado permanece na sessão e reinicia ao fechar o app.

## Mecânica preservada nesta prévia

- Alimentação: iniciar timer, concluir abrindo detalhes, botões diretos para
  alimento e método, ícones de seio esquerdo/direito/ambos, quantidade opcional
  por controle horizontal, botões de ajuste ou digitação,
  notas e salvar. Cancelar o editor preserva timer e rascunho na sessão.
- Sono e bruços: iniciar e concluir diretamente; notas opcionais pelo ícone.
- Extração: timer e quantidade/notas ao concluir.
- Fraldas: marcar xixi/cocô com os ícones originais e salvar; notas opcionais.
- Medicação: Dei agora → Confirmar administração; Já dei antes com horário;
  mensagem de antecipação para ocorrência futura; Dada após simulação confirmada.
- Diário: registros da criança selecionada, ordenados por horário, com detalhes.

## Limites explícitos

Não há login, persistência durável de rascunhos, sincronização com cuidadores,
tratamentos reais, QR, migração de credenciais, exclusão/correção de registros,
push ou distribuição em loja. A matriz de paridade final permanece incompleta.
Simulação de medicação não comprova idempotência/rede do backend; a feature 001
continua pendente de integração real.

## Ícones

Reutilizar os arquivos livres de amamentação do legado e os IDs Flaticon de
`resources.makefile`. Preservar `ATTRIBUTIONS.md`, disponibilizar créditos dentro
do app e manter arquivos não livres fora do Git, conforme o repositório original.
Remédio usa um novo ícone semântico Material, pois não existe equivalente no
conjunto legado de cuidados inventariado.

## Critérios

- [x] APK Android compilado em Docker no Jatobá, com identidade distinta do legado.
- [x] Análise estática e testes de estado/interação aprovados no mesmo ambiente.
- [x] Prévia renderizada e inspecionada para temas claro/escuro e medicação.
- [x] Tela estreita/fonte ampliada sem overflow nos estados testados.
- [x] Situação de demonstração e ausência de integração visíveis e documentadas.
