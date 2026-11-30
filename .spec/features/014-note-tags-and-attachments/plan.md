# Implementation Plan

NotesStore/NotesScreen isolados; entrada pelo atalho existente e notas do Diário.
Cliente HTTP multipart com comprimento conhecido e leitura de arquivos em fluxo;
download autenticado em arquivo privado, abertura temporária via FileProvider.
Ponte nativa para ACTION_OPEN_DOCUMENT, cópia privada e validação de limites;
sem SDK/dependências instalados localmente. Persistir rascunho e anexos selecionados
até confirmação. Seleção de tags por sugestões filtradas no backend e categoria.

Testar contrato HTTP, limites/CSRF/isolamento de origem, tags com vírgula, rascunhos,
falhas e leitura/edição; widgets e ponte nativa no Docker Jatobá. Backend sintético
isolado para integração. Conferir prévias, versão/assinatura e entregar APK na LAN.
