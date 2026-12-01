# 015 — Technical Plan

## Existing flow

`mobile/lib/features/care/api_care_store.dart` grava Timer no servidor em `start`,
consulta status e recupera timers em `_load`. `save` obtém formulário, envia início/fim
e consome timer. `care_editor.dart` contém escolhas e finalização; `care_screen.dart`
cuida de atualização e retomada. Usar isso como referência de interação.

## Proposed implementation

Criar módulo `features/custom_activities`, com modelos, store/repositório e telas.
Usar `BabyBuddyApi` para sessão/CSRF, `SessionStorage` para rascunhos e requisições
pendentes. Reutilizar temas, localização e tratamento de erros existentes.
Não inserir identidades dinâmicas no enum `CareKind`, nem codificar IDs em nomes de timers.

API nova sob `/api/v2/custom-activities/`, definida na feature 022 do servidor.
Início recebe UUID persistido antes da escrita. Finalizar envia ID, versão e término
fixado, mantendo esse término ao repetir após timeout. Sucesso seguido de falha de
refresh não reapresenta salvamento como falho. Estado running/completed persiste no
servidor e relógio local deriva do início, sem precisar manter aplicativo aberto.

Atualizações de leitura usam geração para não sobrescrever mutações recentes.
Rascunhos/request IDs são isolados por servidor, conta, criança e realização.
Resolver no contrato a política de múltiplas realizações simultâneas da mesma atividade
antes de liberar Start; não descartar silenciosamente timer de outro cuidador.

## Validation

Executar análise, formatação, testes Dart/widgets e build exclusivamente em Docker
no Jatobá via SSH `jatoba`, com diretório isolado e recursos limitados. Usar backend
sintético descartável; nunca banco familiar. Consultar runner `tools/flutter/remote.sh`
e confirmar destino antes de sincronizar. Não fixar servidor ou solicitar senha no chat.

Testar parsing, relógio, início/fim, retry, retomada, troca de criança, permissões,
rascunhos e conflitos. Medir código de produção novo/alterado separadamente com >=95%.
Inspecionar telas claro/escuro, estados vazio/erro/carregamento, escolhas diretas e
finalização. ADB/aparelho deve ser verificado antes de alegar validação física.
