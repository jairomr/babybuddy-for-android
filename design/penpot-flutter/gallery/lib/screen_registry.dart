import 'package:flutter/material.dart';
import 'generated/penpot/penpot.dart' as p;

typedef ScreenFactory =
    Widget Function(ValueChanged<p.PenpotPrototypeInteraction> onAction);

final screenFactories = <String, ScreenFactory>{
  'login': (onAction) => p.ScreenLogin(onPrototypeInteraction: onAction),
  'pairing': (onAction) => p.ScreenPairing(onPrototypeInteraction: onAction),
  'scanner': (onAction) => p.ScreenScanner(onPrototypeInteraction: onAction),
  'children': (onAction) => p.ScreenChildren(onPrototypeInteraction: onAction),
  'home': (onAction) => p.ScreenHome(onPrototypeInteraction: onAction),
  'feeding_active': (onAction) =>
      p.ScreenFeedingActive(onPrototypeInteraction: onAction),
  'sleep_active': (onAction) =>
      p.ScreenSleepActive(onPrototypeInteraction: onAction),
  'tummy_active': (onAction) =>
      p.ScreenTummyActive(onPrototypeInteraction: onAction),
  'pumping_active': (onAction) =>
      p.ScreenPumpingActive(onPrototypeInteraction: onAction),
  'timer_notes': (onAction) =>
      p.ScreenTimerNotes(onPrototypeInteraction: onAction),
  'feeding_editor': (onAction) =>
      p.ScreenFeedingEditor(onPrototypeInteraction: onAction),
  'formula': (onAction) => p.ScreenFormula(onPrototypeInteraction: onAction),
  'food': (onAction) => p.ScreenFood(onPrototypeInteraction: onAction),
  'food_search': (onAction) =>
      p.ScreenFoodSearch(onPrototypeInteraction: onAction),
  'food_portion': (onAction) =>
      p.ScreenFoodPortion(onPrototypeInteraction: onAction),
  'food_new': (onAction) => p.ScreenFoodNew(onPrototypeInteraction: onAction),
  'sleep_editor': (onAction) =>
      p.ScreenSleepEditor(onPrototypeInteraction: onAction),
  'tummy_editor': (onAction) =>
      p.ScreenTummyEditor(onPrototypeInteraction: onAction),
  'pumping_editor': (onAction) =>
      p.ScreenPumpingEditor(onPrototypeInteraction: onAction),
  'diaper': (onAction) => p.ScreenDiaper(onPrototypeInteraction: onAction),
  'note': (onAction) => p.ScreenNote(onPrototypeInteraction: onAction),
  'attachments': (onAction) =>
      p.ScreenAttachments(onPrototypeInteraction: onAction),
  'note_detail': (onAction) =>
      p.ScreenNoteDetail(onPrototypeInteraction: onAction),
  'bath': (onAction) => p.ScreenBath(onPrototypeInteraction: onAction),
  'medications': (onAction) =>
      p.ScreenMedications(onPrototypeInteraction: onAction),
  'medications_next': (onAction) =>
      p.ScreenMedicationsNext(onPrototypeInteraction: onAction),
  'medications_history': (onAction) =>
      p.ScreenMedicationsHistory(onPrototypeInteraction: onAction),
  'dose_confirm': (onAction) =>
      p.ScreenDoseConfirm(onPrototypeInteraction: onAction),
  'dose_time': (onAction) => p.ScreenDoseTime(onPrototypeInteraction: onAction),
  'dose_skip': (onAction) => p.ScreenDoseSkip(onPrototypeInteraction: onAction),
  'dose_done': (onAction) => p.ScreenDoseDone(onPrototypeInteraction: onAction),
  'milestones': (onAction) =>
      p.ScreenMilestones(onPrototypeInteraction: onAction),
  'milestones_done': (onAction) =>
      p.ScreenMilestonesDone(onPrototypeInteraction: onAction),
  'milestone_date': (onAction) =>
      p.ScreenMilestoneDate(onPrototypeInteraction: onAction),
  'activities': (onAction) =>
      p.ScreenActivities(onPrototypeInteraction: onAction),
  'activity_detail': (onAction) =>
      p.ScreenActivityDetail(onPrototypeInteraction: onAction),
  'activity_active': (onAction) =>
      p.ScreenActivityActive(onPrototypeInteraction: onAction),
  'activity_finish': (onAction) =>
      p.ScreenActivityFinish(onPrototypeInteraction: onAction),
  'activity_new': (onAction) =>
      p.ScreenActivityNew(onPrototypeInteraction: onAction),
  'activity_catalog': (onAction) =>
      p.ScreenActivityCatalog(onPrototypeInteraction: onAction),
  'category_new': (onAction) =>
      p.ScreenCategoryNew(onPrototypeInteraction: onAction),
  'area_new': (onAction) => p.ScreenAreaNew(onPrototypeInteraction: onAction),
  'countdowns': (onAction) =>
      p.ScreenCountdowns(onPrototypeInteraction: onAction),
  'countdown_presets': (onAction) =>
      p.ScreenCountdownPresets(onPrototypeInteraction: onAction),
  'countdown_edit': (onAction) =>
      p.ScreenCountdownEdit(onPrototypeInteraction: onAction),
  'countdown_history': (onAction) =>
      p.ScreenCountdownHistory(onPrototypeInteraction: onAction),
  'countdown_notes': (onAction) =>
      p.ScreenCountdownNotes(onPrototypeInteraction: onAction),
  'countdown_cancel': (onAction) =>
      p.ScreenCountdownCancel(onPrototypeInteraction: onAction),
  'summary': (onAction) => p.ScreenSummary(onPrototypeInteraction: onAction),
  'journal': (onAction) => p.ScreenJournal(onPrototypeInteraction: onAction),
  'record': (onAction) => p.ScreenRecord(onPrototypeInteraction: onAction),
  'delete': (onAction) => p.ScreenDelete(onPrototypeInteraction: onAction),
  'platform': (onAction) => p.ScreenPlatform(onPrototypeInteraction: onAction),
  'events': (onAction) => p.ScreenEvents(onPrototypeInteraction: onAction),
  'events_month': (onAction) =>
      p.ScreenEventsMonth(onPrototypeInteraction: onAction),
  'event_new': (onAction) => p.ScreenEventNew(onPrototypeInteraction: onAction),
  'event_edit': (onAction) =>
      p.ScreenEventEdit(onPrototypeInteraction: onAction),
  'event_cancel': (onAction) =>
      p.ScreenEventCancel(onPrototypeInteraction: onAction),
  'notifications': (onAction) =>
      p.ScreenNotifications(onPrototypeInteraction: onAction),
  'reminders': (onAction) =>
      p.ScreenReminders(onPrototypeInteraction: onAction),
  'notification_prompt': (onAction) =>
      p.ScreenNotificationPrompt(onPrototypeInteraction: onAction),
  'system_settings': (onAction) =>
      p.ScreenSystemSettings(onPrototypeInteraction: onAction),
  'settings': (onAction) => p.ScreenSettings(onPrototypeInteraction: onAction),
  'language': (onAction) => p.ScreenLanguage(onPrototypeInteraction: onAction),
  'credits': (onAction) => p.ScreenCredits(onPrototypeInteraction: onAction),
  'menu': (onAction) => p.ScreenMenu(onPrototypeInteraction: onAction),
  'profile': (onAction) => p.ScreenProfile(onPrototypeInteraction: onAction),
  'profile7': (onAction) => p.ScreenProfile7(onPrototypeInteraction: onAction),
  'profile9': (onAction) => p.ScreenProfile9(onPrototypeInteraction: onAction),
  'profile_interval': (onAction) =>
      p.ScreenProfileInterval(onPrototypeInteraction: onAction),
  'profile_off': (onAction) =>
      p.ScreenProfileOff(onPrototypeInteraction: onAction),
  'photo': (onAction) => p.ScreenPhoto(onPrototypeInteraction: onAction),
  'metrics': (onAction) => p.ScreenMetrics(onPrototypeInteraction: onAction),
  'metric_weight': (onAction) =>
      p.ScreenMetricWeight(onPrototypeInteraction: onAction),
  'metric_height': (onAction) =>
      p.ScreenMetricHeight(onPrototypeInteraction: onAction),
  'metric_head': (onAction) =>
      p.ScreenMetricHead(onPrototypeInteraction: onAction),
  'metric_temperature': (onAction) =>
      p.ScreenMetricTemperature(onPrototypeInteraction: onAction),
  'metric_bmi': (onAction) =>
      p.ScreenMetricBmi(onPrototypeInteraction: onAction),
  'metric_history': (onAction) =>
      p.ScreenMetricHistory(onPrototypeInteraction: onAction),
  'incident': (onAction) => p.ScreenIncident(onPrototypeInteraction: onAction),
  'incident_history': (onAction) =>
      p.ScreenIncidentHistory(onPrototypeInteraction: onAction),
  'saved': (onAction) => p.ScreenSaved(onPrototypeInteraction: onAction),
  'empty': (onAction) => p.ScreenEmpty(onPrototypeInteraction: onAction),
  'error': (onAction) => p.ScreenError(onPrototypeInteraction: onAction),
  'loading': (onAction) => p.ScreenLoading(onPrototypeInteraction: onAction),
  'widgets': (onAction) => p.ScreenWidgets(onPrototypeInteraction: onAction),
};

