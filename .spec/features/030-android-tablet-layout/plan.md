# Plan

Reutilizar widgets e stores; componentes AdaptiveCards e ReadingWidth, sem novo
modelo de dados. Conteúdo principal preserva sua identidade na troca entre menu
inferior e lateral. Cartões mantêm altura natural e ordem de leitura. Navegação
lateral rolável em janelas baixas. Sem SDK/dependências adicionais.

Executar exclusivamente em Docker Jatobá, snapshot tablet-20261201, imagem
babybuddy-flutter:3.38.3,4 CPUs/8GiB, caches e assinatura existentes. Testes
responsivos com dados sintéticos, regressão geral, análise, prévias e APK.
