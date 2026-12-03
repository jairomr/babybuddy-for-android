# Telas editáveis e código Flutter
A exportação anterior é uma referência visual. O comportamento de produção está nos widgets em `mobile/lib`. Confira a correspondência entre edição e código em [Referência de comportamento](APP_BEHAVIOR.md).

Fonte visual: [App · Layouts e componentes no Penpot](https://jatoba-penpot-frontend.pvm0j6.easypanel.host/?screen=workspace&team-id=923a67ca-be6a-802c-8009-091cc2bce977&file-id=923a67ca-be6a-802c-8009-091df7908f80&page-id=f1ec444f-7dfd-8001-8009-092e2cd9e798).

O catálogo tem 86 **telas, formulários e estados**, não 86 páginas independentes
existentes no app. `screens.json` relaciona cada item ao arquivo de origem e
separa as propostas novas. Todos usam dados sintéticos.

## Editar no Penpot

- Os componentes básicos ficam à esquerda: PrimaryButton, SecondaryButton,
  ChoiceChip, InputField, ListItem e ChildCard.
- As telas são componentes `BabyBuddy/Screens/Screen…` com containers Flex.
- Para mudar um botão inteiro, selecione o componente, não apenas seu texto.
  Largura, padding e alinhamento pertencem ao container. Texto é filho do botão.
- Para mudar todas as instâncias, edite o componente principal. Para uma
  ocorrência, ajuste a instância/override. Os campos continuam editáveis no editor.
- `+` abre o menu lateral; Criança abre o perfil; Métricas também está no Resumo.
- As telas de perfil 7/8/9 demonstram a alteração da meta. Oito trocas por dia
  equivalem a três horas; é uma conversão da configuração, não uma recomendação.

## Código entregue

`raw/penpot_handoff.json` reúne a saída original do **Penpot to Flutter 0.0.48**,
extraída dos 99 arquivos visíveis na interface. O sandbox de plugins deste
servidor bloqueou Download handoff. Os cinco assets são os mesmos arquivos
originais usados como entrada no Penpot, sem redesenho.
`gallery/lib/generated/penpot/` contém os widgets Dart exportados e corrigidos
por `normalize_export.py`. As correções de compatibilidade estão descritas em
`EXPORT_NOTES.md`; a saída original permanece disponível para comparação.
`gallery/lib/main.dart` é a galeria de revisão com navegação pelos callbacks.
O mosaico `SelectionDesign` corresponde ao canvas inteiro: a galeria apresenta
cada `Screen…` individualmente, como uma tela, sem usar imagem da tela.

O plugin gera composição visual, componentes, assets e callbacks. API, login
real, gravação, persistência, câmera, notificações e seletores Android pertencem
ao aplicativo. Esta galeria não modifica os registros da família. Os campos
visuais exportados não substituem automaticamente os formulários funcionais do
app. Integração no cliente de produção é uma etapa separada.

## Reexportar

1. Selecione os componentes de tela na página nova.
2. Abra Penpot to Flutter e use **Refresh catalog** após editar os componentes.
3. Use **Download handoff** e salve o bundle em `raw/penpot_handoff.json`.
   Neste servidor, o sandbox bloqueia esse download: a alternativa usada foi
   ler/copiar cada arquivo da lista Generated files e reunir os assets originais.
4. Execute `python3 design/penpot-flutter/import_handoff.py design/penpot-flutter/raw/penpot_handoff.json`.
5. Execute `python3 design/penpot-flutter/normalize_export.py`.
6. Se adicionar ou renomear telas, atualize `screens.json` e execute
   `python3 design/penpot-flutter/build_registry.py`.
7. Execute a validação remota em Docker no Jatobá, conforme `validate-remote.sh`.

O rascunho anterior foi identificado como substituído; a página nova é a fonte
para revisão. Não houve alteração do código funcional em `mobile/` nesta tarefa.

## Validação entregue

Docker no Jatobá, Flutter 3.38.3: análise sem problemas, cinco testes aprovados,
86 telas em duas larguras (172 verificações de layout), navegação + → Criança →
meta 9, alinhamento do botão e quatro renderizações. Build web release aprovado.
Veja `evidence/` e `.spec/features/037-penpot-flutter-handoff/tasks.md`.
A galeria web é um instrumento de revisão isolado, não a migração do app para web.

## Abrir o pacote

No repositório, a pasta é `design/penpot-flutter/gallery`. No ZIP de fontes, é
`BabyBuddy-Penpot-Flutter/gallery`. O arquivo `pubspec.yaml` e os widgets Dart
formam um projeto Flutter separado. As ferramentas remotas assumem os caminhos
deste checkout e do Jatobá; adapte somente o destino caso use outro checkout.

`BabyBuddy-Galeria-Web.zip` contém a galeria já compilada. Extraia em um servidor
HTTP estático para revisão por link. O arquivo HTML precisa ser servido por HTTP;
a abertura direta por `file://` não substitui esse servidor. Nenhuma hospedagem
pública nova foi criada nesta tarefa. O viewer do Penpot continua disponível no
servidor existente, com as permissões de acesso que você já usa.
