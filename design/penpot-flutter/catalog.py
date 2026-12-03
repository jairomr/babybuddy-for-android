"""Visual inventory. Synthetic values; no production writes."""
import json
from pathlib import Path
S=[]
def add(id,title,source,content,main=False,back='home'):
 S.append(dict(id=id,title=title,source='mobile/lib/features/'+source,content=content,main=main,back=back))
def field(k,v=''):return ['field',k,v]
def action(k,t,p=False):return ['action',k,t,p]
def item(k,v,t):return ['item',k,v,t]
def chips(v,s=None,t=None):return ['chips',v,s,t or []]
def card(k,v,a=None):return ['card',k,v,a or []]
def text(v):return ['text',v]
add('login','Conectar','session/session_gate.dart',[['title','babybuddy.'],field('Idioma','Português (Brasil)'),field('Endereço do servidor','https://babybuddy.example.org'),field('Usuário'),field('Senha','••••••••'),action('Entrar','home',True),action('Conectar com token ou QR','pairing')])
add('pairing','Conectar com token','session/app_pairing_screen.dart',[text('Use o código gerado na plataforma.'),field('Endereço do servidor','https://babybuddy.example.org'),field('Token de conexão'),action('Ler QR code','scanner',True),action('Conectar','home',True)],back='login')
add('scanner','Ler QR code','session/qr_scanner_screen.dart',[card('Área da câmera','Posicione o QR code de conexão nesta área.'),text('Câmera disponível no aplicativo.'),action('Digitar token','pairing')],back='pairing')
add('children','Selecionar criança','care/care_screen.dart',[item('Criança de teste','4 meses · selecionada','home'),item('Outra criança de teste','2 anos','home'),action('Editar perfil','profile')])
add('home','Hoje','care/care_screen.dart',[
 text('Quarta-feira, 2 de dezembro'),card('Cuidados de hoje','Alimentação há 2 h 40 min · dose às 14:00',[['Ver remédios','medications']]),
 card('Amamentação / alimentação','00:00:00 · No seu tempo',[['Iniciar','feeding_active',True],['Comida · registro direto','food']]),
 card('Sono','00:00:00',[['Iniciar sono','sleep_active',True]]),card('Tempo de bruços','00:00:00',[['Iniciar','tummy_active',True]]),
 card('Fralda','Xixi, cocô, cor e pomada',[['Registrar fralda','diaper',True]]),card('Extração','00:00:00',[['Iniciar extração','pumping_active',True]]),
 ['actions',[['Anotação','note'],['Banho · há 2 h','bath']]],action('Intercorrência','incident'),action('Contagens','countdowns'),
 item('Marcos','Veja os marcos pendentes','milestones'),item('Cuidados recentes','Última alimentação às 09:20','journal')],True)
for key,title in [('feeding','Alimentação'),('sleep','Sono'),('tummy','Tempo de bruços'),('pumping','Extração')]:
 add(key+'_active',title+' em andamento','care/care_screen.dart',[['clock','00:12:35'],text('Iniciado hoje às 10:24'),action('Notas do cronômetro','timer_notes'),action('Parar e concluir',key+'_editor',True),action('Voltar mantendo cronômetro','home')])
add('timer_notes','Notas do cronômetro','care/care_screen.dart',[field('Notas'),text('Rascunho associado ao cronômetro.'),action('Fechar','home')])
add('feeding_editor','Concluir alimentação','care/care_editor.dart',[
 chips(['Leite materno','Fórmula','Fortificado','Comida'],'Leite materno',['feeding_editor','formula','formula','food']),
 ['title','Método'],chips(['Esquerdo','Direito','Ambos'],'Ambos'),['title','Último seio (opcional)'],chips(['Esquerdo','Direito'],'Direito'),field('Quantidade (opcional)'),action('Sem quantidade','feeding_editor'),field('Notas'),action('Salvar alimentação','saved',True)])
