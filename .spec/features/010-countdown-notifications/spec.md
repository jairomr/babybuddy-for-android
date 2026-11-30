# Countdown Notifications

Avisar no Android quando o prazo de uma contagem acabar, inclusive sem Flutter
em primeiro plano. O aviso descreve tempo encerrado, não confirma realização do
cuidado (por exemplo, não afirma que o bebê arrotou). Preservar amamentação.

Reutilizar AlarmManager, receiver, permissões, chave de deduplicação e restauração
existentes. Início confirmado agenda imediatamente; cancelamento confirmado remove
o alarme. Agendas de remédios/eventos e contagens coexistem. Mostrar na tela
Contagens a ativação de notificações e acesso a alarmes exatos.
