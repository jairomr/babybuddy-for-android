import 'package:flutter/material.dart';
import '../components/screen_activities.dart';
import '../components/screen_activity_active.dart';
import '../components/screen_activity_catalog.dart';
import '../components/screen_activity_detail.dart';
import '../components/screen_activity_finish.dart';
import '../components/screen_activity_new.dart';
import '../components/screen_area_new.dart';
import '../components/screen_attachments.dart';
import '../components/screen_bath.dart';
import '../components/screen_category_new.dart';
import '../components/screen_children.dart';
import '../components/screen_countdown_cancel.dart';
import '../components/screen_countdown_edit.dart';
import '../components/screen_countdown_history.dart';
import '../components/screen_countdown_notes.dart';
import '../components/screen_countdown_presets.dart';
import '../components/screen_countdowns.dart';
import '../components/screen_credits.dart';
import '../components/screen_delete.dart';
import '../components/screen_diaper.dart';
import '../components/screen_dose_confirm.dart';
import '../components/screen_dose_done.dart';
import '../components/screen_dose_skip.dart';
import '../components/screen_dose_time.dart';
import '../components/screen_empty.dart';
import '../components/screen_error.dart';
import '../components/screen_event_cancel.dart';
import '../components/screen_event_edit.dart';
import '../components/screen_event_new.dart';
import '../components/screen_events.dart';
import '../components/screen_events_month.dart';
import '../components/screen_feeding_active.dart';
import '../components/screen_feeding_editor.dart';
import '../components/screen_food.dart';
import '../components/screen_food_new.dart';
import '../components/screen_food_portion.dart';
import '../components/screen_food_search.dart';
import '../components/screen_formula.dart';
import '../components/screen_home.dart';
import '../components/screen_incident.dart';
import '../components/screen_incident_history.dart';
import '../components/screen_journal.dart';
import '../components/screen_language.dart';
import '../components/screen_loading.dart';
import '../components/screen_login.dart';
import '../components/screen_medications.dart';
import '../components/screen_medications_history.dart';
import '../components/screen_medications_next.dart';
import '../components/screen_menu.dart';
import '../components/screen_metric_bmi.dart';
import '../components/screen_metric_head.dart';
import '../components/screen_metric_height.dart';
import '../components/screen_metric_history.dart';
import '../components/screen_metric_temperature.dart';
import '../components/screen_metric_weight.dart';
import '../components/screen_metrics.dart';
import '../components/screen_milestone_date.dart';
import '../components/screen_milestones.dart';
import '../components/screen_milestones_done.dart';
import '../components/screen_note.dart';
import '../components/screen_note_detail.dart';
import '../components/screen_notification_prompt.dart';
import '../components/screen_notifications.dart';
import '../components/screen_pairing.dart';
import '../components/screen_photo.dart';
import '../components/screen_platform.dart';
import '../components/screen_profile.dart';
import '../components/screen_profile7.dart';
import '../components/screen_profile9.dart';
import '../components/screen_profile_interval.dart';
import '../components/screen_profile_off.dart';
import '../components/screen_pumping_active.dart';
import '../components/screen_pumping_editor.dart';
import '../components/screen_record.dart';
import '../components/screen_reminders.dart';
import '../components/screen_saved.dart';
import '../components/screen_scanner.dart';
import '../components/screen_settings.dart';
import '../components/screen_sleep_active.dart';
import '../components/screen_sleep_editor.dart';
import '../components/screen_summary.dart';
import '../components/screen_system_settings.dart';
import '../components/screen_timer_notes.dart';
import '../components/screen_tummy_active.dart';
import '../components/screen_tummy_editor.dart';
import '../components/screen_widgets.dart';

// Generated design composition. This is an implementation reference; application behavior remains developer-owned.
class SelectionDesign extends StatelessWidget {
  const SelectionDesign({super.key});

