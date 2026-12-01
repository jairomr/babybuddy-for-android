# 017 — Technical Plan

BathStore usa BabyBuddyApi/SessionStorage existentes; UI BathScreen usa data e hora
nativas, notas opcionais, salvar e histórico. BathOverview mantém estado próprio por
criança e não bloqueia timers existentes. Catálogo determina permissões e suporte.
Persistir marcador de resposta incerta antes de POST; nenhum reenvio automático.
Resumo usa relógio informado pelo servidor; horário enviado em UTC.

Pomada estende CareDraft e persistência existente; API envia rash_cream somente se
exposto no formulário. CareKind permanece intacto; CareIcon identifica recurso baths
no histórico. Adição de schema no servidor preserva desconhecidos com NULL.

Testes e build exclusivamente em Docker/Jatobá no diretório custom-care-20261130.
Imagem babybuddy-flutter:3.38.3; backend sintético babybuddy-bath-api-test sem portas
publicadas ou volume familiar. Unidade de UI/estado e rede simulada separada de HTTP.
