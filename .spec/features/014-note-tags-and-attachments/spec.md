# Note Tags and Attachments

Atualizar notas Android para contrato atual da API v2: tags por categoria, cores,
seleção direta e nomes livres; anexos privados, múltiplos arquivos, abrir e remover
anexos ao editar. Preservar acesso rápido, ícone, texto e rascunhos por conta/criança.
Usar seletor de documentos Android sem permissão ampla de armazenamento.

API: forms/notes e resources/notes/{id} fornecem fields.tags.suggestions com
name/color/category/category_id, attachments e uploads_enabled. POST multipart
com values JSON, attachments repetidos e remove_attachments repetidos. Respeitar
can_change, campos disabled e uploads_enabled; até 20 arquivos não vazios de
10 MB cada, 90 MB totais por envio. Downloads autenticados pela mesma origem, sem cookies na URL.

Não alterar API/web, criar biblioteca de tags paralela, nem reenviar escritas
automaticamente após resposta incerta. Conservar anexos legados não editados.