const screenTitles = <String, String>{
  "login": "Conectar",
  "pairing": "Conectar com token",
  "scanner": "Ler QR code",
  "children": "Selecionar criança",
  "home": "Hoje",
  "feeding_active": "Alimentação em andamento",
  "sleep_active": "Sono em andamento",
  "tummy_active": "Tempo de bruços em andamento",
  "pumping_active": "Extração em andamento",
  "timer_notes": "Notas do cronômetro",
  "feeding_editor": "Concluir alimentação",
  "formula": "Concluir mamadeira",
  "food": "Comida",
  "food_search": "Escolher alimento",
  "food_portion": "Porção e avaliação",
  "food_new": "Novo alimento",
  "sleep_editor": "Concluir sono",
  "tummy_editor": "Concluir tempo de bruços",
  "pumping_editor": "Concluir extração",
  "diaper": "Fralda",
  "note": "Anotação",
  "attachments": "Anexos",
  "note_detail": "Detalhes da anotação",
  "bath": "Banho",
  "medications": "Remédios",
  "medications_next": "Próximas doses",
  "medications_history": "Histórico de doses",
  "dose_confirm": "Confirmar administração",
  "dose_time": "Já dei antes",
  "dose_skip": "Pular dose",
  "dose_done": "Dose confirmada",
  "milestones": "Marcos",
  "milestones_done": "Marcos atingidos",
  "milestone_date": "Visto antes",
  "activities": "Atividades",
  "activity_detail": "Detalhes da atividade",
  "activity_active": "Atividade em andamento",
  "activity_finish": "Concluir atividade",
  "activity_new": "Nova atividade",
  "activity_catalog": "Categorias e áreas",
  "category_new": "Nova categoria",
  "area_new": "Nova área",
  "countdowns": "Contagens",
  "countdown_presets": "Cadastros de contagens",
  "countdown_edit": "Cadastro de contagem",
  "countdown_history": "Histórico de contagens",
  "countdown_notes": "Notas da contagem",
  "countdown_cancel": "Cancelar contagem",
  "summary": "Resumo",
  "journal": "Diário",
  "record": "Detalhes do registro",
  "delete": "Excluir registro",
  "platform": "Abrir plataforma",
  "events": "Eventos",
  "events_month": "Calendário mensal",
  "event_new": "Novo evento",
  "event_edit": "Editar evento",
  "event_cancel": "Cancelar evento",
  "notifications": "Notificações",
  "reminders": "Lembretes",
  "notification_prompt": "Ativar notificações",
  "system_settings": "Configuração do Android",
  "settings": "Configurações",
  "language": "Idioma",
  "credits": "Créditos",
  "menu": "Mais",
  "profile": "Criança",
  "profile7": "Criança",
  "profile9": "Criança",
  "profile_interval": "Criança",
  "profile_off": "Criança",
  "photo": "Foto da criança",
  "metrics": "Métricas",
  "metric_weight": "Peso",
  "metric_height": "Altura",
  "metric_head": "Perímetro cefálico",
  "metric_temperature": "Temperatura",
  "metric_bmi": "IMC",
  "metric_history": "Evolução e histórico",
  "incident": "Intercorrência",
  "incident_history": "Histórico de intercorrências",
  "saved": "Registro concluído",
  "empty": "Sem registros",
  "error": "Falha na atualização",
  "loading": "Carregando",
  "widgets": "Widgets Android",
};

