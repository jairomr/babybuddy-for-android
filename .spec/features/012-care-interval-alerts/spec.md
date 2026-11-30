# Care Interval Alerts

Configuração por criança, servidor e usuário, salva neste aparelho. Dois alertas
independentes, desativados inicialmente, sem intervalo sugerido: alimentação e
fralda. O cuidador informa horas e minutos em campos separados; a persistência mantém
o total em minutos. Campos vazios equivalem a zero, mas o total deve ser positivo. Alimentação reúne todos os
tipos e conta desde a finalização; fralda conta desde a troca salva. Sem registro
anterior não inventar horário inicial. Cada novo registro confirmado reinicia o
respectivo prazo; iniciar/cancelar um timer ou falhar ao salvar não reinicia.

Notificar uma vez por registro/intervalo, inclusive quando vencido ao ativar.
Não registrar cuidados automaticamente. Preservar remédios, eventos e contagens.
Solicitar permissão Android ao ativar; explicar alarmes exatos quando indisponíveis.
Dados alterados por outro cuidador dependem da próxima sincronização; não há
consulta à API com app fechado. Alarmes já agendados funcionam localmente e são
restaurados após reboot/atualização. Logout cancela todos os alarmes; preferências
locais por conta permanecem. Intervalo validado entre 1 e 525600 minutos (limite
técnico de armazenamento/agendamento, não recomendação de cuidado).
