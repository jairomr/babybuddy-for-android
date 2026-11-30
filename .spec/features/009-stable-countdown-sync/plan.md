# Implementation Plan

Separar sincronização de gravações no CountdownStore. Serializar leituras do
mesmo filtro e invalidar respostas anteriores quando houver ação, troca de filtro
ou descarte. Manter cards e relógio durante leitura ou erro de conexão.

Oferecer notificações após montar CareScreen autenticada, usando status nativo,
SessionStorage e ReminderService. Não alterar os fluxos de amamentação.

Build, formatação, análise e testes exclusivamente em Docker no Jatobá.
Servidor/web: feature 012 no repositório irmão. Não modificar Nginx/WSGI.
