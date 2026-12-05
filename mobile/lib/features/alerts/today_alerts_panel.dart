import '../events/events_store.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/care_icon.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../care/care_store.dart';
import '../care/api_care_store.dart';
import '../medications/dose_card.dart';
import '../milestones/milestone_store.dart';
import 'today_alerts_store.dart';

class TodayAlertsPanel extends StatefulWidget {
  const TodayAlertsPanel({super.key, required this.care, this.openCalendar});
  final VoidCallback? openCalendar;
  final CareStore care;
  @override
  State<TodayAlertsPanel> createState() => _TodayAlertsPanelState();
}

class _TodayAlertsPanelState extends State<TodayAlertsPanel>
    with WidgetsBindingObserver {
  TodayAlertsStore? alerts;
  MilestoneStore? milestones;
  Timer? timer;
  bool active = true;
  bool wasBusy = false;
  int dataRevision = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    wasBusy = widget.care.busy;
    widget.care.addListener(careChanged);
    final care = widget.care;
    if (care is ApiCareStore) {
      dataRevision = care.dataRevision;
      alerts = TodayAlertsStore(
        care.api,
        care.childId,
        clock: () => care.serverNow,
      )..addListener(changed);
      milestones = MilestoneStore(
        care.api,
        care.childId,
        clock: () => care.serverNow,
      )..addListener(changed);
      refresh();
    }
    timer = Timer.periodic(const Duration(seconds: 1), (tick) {
      if (!active) return;
      changed();
      if (tick.tick % 60 == 0 && !widget.care.busy) refresh();
    });
  }

  void changed() {
    if (mounted) setState(() {});
  }

  void careChanged() {
    final busy = widget.care.busy;
    if (busy) alerts?.invalidate();
    final care = widget.care;
    final nextRevision = care is ApiCareStore
        ? care.dataRevision
        : dataRevision;
    if ((wasBusy && !busy) || nextRevision != dataRevision) refresh();
    dataRevision = nextRevision;
    wasBusy = busy;
    changed();
  }

  Future<void> refresh() async {
    await Future.wait([
      if (alerts != null) alerts!.refresh(),
      if (milestones != null) milestones!.refresh(),
    ]);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (active) refresh();
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    widget.care.removeListener(careChanged);
    alerts?.dispose();
    milestones?.dispose();
    super.dispose();
  }

  Future<void> seenBefore(Milestone item) async {
    final store = milestones!;
    if (store.birthDate == null) return;
    final day = await showDatePicker(
      context: context,
      initialDate: calendarDay(store.clock()),
      firstDate: store.birthDate!,
      lastDate: calendarDay(store.clock()),
    );
    if (day != null && mounted) await store.mark(item, day);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final care = widget.care;
    final now = care.clock();
    final colors = Theme.of(context).colorScheme;
    final dates = DateFormat.yMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    final doses = (alerts?.doses ?? care.doses)
        .where((dose) => doseNeedsAttention(dose, care.childId, now))
        .toList();
    final pending =
        milestones?.pendingItems
            .where(
              (item) => !item.achieved && item.end.isBefore(calendarDay(now)),
            )
            .toList() ??
        <Milestone>[];
    final expired = [
      for (final kind in ['feeding', 'diaper'])
        if (intervalExpired(
          alerts?.latest[kind],
          alerts?.intervals['${kind}Minutes'] as num?,
          now,
        ))
          kind,
    ];
    final events = (alerts?.events ?? <CalendarEntry>[])
        .where((e) => eventNeedsAttention(e, now))
        .toList();
    final loading = alerts?.loading == true || milestones?.loading == true;
    final failure = alerts?.error ?? milestones?.error;
    Widget alertCard(Widget child, String key) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        key: ValueKey(key),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.error),
        ),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
    return Column(
      key: const Key('today-alerts'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.todayAlertsTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              onPressed: loading ? null : refresh,
              tooltip: l.refresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        for (final row in alerts?.diaperAlerts ?? <Map<String, dynamic>>[])
          alertCard(
            ListTile(
              leading: const CareIcon(CareKind.diaper, size: 28),
              title: Text(row['title'] as String),
              subtitle: Text(row['body'] as String),
            ),
            row['key'] as String,
          ),
        if (failure != null)
          Text(
            apiErrorMessage(failure, l),
            style: TextStyle(color: colors.error),
          ),
        if (!loading &&
            failure == null &&
            (alerts?.diaperAlerts.isEmpty ?? true) &&
            events.isEmpty &&
            doses.isEmpty &&
            pending.isEmpty &&
            expired.isEmpty)
          Text(l.todayAlertsEmpty),
        for (final event in events)
          alertCard(
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(event.title),
              subtitle: Text(
                '${dates.format(event.at)}${event.detail.isEmpty ? '' : '\n${event.detail}'}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: widget.openCalendar,
            ),
            'event-alert-${event.id}',
          ),
        for (final dose in doses)
          Padding(
            key: ValueKey('alert-dose-${dose.id}'),
            padding: const EdgeInsets.only(bottom: 12),
            child: DoseCard(dose: dose, store: care, alert: true),
          ),
        for (final kind in expired)
          alertCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CareIcon(
                      kind == 'feeding' ? CareKind.feeding : CareKind.diaper,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        kind == 'feeding'
                            ? l.todayFeedingOverdue
                            : l.todayDiaperOverdue,
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(color: colors.error),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l.todayLastCare(dates.format(alerts!.latest[kind]!))),
              ],
            ),
            'alert-$kind',
          ),
        for (final item in pending)
          alertCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.milestonesOverdue,
                  style: TextStyle(color: colors.error),
                ),
                Text(item.text, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  l.milestoneExpectedUntil(
                    DateFormat.yMd(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(item.end),
                  ),
                ),
                Wrap(
                  runSpacing: 8,
                  spacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed:
                          milestones!.canMark &&
                              !milestones!.saving &&
                              !milestones!.loading &&
                              milestones!.uncertainCode == null
                          ? () => milestones!.mark(item, now)
                          : null,
                      icon: const Icon(Icons.check),
                      label: Text(l.markMilestoneAchieved),
                    ),
                    OutlinedButton(
                      onPressed:
                          milestones!.canMark &&
                              !milestones!.saving &&
                              !milestones!.loading &&
                              milestones!.uncertainCode == null
                          ? () => seenBefore(item)
                          : null,
                      child: Text(l.milestoneSeenBefore),
                    ),
                  ],
                ),
              ],
            ),
            'alert-milestone-${item.code}',
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}
