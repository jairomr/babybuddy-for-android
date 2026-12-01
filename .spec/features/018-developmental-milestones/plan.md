# Developmental Milestones — plan

Modelo Dart filtra datas sem widgets; store coordena leitura/escrita usando
BabyBuddyApi existente (sessão, CSRF, idioma e servidor configurável). Tela
Material reutiliza tema e localização, ações rápidas e seletor nativo de data.
GET milestones com child_id/day; POST milestones/observation com achieved=true.
Permissões can_mark da API; erro de servidor antigo mostrado sem lista fictícia.
Leituras/escritas serializadas; envio incerto exige reconciliação por leitura,
sem reenvio automático. Atualização ao retomar, manual e a cada minuto.
Validação em Docker exclusivo Jatobá: unidades/ widgets, cobertura, análise,
prévias claro/escuro e APK. Não modificar banco familiar nem backend.
