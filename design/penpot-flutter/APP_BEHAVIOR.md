# Referência para editar componentes

Use os widgets de `mobile/lib` como referência de comportamento. A edição visual
no Penpot informa espaçamento, cores, dimensões e organização dos filhos. No
Flutter, aplique essas mudanças ao widget correspondente, preservando seus
callbacks, estado, permissões e localização.

| Componente | Comportamento atual | Fonte |
| --- | --- | --- |
| Cartão da criança | Foto ou inicial, nome, idade quando disponível, atalho opcional dos widgets Android e ícone de seleção. Tocar no cartão abre a lista pela parte de baixo. Selecionar fecha a lista e atualiza a criança na mesma aba. | `features/care/care_screen.dart`, `features/care/child_avatar.dart` |
| Cronômetros | Iniciar atualiza o cartão. Parar sono ou tempo de bruços salva diretamente. Parar alimentação ou extração abre o editor inferior. | `features/care/care_screen.dart`, `features/care/care_editor.dart` |
| Notas do cronômetro ou fralda | Abre editor inferior. Fechar conserva as notas no rascunho. | `features/care/care_screen.dart` |
| Fralda | Xixi, cocô, cor e pomada são escolhas na própria tela. Salvar registra o cuidado na tela atual. | `features/care/care_screen.dart`, `features/care/diaper_colors.dart` |
| Comida | Abre o editor inferior direto. Busca, porções e avaliação fazem parte do editor. | `features/care/care_editor.dart`, `features/feeding/food_portions_editor.dart` |
| Configurações | Abre painel inferior. | `features/care/care_screen.dart` |
| Ícones de cuidados | Usam os assets originais e o widget CareIcon. | `core/care_icon.dart`, `tools/flutter/icons.sha256` |

O protótipo ainda usa dados de exemplo. O ZIP anterior contém a exportação
anterior a esta revisão. Consulte o código do app para as interações que ainda
não foram conferidas no Penpot.
