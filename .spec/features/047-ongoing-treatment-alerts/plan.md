# 047 — Technical Plan

TreatmentStore encapsula API/listagem/ativação e chama a sincronização existente
de CareStore/ReminderService. TreatmentScreen oferece ações diretas. Editor de
registros compartilhado aceita criação de tratamentos e esconde campos de agenda
no modo manual, preservando campos de outros cuidados.

ScheduledDose distingue uso se necessário e registro sem agenda. DoseCard mantém
confirmação, horário real e permissões; ApiCareStore usa `/treatments/{id}/record/`
para registro manual com UUID persistido. Os demais seguem `/confirm/`.

Testar dependências com fakes de HTTP/armazenamento/canais; não substituir regras
sob teste. Validar suíte completa e mudanças de alertas, medicação e editor,
medindo código novo e linhas alteradas separadamente. Tudo em Docker/Jatobá.
Registrar visual conectado e dispositivo separadamente de testes de widgets.
