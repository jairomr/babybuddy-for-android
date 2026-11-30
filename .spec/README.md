# Flutter migration specifications

Planejamento e acompanhamento do aplicativo Android Flutter. Regras gerais e
fases em [AGENTS.md](../AGENTS.md). Desenvolvimento autorizado em 29/11/2026.

| Feature | Estado | Dependências |
| --- | --- | --- |
| [008 — Events and Reminders](features/008-events-and-reminders/spec.md) | Eventos nativos, lembretes Android e APK 0.4.0 entregues | Validação das notificações em aparelho pendente; sincronização ao abrir/atualizar |
| [007 — Personalized Launcher](features/007-personalized-launcher/spec.md) | Nome Maria Morgana, foto cadastrada e APK 0.3.1 entregues | Conferência visual no launcher do aparelho pendente |
| [001 — Quick Medication Logging](features/001-quick-medication-logging/spec.md) | Integração real implementada na feature 003; validação Android pendente | Autenticação e API |
| [006 — Reusable Countdowns](features/006-reusable-countdowns/spec.md) | Cadastros, contagens, histórico/notas e APK 0.3.0 entregues | API v2/worker; aviso visual sem alarme nativo fechado |
| [005 — Child Profile Photo](features/005-child-profile-photo/spec.md) | Foto, 30 testes e APK 0.2.2 entregues; assinatura debug persistida | Foto cadastrada no servidor |
| [004 — Open Platform from Journal](features/004-open-platform-from-journal/spec.md) | Botões, 27 testes e APK 0.2.1 entregues; navegador real pendente | Servidor configurado e navegador Android |
| [003 — Server Connection and Diaper Color](features/003-server-connection-and-diaper-color/spec.md) | API real, cor, testes e APK 0.2.0 entregues; Android real pendente | API v2 e sessão; Docker no Jatobá |
| [002 — Flutter Interface Foundation](features/002-flutter-interface-foundation/spec.md) | Prévia e APK entregues | Docker no Jatobá; ícones originais |

Cada feature contém `spec.md`, `plan.md` e `tasks.md`. Numeração identifica a
feature; a ordem de execução segue as dependências e o plano geral.
