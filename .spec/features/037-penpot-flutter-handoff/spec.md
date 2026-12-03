# Penpot Flutter handoff
Solicitação de 02/12/2026: reconstruir a proposta usando componentes aninhados,
Flex Layout e alinhamento; cobrir as telas do aplicativo e entregar código de tela
exportado pelo plugin Penpot to Flutter. A montagem absoluta anterior é substituída.

## Escopo
- Inventário em design/penpot-flutter/screens.json, incluindo telas, modais e estados.
- Nova página no mesmo arquivo Penpot com componentes reutilizáveis e instâncias.
- Hoje, Remédios, Marcos, Atividades, Resumo/Diário e fluxos auxiliares do checkout.
- Propostas: menu +, nome centralizado, engrenagem, perfil, métricas e intercorrências.
- Meta diária de fraldas mostra o intervalo equivalente; três modos do perfil.
- Código exportado, assets, manifesto e galeria executável isolada do cliente real.
- Nenhuma escrita no backend da família e nenhuma substituição dos fluxos reais.

## Limites
O exportador entrega composição visual e callbacks. Autenticação, API, validação,
persistência, câmera, alarmes, seletor nativo e lógica de negócio não são gerados
pelo plugin. Dados são sintéticos. As traduções literais de revisão do Penpot não
substituem o catálogo de localização do aplicativo de produção.

## Aceite
- Botão move/redimensiona junto com conteúdo e mantém alinhamento.
- Campos/cartões/abas pertencem aos containers apropriados.
- Exportação contém Row/Column e widgets de componentes.
- Galeria compila e passa análise/testes de renderização em Docker no Jatobá.
- Inventário distingue telas existentes, propostas e representação de UI do sistema.