add('formula','Concluir mamadeira','care/care_editor.dart',[chips(['Leite materno','Fórmula','Fortificado','Comida'],'Fórmula',['feeding_editor','formula','formula','food']),chips(['Mamadeira'],'Mamadeira'),field('Quantidade','120'),field('Unidade','mL'),field('Notas'),action('Salvar alimentação','saved',True)])
add('food','Comida','feeding/food_portions_editor.dart',[chips(['Com ajuda','Sozinho'],'Com ajuda'),action('Buscar ou adicionar alimento','food_search'),card('Banana','1 porção · avaliação opcional',[['Editar porção','food_portion']]),field('Notas'),action('Salvar refeição','saved',True)])
add('food_search','Escolher alimento','feeding/food_portions_editor.dart',[field('Buscar alimento'),chips(['Todos','Favoritos'],'Todos'),item('Banana','Favorito · fruta','food_portion'),item('Maçã','Fruta','food_portion'),action('Novo alimento','food_new')],back='food')
add('food_portion','Porção e avaliação','feeding/food_portions_editor.dart',[['title','Banana'],field('Quantidade','1'),field('Unidade','Porção'),chips(['1','2','3','4','5'],'4'),text('Avaliação opcional'),action('Adicionar à refeição','food',True)],back='food')
add('food_new','Novo alimento','feeding/food_portions_editor.dart',[field('Nome'),field('Quantidade'),field('Unidade'),text('Criado somente ao salvar a refeição.'),action('Usar na refeição','food',True)],back='food')
for key,title in [('sleep','Concluir sono'),('tummy','Concluir tempo de bruços'),('pumping','Concluir extração')]:
 add(key+'_editor',title,'care/care_editor.dart',[text('Duração: 12 min 35 s')]+([field('Quantidade (opcional)','80 mL')] if key=='pumping' else [])+[field('Notas'),action('Salvar registro','saved',True)])
