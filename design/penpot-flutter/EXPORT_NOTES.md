# Exportação e compatibilidade

Origem: Penpot to Flutter 0.0.48, plugin instalado pelo usuário.
Referência: https://github.com/bdlukaa/penpot2flutter

O sandbox do iframe deste servidor não inclui `allow-downloads`; a tentativa de
Download handoff não produziu arquivo acessível. Foram lidos os 99 arquivos da
lista Generated files pela própria interface. O bundle em `raw/` foi reunido a
partir desse conteúdo, com os cinco arquivos originais de imagem usados na tela.
Não é um desenho convertido em PNG nem um gerador que imita a saída do plugin.

A saída contém 86 componentes Screen…, seis componentes básicos, composição do
canvas, metadados de protótipo, estilos, assets e exports. O manifesto não conta
a si próprio, por isso lista 98 arquivos. Existem 358 interações no manifesto.

## Correções aplicadas após exportar

O plugin informou zero erros e zero warnings na seleção final, mas isso não
substituiu a validação Dart/Flutter. Foram reproduzidos e corrigidos:

- Filhos Flex exportados na ordem de pintura inversa à ordem visual do Penpot.
- Flex com wrap exportado como Row, provocando overflow das opções de fralda.
- Alturas da fotografia do layout tratadas como fixas apesar do conteúdo auto.
- Dimensões de instâncias em linhas não limitadas ao espaço disponível.
- Nome ChoiceChip conflitante com o widget homônimo do Material.
- `const Container` inválido e caminhos relativos incorretos no export da biblioteca.
- Cor branca do PrimaryButton perdida ao compartilhar um estilo tipográfico.
- Símbolos de ícones não disponíveis em Roboto: a galeria usa equivalentes Material
  por meio de `DesignText`, conservando imagens originais dos cuidados.

`normalize_export.py` aplica esses ajustes de forma determinística a partir de
`raw/penpot_handoff.json`. Não modifica o plugin instalado nem o servidor Penpot.
`gallery/lib/generated/penpot/` é a saída ajustada e formatada no Jatobá; `raw/`
permite comparar com a saída original. Reavalie as correções ao atualizar o plugin.

## Camada de revisão

`main.dart` e `screen_registry.dart` conectam os callbacks de protótipo, exibem o
menu lateral, oferecem o catálogo e larguras de 320/390/430 px. São código de
integração da galeria, não saída automática do exportador. Os campos são
representações visuais; gravações, câmera, permissões, anexos e registros são
simulados. O perfil navega entre os exemplos de metas 7, 8 e 9. Não há acesso à API.

A composição de canvas `SelectionDesign` usa Positioned para distribuir as telas
no espaço de trabalho. Ela não é usada para exibir uma tela na galeria. Cada
Screen… contém a hierarquia real de Row, Column, Wrap e componentes reutilizáveis.
Os textos de revisão são portugueses e os parâmetros dos componentes permitem
injetar o catálogo de localização do app na integração futura.
