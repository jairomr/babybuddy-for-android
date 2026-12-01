# Plan

Gerar runners iOS/Windows no Docker Jatobá com Flutter3.38.3. Manter Android e
seus canais, adicionando adaptadores de arquivos/navegador nas novas plataformas.
Fixar dependências compatíveis com Dart3.10.1 e versionar lockfile. Ícones derivados
do artwork já usado no Android, sem fotografia nova.

Workflow: validar versão, formato, análise/testes; build Android em Ubuntu,
iOS sem codesign em macOS e Windows em Windows2022. Upload como artifacts;
publicar Release somente após todos os builds passarem. Actions fixadas em SHA.
Assinatura Android restaurada de Secret e certificado conferido contra versão
existente. Remover arquivo privado ao encerrar job. GitHub CLI autenticado pelo
usuário para cadastrar o Secret, sem imprimir seu conteúdo.

Testar cópia/limites de anexos e indisponibilidade explícita de alarmes. Regressão
no Docker Jatobá. Validar builds reais nos runners de cada SO; não confundir
compilação com teste em aparelho ou assinatura Apple/Windows.
