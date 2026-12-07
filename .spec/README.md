# Flutter migration specifications

- [047 — Ongoing Treatment Alerts](features/047-ongoing-treatment-alerts/spec.md): in progress; recurring alerts while active and manual treatments without a schedule.

- [045 — Today Diaper Tags](features/045-today-diaper-tags/spec.md): implemented locally; tests and APK passed, connected visual verification pending.

- [042 — Windows Screen Validation](features/042-windows-screen-validation/spec.md): validação visual no runner Windows, claro/escuro e duas dimensões de janela.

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

| [015 — Custom Activity Timers](features/015-custom-activity-timers/spec.md) | Especificado; fundação backend iniciada na feature 022 do servidor | Catálogo/áreas e Start/Finalizar Android; integração e validação pendentes |

| [016 — Additional Care Overview](features/016-additional-care-overview/spec.md) | Em implementação | Intercorrências, atividades, resumos e relatórios Android; preservar cuidados rápidos |

| 017 | [Bath and Diaper Care](features/017-bath-and-diaper-care/spec.md) | completed — preview | Native baths and diaper rash cream choices |

| 018 | [Developmental Milestones](features/018-developmental-milestones/spec.md) | APK 0.8.0 entregue; HTTP e aparelho pendentes | Marcos pendentes dentro do período esperado |

| 019 | [Milestone Overview](features/019-milestone-overview/spec.md) | APK 0.8.1 entregue | Pendentes no período diretamente na visão geral |

- [020 — Food catalog](features/020-food-catalog/spec.md): catálogo, favoritos,
  porções, unidades e avaliações no fluxo nativo de alimentação.
- [021 — Quick food entry](features/021-quick-food-entry/spec.md): botão Comida
  na tela inicial, formulário predefinido e registro sem cronômetro.
- [022 — Bath button and last breast](features/022-bath-button-and-last-breast/spec.md):
  tempo dentro do botão Banho e escolha do último seio para Ambos.
- [023 — Milestones tab](features/023-milestones-tab/spec.md): aba Marcos,
  pendentes acumulados, atingidos pela data real e cards com destaque vermelho.
- [024 — Profile care intervals](features/024-profile-care-intervals/spec.md):
  alertas e cores de alimentação/fralda a partir do perfil da criança.
- [025 — Notification inbox](features/025-notification-inbox/spec.md): sino no
  topo, histórico local de notificações emitidas e marcação de leitura.

- [026 — Idiomas da plataforma e select compacto](features/026-platform-languages/spec.md)
- [027 — Today alerts](features/027-today-alerts/spec.md): alertas no topo de
  Hoje para doses pendentes, intervalos vencidos e marcos vencidos; abas próprias
  preservadas, sem duplicar os blocos gerais na tela inicial.

- [028 — Skip Medication Dose](features/028-skip-medication-dose/spec.md) — APK 0.14.1 entregue; API publicada na versão 3.0.0, mantendo /api/v2/.

- [029 — Activities and Weekly Calendar](features/029-activities-and-weekly-calendar/spec.md): APK0.15.0 entregue; Resumo/Diário juntos, atividades, idade e calendário semanal.
- [030 — Android Tablet Layout](features/030-android-tablet-layout/spec.md):
  APK 0.16.0 entregue: navegação lateral, cartões adaptativos, rotação e janela dividida.
- [031 — Multiplatform GitHub Releases](features/031-multiplatform-releases/spec.md):
  Android APK, Windows instalador/ZIP e iOS sem assinatura via GitHub Actions.
- [032 — Home Widgets](features/032-home-widgets/spec.md):
  widgets Android de alimentação, fralda e comida, atalho por criança e Baby Buddy 3.0.0.

- [033 — Widget Care Cards](features/033-widget-care-cards/spec.md):
  tema dos cards, opções diretas de fralda, último cuidado e cores por intervalo do perfil.

- [034 — QR App Pairing](features/034-qr-app-pairing/spec.md): APK 3.0.2, conexão por QR ou token individual e sessão revogável. Implantação backend e validação de câmera física pendentes.

- [035 — Widget Live Updates](features/035-widget-live-updates/spec.md): SSE, recuperação Android e correção do relógio; backend feature046.

- [039 — Hoje e histórico unificado no Resumo](features/039-home-shortcuts-and-unified-journal/spec.md)

- [040 — Edição de intercorrências e métricas](features/040-health-record-editing/spec.md)

- [041 — Edição de cuidados dentro do aplicativo](features/041-native-journal-editing/spec.md)

- [044 — Growth and Feeding Analysis](features/044-growth-and-feeding-analysis/spec.md): shared growth and breastfeeding narratives; validation in progress.

- [044 — Diaper Stock Alerts](features/044-diaper-stock-alerts/spec.md): implemented locally; connected/device validation pending.

- [062 — Diaper Brand Weight Limits](features/062-diaper-brand-weight-limits/spec.md): limites por marca no perfil da criança e previsão com referência personalizada; implementação local, validação Android conectada pendente.
