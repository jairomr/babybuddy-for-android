# Plan

Reutilizar CareEditor em modo quickFood, com título/ícone Comida e sem seletor de
tipo. Separar rascunho do timer por chave quick-food, na mesma persistência segura
por conta/criança. Salvar em feedings com start=end e sem consumir timers.
Reutilizar o ícone existente solid_food.png. Manter acesso cronometrado atual.

Executar formatação/análise/testes/build exclusivamente no Docker Jatobá,
diretório exclusivo `~/builds/babybuddy-for-android/quick-food-20261130`.
Testar UI de entrada/retomada, timers intactos, persistência e contrato HTTP
em SQLite descartável. Inspecionar prévias claro/escuro e conferir assinatura/APK.