add('diaper','Fralda','care/care_screen.dart',[['title','O que teve?'],chips(['Xixi','Cocô','Ambos'],'Ambos'),['title','Cor'],chips(['Amarelo','Marrom','Verde','Preto','Vermelho','Branco'],'Amarelo'),['title','Usou pomada para assadura?'],chips(['Sim','Não'],'Não'),field('Notas (opcional)'),action('Salvar fralda','saved',True)])
add('note','Anotação','notes/notes_screen.dart',[field('Anotação'),['title','Tags'],chips(['Rotina','Saúde','Alimentação'],'Rotina'),field('Nova tag'),action('Adicionar anexos','attachments'),text('Até 10 MB por arquivo.'),action('Salvar anotação','saved',True)])
add('attachments','Anexos','notes/notes_screen.dart',[action('Escolher arquivos','attachments'),item('anotacao-exemplo.pdf','Documento sintético · 120 KB','note_detail'),action('Remover arquivo','note'),action('Concluir','note',True)],back='note')
add('note_detail','Detalhes da anotação','notes/notes_screen.dart',[text('02/12/2026 · 09:40'),card('Anotação','Acordou tranquila.'),chips(['Rotina'],'Rotina'),item('anotacao-exemplo.pdf','Abrir anexo','attachments'),action('Editar','note'),action('Excluir','delete')],back='journal')
add('bath','Banho','baths/bath_screen.dart',[text('Último banho há 2 h'),field('Notas'),action('Registrar banho agora','saved',True),['title','Histórico'],item('Hoje, 08:24','Banho registrado','record')])
add('medications','Remédios','medications/dose_card.dart',[chips(['Hoje','Próximas doses','Histórico'],'Hoje',['medications','medications_next','medications_history']),card('Medicamento de teste','1 mL · 14:00 · pendente',[['Dei agora','dose_confirm',True],['Já dei antes','dose_time'],['Pular dose','dose_skip']])],True)
add('medications_next','Próximas doses','care/care_screen.dart',[item('Medicamento de teste','Hoje, 20:00 · 1 mL','dose_confirm'),item('Medicamento de teste','Amanhã, 08:00 · 1 mL','dose_confirm')],back='medications')
add('medications_history','Histórico de doses','care/care_screen.dart',[item('Medicamento de teste','Dada hoje às 08:03 · 1 mL','record')],back='medications')
add('dose_confirm','Confirmar administração','care/care_screen.dart',[['title','Medicamento de teste'],text('1 mL · dar agora'),action('Confirmar administração','dose_done',True),action('Cancelar','medications')],back='medications')
add('dose_time','Já dei antes','care/care_screen.dart',[field('Data e horário real','02/12/2026, 13:45'),action('Continuar','dose_confirm',True)],back='medications')
add('dose_skip','Pular dose','care/care_screen.dart',[text('Medicamento de teste · 14:00'),field('Motivo (opcional)'),action('Confirmar dose pulada','medications_history',True),action('Cancelar','medications')],back='medications')
add('dose_done','Dose confirmada','medications/dose_card.dart',[card('Dada','Medicamento de teste · 1 mL · 14:02'),text('Estado ilustrativo do protótipo.'),action('Voltar aos remédios','medications',True)],back='medications')
add('milestones','Marcos','milestones/milestone_screen.dart',[['actions',[['‹ Novembro','milestones'],['Dezembro 2026','milestones'],['›','milestones']]],chips(['Pendentes','Atingidos'],'Pendentes',['milestones','milestones_done']),card('Sustentar a cabeça','Pendente · aplicável ao período',[['Visto hoje','saved',True],['Visto antes','milestone_date']])],True)
add('milestones_done','Marcos atingidos','milestones/milestone_screen.dart',[item('Sorriso social','Atingido em 01/12/2026','milestone_date')],back='milestones')
add('milestone_date','Visto antes','milestones/milestone_screen.dart',[['title','Sustentar a cabeça'],field('Data da conquista','01/12/2026'),action('Confirmar conquista','saved',True)],back='milestones')
add('activities','Atividades','custom_activities/activity_screen.dart',[chips(['Atividades','Contagens'],'Atividades',['activities','countdowns']),field('Buscar atividade'),chips(['Todas','Favoritas'],'Todas'),item('Leitura','Comunicação · favorita','activity_detail'),item('Passeio','Movimento','activity_detail'),action('Nova atividade','activity_new'),action('Categorias e áreas','activity_catalog')],True)
add('activity_detail','Detalhes da atividade','custom_activities/activity_screen.dart',[card('Leitura','Comunicação · linguagem'),action('Iniciar atividade','activity_active',True),action('Adicionar aos favoritos','activities'),['title','Histórico'],item('Ontem, 18:00','15 min · leitura com figuras','record')],back='activities')
add('activity_active','Atividade em andamento','custom_activities/activity_screen.dart',[['title','Leitura'],['clock','00:08:42'],action('Concluir','activity_finish',True)],back='activities')
add('activity_finish','Concluir atividade','custom_activities/finish_activity_screen.dart',[['title','Leitura'],field('Resposta ao campo da atividade'),field('Notas'),text('Campos adicionais dependem do cadastro.'),action('Salvar','saved',True)],back='activity_active')
add('activity_new','Nova atividade','custom_activities/activity_screen.dart',[field('Nome'),chips(['Comunicação','Movimento'],'Comunicação'),chips(['Linguagem','Coordenação'],'Linguagem'),action('Salvar atividade','activities',True)],back='activities')
add('activity_catalog','Categorias e áreas','custom_activities/activity_screen.dart',[item('Comunicação','Categoria','category_new'),item('Linguagem','Área','area_new'),action('Nova categoria','category_new'),action('Nova área','area_new')],back='activities')
for id,title in [('category_new','Nova categoria'),('area_new','Nova área')]:add(id,title,'custom_activities/activity_screen.dart',[field('Nome'),action('Salvar','activity_catalog',True)],back='activity_catalog')
add('countdowns','Contagens','countdowns/countdown_screen.dart',[chips(['Em andamento','Cadastros','Histórico'],'Em andamento',['countdowns','countdown_presets','countdown_history']),card('Arroto','Faltam 04:32 · prazo do servidor',[['Cancelar','countdown_cancel']]),text('Prazo concluído não significa cuidado realizado.'),action('Iniciar contagem','countdown_presets'),action('Notificações','reminders')],back='activities')
add('countdown_presets','Cadastros de contagens','countdowns/countdown_screen.dart',[card('Arroto','20 minutos',[['Iniciar','countdowns',True],['Editar','countdown_edit']]),action('Novo cadastro','countdown_edit')],back='countdowns')
add('countdown_edit','Cadastro de contagem','countdowns/countdown_screen.dart',[field('Motivo','Arroto'),field('Duração em minutos','20'),chips(['Ativo','Inativo'],'Ativo'),action('Salvar cadastro','countdown_presets',True)],back='countdown_presets')
add('countdown_history','Histórico de contagens','countdowns/countdown_screen.dart',[item('Arroto','Prazo encerrado hoje às 10:20','countdown_notes')],back='countdowns')
add('countdown_notes','Notas da contagem','countdowns/countdown_screen.dart',[text('Arroto · prazo encerrado às 10:20'),field('Notas posteriores'),action('Salvar notas','countdown_history',True)],back='countdown_history')
add('countdown_cancel','Cancelar contagem','countdowns/countdown_screen.dart',[text('Cancelar a contagem Arroto em andamento?'),action('Confirmar cancelamento','countdowns',True),action('Manter contagem','countdowns')],back='countdowns')
add('summary','Resumo','summary/summary_panel.dart',[chips(['Cuidados','Métricas'],'Cuidados',['summary','metrics']),text('2 de dezembro · horário deste aparelho'),card('Mamadas e alimentação','5 registros · desde o fim: 2 h 40 min'),card('Trocas de fralda','4 registros · última troca há 1 h'),card('Sono','3 registros · 4 h 20 min'),card('Extração','1 registro · 80 mL'),card('Tempo de bruços','2 registros · 18 min'),card('Anotações','2 registros'),action('Diário completo','journal')],True)
add('journal','Diário','care/care_screen.dart',[field('Período','Hoje'),chips(['Todos','Alimentação','Fralda','Sono'],'Todos'),item('Alimentação','09:20 · 15 min','record'),item('Fralda','10:00 · xixi e cocô','record'),item('Anotação','10:10 · Rotina','note_detail'),action('Carregar mais','journal'),action('Abrir plataforma','platform')],back='summary')
add('record','Detalhes do registro','care/care_screen.dart',[['title','Alimentação'],text('02/12/2026, 09:20 – 09:35'),text('Leite materno · ambos · último seio direito'),action('Editar na plataforma','platform'),action('Excluir registro','delete')],back='journal')
add('delete','Excluir registro','care/care_screen.dart',[text('Confirma a exclusão deste registro?'),action('Excluir','journal',True),action('Cancelar','record')],back='record')
add('platform','Abrir plataforma','../core/platform_browser.dart',[text('Abre o navegador no endereço configurado. O navegador pode pedir login próprio.'),action('Voltar ao Diário','journal')],back='journal')
add('events','Eventos','events/events_screen.dart',[chips(['Semana','Mês'],'Semana',['events','events_month']),text('‹ 30 nov – 6 dez 2026 ›'),chips(['Seg 30','Ter 1','Qua 2','Qui 3','Sex 4','Sáb 5','Dom 6'],'Qua 2'),item('Consulta de teste','Hoje, 15:00 · consultório','event_edit'),action('Novo evento','event_new',True),action('Lembretes','reminders')])
add('events_month','Calendário mensal','events/events_screen.dart',[text('‹ Dezembro 2026 ›'),text('SEG   TER   QUA   QUI   SEX   SÁB   DOM'),text('          1       2       3       4       5       6\n 7       8       9     10     11     12     13\n14     15     16     17     18     19     20\n21     22     23     24     25     26     27\n28     29     30     31'),item('Consulta de teste','2 de dezembro, 15:00','event_edit'),action('Novo evento','event_new',True)],back='events')
for id,title in [('event_new','Novo evento'),('event_edit','Editar evento')]:
 add(id,title,'events/events_screen.dart',[field('Título','Consulta de teste' if id=='event_edit' else ''),field('Início','02/12/2026, 15:00'),field('Fim (opcional)','02/12/2026, 16:00'),field('Local'),field('Notas'),action('Salvar evento','events',True)]+([action('Cancelar evento','event_cancel')] if id=='event_edit' else []),back='events')
