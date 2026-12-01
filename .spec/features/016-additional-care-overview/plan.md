# 016 — Technical Plan

Módulos independentes com BabyBuddyApi e SessionStorage existentes. Estado isolado
por origem/conta/criança; UUID de início e payload de término persistidos antes de
POST; retries de atividades repetem identidade e término. Leitura não bloqueia
atalhos existentes, ignora respostas antigas e mantém conteúdo durante refresh.
Intercorrências usam formulário/versionamento de recursos existente; sem retry
silencioso de gravação incerta não idempotente. Relatórios nativos usam os três
endpoints novos; administração avançada abre navegador externo sem sessão na URL.
Resumo extra independente do resumo nativo atual para não alterar seu fuso/cálculos.
Controles de recolher mantêm estado e atalhos ao expandir.

Validação exclusivamente Docker/Jatobá, diretório custom-care-20261130, Flutter
3.38.3, caches persistentes e limites 4CPU/8GiB. Backend sintético separado. Cobertura
>=95% dos módulos novos e linhas executáveis alteradas; regressões Dart/Robolectric,
previews claro/escuro, build e assinatura. Aparelho físico depende de disponibilidade.