  @override
  Widget build(BuildContext context) {
    // selection
    return SizedBox(
      width: 3490,
      height: 14478,
      child: Stack(
        children: [
          // BabyBuddy / Screens / ScreenLogin
          const Positioned(left: 0, top: 0, child: ScreenLogin()),
          // BabyBuddy / Screens / ScreenPairing
          const Positioned(left: 510, top: 0, child: ScreenPairing()),
          // BabyBuddy / Screens / ScreenScanner
          const Positioned(left: 1020, top: 0, child: ScreenScanner()),
          // BabyBuddy / Screens / ScreenChildren
          const Positioned(left: 1530, top: 0, child: ScreenChildren()),
          // BabyBuddy / Screens / ScreenHome
          const Positioned(left: 2040, top: 0, child: ScreenHome()),
          // BabyBuddy / Screens / ScreenFeedingActive
          const Positioned(left: 2550, top: 0, child: ScreenFeedingActive()),
          // BabyBuddy / Screens / ScreenSleepActive
          const Positioned(left: 3060, top: 0, child: ScreenSleepActive()),
          // BabyBuddy / Screens / ScreenTummyActive
          const Positioned(left: 0, top: 2425, child: ScreenTummyActive()),
          // BabyBuddy / Screens / ScreenPumpingActive
          const Positioned(left: 510, top: 2425, child: ScreenPumpingActive()),
          // BabyBuddy / Screens / ScreenTimerNotes
          const Positioned(left: 1020, top: 2425, child: ScreenTimerNotes()),
          // BabyBuddy / Screens / ScreenFeedingEditor
          const Positioned(left: 1530, top: 2425, child: ScreenFeedingEditor()),
          // BabyBuddy / Screens / ScreenFormula
          const Positioned(left: 2040, top: 2425, child: ScreenFormula()),
          // BabyBuddy / Screens / ScreenFood
          const Positioned(left: 2550, top: 2425, child: ScreenFood()),
          // BabyBuddy / Screens / ScreenFoodSearch
          const Positioned(left: 3060, top: 2425, child: ScreenFoodSearch()),
          // BabyBuddy / Screens / ScreenFoodPortion
          const Positioned(left: 0, top: 3654, child: ScreenFoodPortion()),
          // BabyBuddy / Screens / ScreenFoodNew
          const Positioned(left: 510, top: 3654, child: ScreenFoodNew()),
          // BabyBuddy / Screens / ScreenSleepEditor
          const Positioned(left: 1020, top: 3654, child: ScreenSleepEditor()),
          // BabyBuddy / Screens / ScreenTummyEditor
          const Positioned(left: 1530, top: 3654, child: ScreenTummyEditor()),
          // BabyBuddy / Screens / ScreenPumpingEditor
          const Positioned(left: 2040, top: 3654, child: ScreenPumpingEditor()),
          // BabyBuddy / Screens / ScreenDiaper
          const Positioned(left: 2550, top: 3654, child: ScreenDiaper()),
          // BabyBuddy / Screens / ScreenNote
          const Positioned(left: 3060, top: 3654, child: ScreenNote()),
          // BabyBuddy / Screens / ScreenAttachments
          const Positioned(left: 0, top: 4469, child: ScreenAttachments()),
          // BabyBuddy / Screens / ScreenNoteDetail
          const Positioned(left: 510, top: 4469, child: ScreenNoteDetail()),
          // BabyBuddy / Screens / ScreenBath
          const Positioned(left: 1020, top: 4469, child: ScreenBath()),
          // BabyBuddy / Screens / ScreenMedications
          const Positioned(left: 1530, top: 4469, child: ScreenMedications()),
          // BabyBuddy / Screens / ScreenMedicationsNext
          const Positioned(
            left: 2040,
            top: 4469,
            child: ScreenMedicationsNext(),
          ),
          // BabyBuddy / Screens / ScreenMedicationsHistory
          const Positioned(
            left: 2550,
            top: 4469,
            child: ScreenMedicationsHistory(),
          ),
          // BabyBuddy / Screens / ScreenDoseConfirm
          const Positioned(left: 3060, top: 4469, child: ScreenDoseConfirm()),
          // BabyBuddy / Screens / ScreenDoseTime
          const Positioned(left: 0, top: 5305, child: ScreenDoseTime()),
          // BabyBuddy / Screens / ScreenDoseSkip
          const Positioned(left: 510, top: 5305, child: ScreenDoseSkip()),
          // BabyBuddy / Screens / ScreenDoseDone
          const Positioned(left: 1020, top: 5305, child: ScreenDoseDone()),
          // BabyBuddy / Screens / ScreenMilestones
          const Positioned(left: 1530, top: 5305, child: ScreenMilestones()),
          // BabyBuddy / Screens / ScreenMilestonesDone
          const Positioned(
            left: 2040,
            top: 5305,
            child: ScreenMilestonesDone(),
          ),
          // BabyBuddy / Screens / ScreenMilestoneDate
          const Positioned(left: 2550, top: 5305, child: ScreenMilestoneDate()),
          // BabyBuddy / Screens / ScreenActivities
          const Positioned(left: 3060, top: 5305, child: ScreenActivities()),
          // BabyBuddy / Screens / ScreenActivityDetail
          const Positioned(left: 0, top: 6342, child: ScreenActivityDetail()),
          // BabyBuddy / Screens / ScreenActivityActive
          const Positioned(left: 510, top: 6342, child: ScreenActivityActive()),
          // BabyBuddy / Screens / ScreenActivityFinish
          const Positioned(
            left: 1020,
            top: 6342,
            child: ScreenActivityFinish(),
          ),
          // BabyBuddy / Screens / ScreenActivityNew
          const Positioned(left: 1530, top: 6342, child: ScreenActivityNew()),
          // BabyBuddy / Screens / ScreenActivityCatalog
          const Positioned(
            left: 2040,
            top: 6342,
            child: ScreenActivityCatalog(),
          ),
          // BabyBuddy / Screens / ScreenCategoryNew
          const Positioned(left: 2550, top: 6342, child: ScreenCategoryNew()),
          // BabyBuddy / Screens / ScreenAreaNew
          const Positioned(left: 3060, top: 6342, child: ScreenAreaNew()),
          // BabyBuddy / Screens / ScreenCountdowns
          const Positioned(left: 0, top: 6985, child: ScreenCountdowns()),
          // BabyBuddy / Screens / ScreenCountdownPresets
          const Positioned(
            left: 510,
            top: 6985,
            child: ScreenCountdownPresets(),
          ),
          // BabyBuddy / Screens / ScreenCountdownEdit
          const Positioned(left: 1020, top: 6985, child: ScreenCountdownEdit()),
          // BabyBuddy / Screens / ScreenCountdownHistory
          const Positioned(
            left: 1530,
            top: 6985,
            child: ScreenCountdownHistory(),
          ),
          // BabyBuddy / Screens / ScreenCountdownNotes
          const Positioned(
            left: 2040,
            top: 6985,
            child: ScreenCountdownNotes(),
          ),
          // BabyBuddy / Screens / ScreenCountdownCancel
          const Positioned(
            left: 2550,
            top: 6985,
            child: ScreenCountdownCancel(),
          ),
          // BabyBuddy / Screens / ScreenSummary
          const Positioned(left: 3060, top: 6985, child: ScreenSummary()),
          // BabyBuddy / Screens / ScreenJournal
          const Positioned(left: 0, top: 8594, child: ScreenJournal()),
          // BabyBuddy / Screens / ScreenRecord
          const Positioned(left: 510, top: 8594, child: ScreenRecord()),
          // BabyBuddy / Screens / ScreenDelete
          const Positioned(left: 1020, top: 8594, child: ScreenDelete()),
          // BabyBuddy / Screens / ScreenPlatform
          const Positioned(left: 1530, top: 8594, child: ScreenPlatform()),
          // BabyBuddy / Screens / ScreenEvents
          const Positioned(left: 2040, top: 8594, child: ScreenEvents()),
          // BabyBuddy / Screens / ScreenEventsMonth
          const Positioned(left: 2550, top: 8594, child: ScreenEventsMonth()),
          // BabyBuddy / Screens / ScreenEventNew
          const Positioned(left: 3060, top: 8594, child: ScreenEventNew()),
          // BabyBuddy / Screens / ScreenEventEdit
          const Positioned(left: 0, top: 9443, child: ScreenEventEdit()),
          // BabyBuddy / Screens / ScreenEventCancel
          const Positioned(left: 510, top: 9443, child: ScreenEventCancel()),
          // BabyBuddy / Screens / ScreenNotifications
          const Positioned(left: 1020, top: 9443, child: ScreenNotifications()),
          // BabyBuddy / Screens / ScreenReminders
          const Positioned(left: 1530, top: 9443, child: ScreenReminders()),
          // BabyBuddy / Screens / ScreenNotificationPrompt
          const Positioned(
            left: 2040,
            top: 9443,
            child: ScreenNotificationPrompt(),
          ),
          // BabyBuddy / Screens / ScreenSystemSettings
          const Positioned(
            left: 2550,
            top: 9443,
            child: ScreenSystemSettings(),
          ),
          // BabyBuddy / Screens / ScreenSettings
          const Positioned(left: 3060, top: 9443, child: ScreenSettings()),
          // BabyBuddy / Screens / ScreenLanguage
          const Positioned(left: 0, top: 10318, child: ScreenLanguage()),
          // BabyBuddy / Screens / ScreenCredits
          const Positioned(left: 510, top: 10318, child: ScreenCredits()),
          // BabyBuddy / Screens / ScreenMenu
          const Positioned(left: 1020, top: 10318, child: ScreenMenu()),
          // BabyBuddy / Screens / ScreenProfile
          const Positioned(left: 1530, top: 10318, child: ScreenProfile()),
          // BabyBuddy / Screens / ScreenProfile7
          const Positioned(left: 2040, top: 10318, child: ScreenProfile7()),
          // BabyBuddy / Screens / ScreenProfile9
          const Positioned(left: 2550, top: 10318, child: ScreenProfile9()),
          // BabyBuddy / Screens / ScreenProfileInterval
          const Positioned(
            left: 3060,
            top: 10318,
            child: ScreenProfileInterval(),
          ),
          // BabyBuddy / Screens / ScreenProfileOff
          const Positioned(left: 0, top: 11305, child: ScreenProfileOff()),
          // BabyBuddy / Screens / ScreenPhoto
          const Positioned(left: 510, top: 11305, child: ScreenPhoto()),
          // BabyBuddy / Screens / ScreenMetrics
          const Positioned(left: 1020, top: 11305, child: ScreenMetrics()),
          // BabyBuddy / Screens / ScreenMetricWeight
          const Positioned(left: 1530, top: 11305, child: ScreenMetricWeight()),
          // BabyBuddy / Screens / ScreenMetricHeight
          const Positioned(left: 2040, top: 11305, child: ScreenMetricHeight()),
          // BabyBuddy / Screens / ScreenMetricHead
          const Positioned(left: 2550, top: 11305, child: ScreenMetricHead()),
          // BabyBuddy / Screens / ScreenMetricTemperature
          const Positioned(
            left: 3060,
            top: 11305,
            child: ScreenMetricTemperature(),
          ),
          // BabyBuddy / Screens / ScreenMetricBmi
          const Positioned(left: 0, top: 13007, child: ScreenMetricBmi()),
          // BabyBuddy / Screens / ScreenMetricHistory
          const Positioned(left: 510, top: 13007, child: ScreenMetricHistory()),
          // BabyBuddy / Screens / ScreenIncident
          const Positioned(left: 1020, top: 13007, child: ScreenIncident()),
          // BabyBuddy / Screens / ScreenIncidentHistory
          const Positioned(
            left: 1530,
            top: 13007,
            child: ScreenIncidentHistory(),
          ),
          // BabyBuddy / Screens / ScreenSaved
          const Positioned(left: 2040, top: 13007, child: ScreenSaved()),
          // BabyBuddy / Screens / ScreenEmpty
          const Positioned(left: 2550, top: 13007, child: ScreenEmpty()),
          // BabyBuddy / Screens / ScreenError
          const Positioned(left: 3060, top: 13007, child: ScreenError()),
          // BabyBuddy / Screens / ScreenLoading
          const Positioned(left: 0, top: 13812, child: ScreenLoading()),
          // BabyBuddy / Screens / ScreenWidgets
          const Positioned(left: 510, top: 13812, child: ScreenWidgets()),
        ],
      ),
    );
  }
}