add('event_cancel','Cancelar evento','events/events_screen.dart',[text('Cancelar Consulta de teste?'),action('Confirmar cancelamento','events',True),action('Voltar','event_edit')],back='event_edit')
add('notifications','Notificações','reminders/notification_inbox.dart',[chips(['Não lidas','Todas'],'Não lidas'),item('Contagem encerrada','Arroto · prazo concluído','countdown_history'),item('Dose prevista','Medicamento de teste · 14:00','medications'),action('Marcar todas como lidas','notifications'),action('Preferências','reminders')])
add('reminders','Lembretes','reminders/care_gap_settings_screen.dart',[card('Notificações neste aparelho','Permissão: ativada'),action('Oferecer permissão','notification_prompt'),item('Alarmes exatos','Configuração do sistema','system_settings'),text('Remédios no horário e eventos 15 minutos antes.'),text('Alterações na plataforma exigem sincronização.'),card('Intervalos do perfil','Alimentação: 3 h · fralda: meta de 8 trocas/dia'),action('Editar perfil','profile')])
add('notification_prompt','Ativar notificações','reminders/reminder_prompt.dart',[text('Receba avisos de remédios, eventos e contagens neste aparelho.'),action('Ativar','reminders',True),action('Agora não','home')])
add('system_settings','Configuração do Android','reminders/reminder_service.dart',[text('Esta ação abre as configurações de permissão ou alarmes exatos do sistema.'),action('Voltar ao app','reminders')])
add('settings','Configurações','care/care_screen.dart',[['title','Aparência'],chips(['Sistema','Claro','Escuro'],'Sistema'),item('Idioma','Português (Brasil)','language'),item('Intervalos e notificações','Preferências deste aparelho','reminders'),item('Créditos','Licenças e atribuições','credits'),text('https://babybuddy.example.org'),action('Sair da conta','login')])
add('language','Idioma','../l10n/language_select.dart',[field('Selecionar idioma','Português (Brasil)'),item('English','Inglês','settings'),item('Português (Brasil)','Selecionado','settings'),item('Español','Espanhol','settings'),text('O app oferece os idiomas do catálogo da plataforma.')],back='settings')
add('credits','Créditos','care/care_screen.dart',[['title','Baby Buddy'],text('Aplicativo Flutter · bibliotecas e recursos de terceiros'),text('Licenças completas: assets/credits/credits.txt no app.'),action('Fechar','settings')],back='settings')
add('menu','Mais','Proposta aprovada',[item('Criança','Editar perfil','profile'),item('Métricas','Medidas e evolução','metrics'),item('Intercorrências','Registrar situação','incident'),action('Fechar','home')])
for id,mode,n in [('profile','Meta diária',8),('profile7','Meta diária',7),('profile9','Meta diária',9),('profile_interval','Intervalo',None),('profile_off','Desativado',None)]:
 content=[['avatar'],field('Nome','Criança de teste'),field('Data de nascimento','02/08/2026'),field('Alimentação · intervalo','3 h 00 min'),['title','Fraldas'],chips(['Desativado','Intervalo','Meta diária'],mode,['profile_off','profile_interval','profile'])]
 if n:
  mins=round(1440/n);content += [['actions',[['−','profile7' if n==8 else 'profile'],[str(n)+' trocas/dia',id],['+','profile9' if n==8 else 'profile']]],text(('Aproximadamente ' if n==7 else '')+str(mins//60)+' h'+(' '+str(mins%60)+' min' if mins%60 else '')+' entre cada troca')]
 elif mode=='Intervalo':content +=[field('Intervalo entre trocas','2 h 00 min')]
 else:content +=[text('Indicador de intervalo desativado.')]
 content +=[action('Salvar alterações','saved',True)]
 add(id,'Criança','Proposta + core/child_interval_forms.py da plataforma',content,back='menu')
add('photo','Foto da criança','Proposta de perfil',[action('Escolher foto','profile'),action('Remover foto','profile'),action('Cancelar','profile')],back='profile')
measurements=[('weight','Peso','6,2 kg','kg'),('height','Altura','62 cm','cm'),('head','Perímetro cefálico','41 cm','cm'),('temperature','Temperatura','36,6 °C','°C'),('bmi','IMC','Sem registro','kg/m²')]
add('metrics','Métricas','health/metrics_panel.dart',[chips(['Cuidados','Métricas'],'Métricas',['summary','metrics'])]+[['metric',name,value,'metric_'+key,'metric_history'] for key,name,value,unit in measurements],True)
for key,name,value,unit in measurements:
 add('metric_'+key,name,'health/health_editor.dart',[field('Valor ('+unit+')'),field('Data e horário','02/12/2026, 10:24'),field('Notas (opcional)'),action('Salvar medição','metrics',True)],back='metrics')
add('metric_history','Evolução e histórico','health/health_history.dart',[chips(['7 dias','30 dias','90 dias'],'30 dias'),card('Peso','01 nov: 5,8 kg → 02 dez: 6,2 kg'),item('6,2 kg','02/12/2026, 09:00','metric_weight'),item('5,8 kg','01/11/2026, 09:00','metric_weight'),action('Nova medição','metric_weight',True)],back='metrics')
add('incident','Intercorrência','health/health_editor.dart',[chips(['Vômito em jato','Sangramento','Febre','Refluxo','Tosse forte'],'Refluxo'),['title','Intensidade (opcional)'],chips(['Leve','Moderada','Intensa']),field('Data e horário','02/12/2026, 10:24'),field('Observações (opcional)'),action('Salvar intercorrência','saved',True),action('Ver histórico','incident_history')])
add('incident_history','Histórico de intercorrências','health/health_history.dart',[item('Refluxo','02/12/2026 · leve','incident'),action('Registrar intercorrência','incident',True)],back='incident')
add('saved','Registro concluído','Estado visual compartilhado',[card('Registro salvo','Confirmação ilustrativa. Nenhum dado enviado à API.'),action('Voltar para Hoje','home',True)])
add('empty','Sem registros','Estado visual compartilhado',[card('Ainda não há registros','Os registros desta criança aparecerão aqui.'),action('Voltar','home')])
add('error','Falha na atualização','Estado visual compartilhado',[text('O conteúdo existente permanece disponível. Confira sua conexão.'),action('Tentar novamente','home',True),action('Voltar','home')])
add('loading','Carregando','Estado visual compartilhado',[card('Sincronizando','Buscando registros desta criança…'),action('Ver estado carregado','home')])
add('widgets','Widgets Android','home_widgets/home_widgets.dart',[card('Alimentação','Último registro há 2 h 40 min',[['Iniciar','feeding_active',True]]),card('Fralda','Última troca há 1 h',[['Xixi','saved'],['Cocô','diaper']]),card('Comida','Registro direto',[['Registrar','food',True]])])
# Keep direct care mechanics from the current app.
by_id={screen['id']:screen for screen in S}
diaper=[['title','Fralda'],chips(['Xixi','Cocô'],'Xixi'),['title','Cor'],chips(['Não informada','Preto','Marrom','Cinza','Verde','Laranja','Vermelho','Branco','Amarelo'],'Amarelo'),['title','Pomada para assadura'],chips(['Sim','Não'],'Não'),action('Notas da fralda','timer_notes'),action('Salvar fralda','saved',True)]
home=by_id['home']['content']
i=next(i for i,n in enumerate(home) if n[0]=='card' and n[1]=='Fralda')
home[i:i+1]=diaper
by_id['diaper']['content']=diaper
for key in ['sleep_active','tummy_active']:
 for n in by_id[key]['content']:
  if n[0]=='action' and n[1]=='Parar e concluir':n[2]='saved'
by_id['food']['content']=[chips(['Com ajuda','Sozinho'],'Com ajuda'),field('Buscar alimento'),chips(['Todos','Favoritos'],'Favoritos'),chips(['Banana','Maçã'],'Banana'),['title','Banana'],field('Quantidade','1'),field('Unidade','Porção'),text('Avaliação opcional'),chips(['1','2','3','4','5'],'4'),action('Adicionar outro alimento','food_search'),action('Novo alimento','food_new'),field('Notas'),action('Salvar refeição','saved',True)]
by_id['summary']['content'] += [['title','Diário'],item('Alimentação','09:20 · 15 min','record'),item('Fralda','10:00 · xixi e cocô','record'),action('Abrir plataforma','platform')]
for screen in S:
 source=screen['source']
 screen['classification']='proposta' if screen['id'] in ['menu','photo'] or screen['id'].startswith(('profile','metric','incident')) else ('estado' if 'Estado visual' in source else 'app')
 if not Path(source).exists():
  screen['source']=None if screen['classification']!='app' else source
for screen in S:
 if screen['id'] in ['system_settings','platform','photo','attachments','scanner']:
  screen['representation']='Interface visual; integração com recurso nativo não executada na galeria.'
Path('design/penpot-flutter/screens.json').write_text(json.dumps(S,ensure_ascii=False,indent=2)+'\n')
