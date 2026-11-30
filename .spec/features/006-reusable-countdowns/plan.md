# Plan

1. Verificar `api_v2/countdowns.py`, `countdowns/{services,queries}.py` e os
   componentes CountdownWorkspace/Card/PresetEditor da web, sem alterar API.
2. Store próprio com DTOs, permissões e sessão v2 compartilhada, separado dos
   timers legados. Preservar request_id em armazenamento seguro antes do POST.
3. Tela com Andamento/Salvas/Diário, cadastros e notas; polling de 5 segundos
   somente em primeiro plano, suspenso durante edição. Sem conclusão otimista.
4. Validar HTTP com backend/worker descartáveis da mesma imagem do k3s,
   SQLite dentro do container e fixtures sintéticas. Não gravar no banco k3s.
5. Análise, testes, APK e assinatura persistente em Docker no Jatobá. Entregar
   0.3.0+5; registrar separadamente limitações de Android real e notificações.

Backend isolado/deploy observado:
`192.168.10.1:5000/babybuddy-test/backend@sha256:afd13467632b34ff2fb55281641cbb2b3ac61377e0ded79ba45ade46445da549`.
API tests passam a usar checkout remoto exclusivo `flutter-interface-api`,
permitindo validação isolada sem disputar arquivos com o build Android.
