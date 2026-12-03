# Plan

1. Três providers RemoteViews e configuração Android por criança, com catálogo
   local sincronizado pelo app e tamanhos próprios.
2. Serviço em primeiro plano inicia engine Flutter para ações explícitas de
   timer/fralda, usando sessão segura e API existente sem alterar rascunhos.
3. Canal de intents frio/quente, validado após autenticação e recarga da criança.
   Reusar editor de alimentação e comida; atalho por criança. Persistir parada
   vinculada ao início daquele timer, sem reaplicá-la a outro.
4. Nome/versão em todas as plataformas. Testes Dart e Robolectric, análise e
   APK universal no Docker Jatobá; verificar assinatura e download LAN.