const destinationRoutes = <p.PenpotDestination, String>{
  p.PenpotDestination.babyBuddyScreensScreenLogin: 'login',
  p.PenpotDestination.babyBuddyScreensScreenPairing: 'pairing',
  p.PenpotDestination.babyBuddyScreensScreenScanner: 'scanner',
  p.PenpotDestination.babyBuddyScreensScreenChildren: 'children',
  p.PenpotDestination.babyBuddyScreensScreenHome: 'home',
  p.PenpotDestination.babyBuddyScreensScreenFeedingActive: 'feeding_active',
  p.PenpotDestination.babyBuddyScreensScreenSleepActive: 'sleep_active',
  p.PenpotDestination.babyBuddyScreensScreenTummyActive: 'tummy_active',
  p.PenpotDestination.babyBuddyScreensScreenPumpingActive: 'pumping_active',
  p.PenpotDestination.babyBuddyScreensScreenTimerNotes: 'timer_notes',
  p.PenpotDestination.babyBuddyScreensScreenFeedingEditor: 'feeding_editor',
  p.PenpotDestination.babyBuddyScreensScreenFormula: 'formula',
  p.PenpotDestination.babyBuddyScreensScreenFood: 'food',
  p.PenpotDestination.babyBuddyScreensScreenFoodSearch: 'food_search',
  p.PenpotDestination.babyBuddyScreensScreenFoodPortion: 'food_portion',
  p.PenpotDestination.babyBuddyScreensScreenFoodNew: 'food_new',
  p.PenpotDestination.babyBuddyScreensScreenSleepEditor: 'sleep_editor',
  p.PenpotDestination.babyBuddyScreensScreenTummyEditor: 'tummy_editor',
  p.PenpotDestination.babyBuddyScreensScreenPumpingEditor: 'pumping_editor',
  p.PenpotDestination.babyBuddyScreensScreenDiaper: 'diaper',
  p.PenpotDestination.babyBuddyScreensScreenNote: 'note',
  p.PenpotDestination.babyBuddyScreensScreenAttachments: 'attachments',
  p.PenpotDestination.babyBuddyScreensScreenNoteDetail: 'note_detail',
  p.PenpotDestination.babyBuddyScreensScreenBath: 'bath',
  p.PenpotDestination.babyBuddyScreensScreenMedications: 'medications',
  p.PenpotDestination.babyBuddyScreensScreenMedicationsNext: 'medications_next',
  p.PenpotDestination.babyBuddyScreensScreenMedicationsHistory:
      'medications_history',
  p.PenpotDestination.babyBuddyScreensScreenDoseConfirm: 'dose_confirm',
  p.PenpotDestination.babyBuddyScreensScreenDoseTime: 'dose_time',
  p.PenpotDestination.babyBuddyScreensScreenDoseSkip: 'dose_skip',
  p.PenpotDestination.babyBuddyScreensScreenDoseDone: 'dose_done',
  p.PenpotDestination.babyBuddyScreensScreenMilestones: 'milestones',
  p.PenpotDestination.babyBuddyScreensScreenMilestonesDone: 'milestones_done',
  p.PenpotDestination.babyBuddyScreensScreenMilestoneDate: 'milestone_date',
  p.PenpotDestination.babyBuddyScreensScreenActivities: 'activities',
  p.PenpotDestination.babyBuddyScreensScreenActivityDetail: 'activity_detail',
  p.PenpotDestination.babyBuddyScreensScreenActivityActive: 'activity_active',
  p.PenpotDestination.babyBuddyScreensScreenActivityFinish: 'activity_finish',
  p.PenpotDestination.babyBuddyScreensScreenActivityNew: 'activity_new',
  p.PenpotDestination.babyBuddyScreensScreenActivityCatalog: 'activity_catalog',
  p.PenpotDestination.babyBuddyScreensScreenCategoryNew: 'category_new',
  p.PenpotDestination.babyBuddyScreensScreenAreaNew: 'area_new',
  p.PenpotDestination.babyBuddyScreensScreenCountdowns: 'countdowns',
  p.PenpotDestination.babyBuddyScreensScreenCountdownPresets:
      'countdown_presets',
  p.PenpotDestination.babyBuddyScreensScreenCountdownEdit: 'countdown_edit',
  p.PenpotDestination.babyBuddyScreensScreenCountdownHistory:
      'countdown_history',
  p.PenpotDestination.babyBuddyScreensScreenCountdownNotes: 'countdown_notes',
  p.PenpotDestination.babyBuddyScreensScreenCountdownCancel: 'countdown_cancel',
  p.PenpotDestination.babyBuddyScreensScreenSummary: 'summary',
  p.PenpotDestination.babyBuddyScreensScreenJournal: 'journal',
  p.PenpotDestination.babyBuddyScreensScreenRecord: 'record',
  p.PenpotDestination.babyBuddyScreensScreenDelete: 'delete',
  p.PenpotDestination.babyBuddyScreensScreenPlatform: 'platform',
  p.PenpotDestination.babyBuddyScreensScreenEvents: 'events',
  p.PenpotDestination.babyBuddyScreensScreenEventsMonth: 'events_month',
  p.PenpotDestination.babyBuddyScreensScreenEventNew: 'event_new',
  p.PenpotDestination.babyBuddyScreensScreenEventEdit: 'event_edit',
  p.PenpotDestination.babyBuddyScreensScreenEventCancel: 'event_cancel',
  p.PenpotDestination.babyBuddyScreensScreenNotifications: 'notifications',
  p.PenpotDestination.babyBuddyScreensScreenReminders: 'reminders',
  p.PenpotDestination.babyBuddyScreensScreenNotificationPrompt:
      'notification_prompt',
  p.PenpotDestination.babyBuddyScreensScreenSystemSettings: 'system_settings',
  p.PenpotDestination.babyBuddyScreensScreenSettings: 'settings',
  p.PenpotDestination.babyBuddyScreensScreenLanguage: 'language',
  p.PenpotDestination.babyBuddyScreensScreenCredits: 'credits',
  p.PenpotDestination.babyBuddyScreensScreenMenu: 'menu',
  p.PenpotDestination.babyBuddyScreensScreenProfile: 'profile',
  p.PenpotDestination.babyBuddyScreensScreenProfile7: 'profile7',
  p.PenpotDestination.babyBuddyScreensScreenProfile9: 'profile9',
  p.PenpotDestination.babyBuddyScreensScreenProfileInterval: 'profile_interval',
  p.PenpotDestination.babyBuddyScreensScreenProfileOff: 'profile_off',
  p.PenpotDestination.babyBuddyScreensScreenPhoto: 'photo',
  p.PenpotDestination.babyBuddyScreensScreenMetrics: 'metrics',
  p.PenpotDestination.babyBuddyScreensScreenMetricWeight: 'metric_weight',
  p.PenpotDestination.babyBuddyScreensScreenMetricHeight: 'metric_height',
  p.PenpotDestination.babyBuddyScreensScreenMetricHead: 'metric_head',
  p.PenpotDestination.babyBuddyScreensScreenMetricTemperature:
      'metric_temperature',
  p.PenpotDestination.babyBuddyScreensScreenMetricBmi: 'metric_bmi',
  p.PenpotDestination.babyBuddyScreensScreenMetricHistory: 'metric_history',
  p.PenpotDestination.babyBuddyScreensScreenIncident: 'incident',
  p.PenpotDestination.babyBuddyScreensScreenIncidentHistory: 'incident_history',
  p.PenpotDestination.babyBuddyScreensScreenSaved: 'saved',
  p.PenpotDestination.babyBuddyScreensScreenEmpty: 'empty',
  p.PenpotDestination.babyBuddyScreensScreenError: 'error',
  p.PenpotDestination.babyBuddyScreensScreenLoading: 'loading',
  p.PenpotDestination.babyBuddyScreensScreenWidgets: 'widgets',
};
