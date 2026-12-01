import '../../core/adaptive_layout.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/care_icon.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../care/api_care_store.dart';
import '../care/care_store.dart';
import 'summary_store.dart';
import 'summary_interval.dart';
import '../reminders/care_gap_settings_screen.dart';

const summaryCareKinds = {
  'feedings': CareKind.feeding,
  'changes': CareKind.diaper,
  'sleep': CareKind.sleep,
  'pumping': CareKind.pumping,
  'tummy-times': CareKind.tummyTime,
  'notes': CareKind.note,
};

String summaryDuration(Duration value, AppLocalizations l) {
  final minutes = value.inMinutes.clamp(0, 99999999);
  if (minutes < 60) return l.summaryMinutes(minutes);
  if (minutes < 1440) return l.summaryHours(minutes ~/ 60, minutes % 60);
  return l.summaryDays(minutes ~/ 1440, minutes ~/ 60 % 24);
}

class SummaryPanel extends StatefulWidget {
  const SummaryPanel({super.key, required this.care, this.onLoaded});
  final VoidCallback? onLoaded;
  final CareStore care;
  @override
  State<SummaryPanel> createState() => _SummaryPanelState();
}

class _SummaryPanelState extends State<SummaryPanel>
    with WidgetsBindingObserver {
  SummaryStore? remote;
  Map<String, dynamic> intervals = {};
  Timer? ticker;
  bool visible = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final care = widget.care;
    if (care is ApiCareStore) {
      remote = SummaryStore(care.api, care.childId, clock: care.clock)
        ..addListener(changed);
      remote!.reload();
    }
    loadIntervals();
    ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!visible || !mounted) return;
      setState(() {});
      if (timer.tick % 60 == 0 ||
          (remote?.requestedDay != null &&
              summaryDay(remote!.now) != remote!.requestedDay)) {
        remote?.reload();
      }
    });
  }

  Future<void> loadIntervals() async {
    final care = widget.care;
    if (care is! ApiCareStore) return;
    try {
      final values = await care.reminders.gaps.read();
      if (mounted) {
        setState(
          () => intervals = Map<String, dynamic>.from(
            values[care.childId] as Map? ?? {},
          ),
        );
      }
    } catch (_) {
      // Keep the last known thresholds if local storage is temporarily unavailable.
    }
  }

  void changed() {
    if (mounted) {
      setState(() {});
      loadIntervals();
      if (remote?.loading == false) widget.onLoaded?.call();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    visible = state == AppLifecycleState.resumed;
    if (visible) {
      remote?.reload();
      loadIntervals();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ticker?.cancel();
    remote?.removeListener(changed);
    remote?.dispose();
    super.dispose();
  }

  SummarySnapshot demo(DateTime now) {
    final entries = widget.care.entries
        .where((e) => e.childId == widget.care.childId)
        .toList();
    final latest = <String, DateTime?>{};
    final rows = <Map<String, dynamic>>[];
    for (final entry in entries) {
      final kind = resourceKinds[entry.kind]!;
      final at = entry.startedAt ?? entry.time;
      final lastTime = entry.kind == CareKind.feeding ? entry.time : at;
      if (!lastTime.isAfter(now) &&
          (latest[kind] == null || lastTime.isAfter(latest[kind]!))) {
        latest[kind] = lastTime;
      }
      rows.add({
        'id': rows.length.toString(),
        'kind': kind,
        'start_at': at.toIso8601String(),
        'end_at': entry.time.toIso8601String(),
        'point': entry.startedAt == null,
        'ongoing': false,
      });
    }
    return SummarySnapshot(
      day: summaryDay(now),
      activities: rows,
      latest: latest,
      allowed: summaryKinds.toSet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = remote?.now ?? widget.care.clock();
    final data = remote?.data ?? (widget.care.isDemo ? demo(now) : null);
    final names = {
      'feedings': l.summaryFeedings,
      'changes': l.summaryDiapers,
      'sleep': l.sleep,
      'pumping': l.pumping,
      'tummy-times': l.tummyTime,
      'notes': l.summaryNotes,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.summaryTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            if (widget.care is ApiCareStore)
              IconButton(
                tooltip: l.gapTitle,
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () async {
                  final care = widget.care as ApiCareStore;
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => CareGapSettingsScreen(
                        service: care.reminders,
                        childId: care.childId,
                        childName:
                            care.childNames[care.childId] ?? care.childId,
                      ),
                    ),
                  );
                  if (mounted) await loadIntervals();
                },
              ),
            if (remote != null)
              IconButton(
                tooltip: l.refresh,
                onPressed: remote!.loading ? null : remote!.reload,
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
        Text(
          DateFormat.yMMMMd(locale).format(data?.day ?? now),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(l.summaryDayHint, style: Theme.of(context).textTheme.bodySmall),
        if (remote?.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              apiErrorMessage(remote!.error!, l),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (data == null && remote?.loading == true)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (data != null) ...[
          if (data.allowed.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l.summaryNoAccess),
            ),
          const SizedBox(height: 16),
          AdaptiveCards(
            children: [
              for (final kind in summaryKinds.where(data.allowed.contains))
                _SummaryCard(
                  kind: kind,
                  title: names[kind]!,
                  metric: data.metric(kind, now),
                  now: now,
                  intervalMinutes: switch (kind) {
                    'feedings' => intervals['feedingMinutes'] as num?,
                    'changes' => intervals['diaperMinutes'] as num?,
                    _ => null,
                  },
                  active: widget.care.isDemo
                      ? widget.care.startedAt(summaryCareKinds[kind]!) != null
                      : data.activities.any(
                          (row) =>
                              row['kind'] == 'timers' &&
                              row['ongoing'] == true &&
                              timerKind(row['label'] as String? ?? '') ==
                                  summaryCareKinds[kind],
                        ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.kind,
    required this.title,
    required this.metric,
    required this.now,
    required this.active,
    this.intervalMinutes,
  });
  final String kind, title;
  final SummaryMetric metric;
  final DateTime now;
  final bool active;
  final num? intervalMinutes;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final last = metric.last;
    final elapsed = last == null ? null : now.difference(last);
    final state = summaryIntervalState(elapsed, intervalMinutes);
    final dark = colors.brightness == Brightness.dark;
    final elapsedColor = switch (state) {
      SummaryIntervalState.normal => colors.primary,
      SummaryIntervalState.warning =>
        dark ? const Color(0xffffd54f) : const Color(0xff8a6500),
      SummaryIntervalState.overdue =>
        dark ? const Color(0xffff8a80) : const Color(0xffb3261e),
    };
    return Card(
      key: Key('summary-$kind'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: CareIcon(
                      summaryCareKinds[kind]!,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  NumberFormat.decimalPattern(locale).format(metric.count),
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                l.summaryRecords,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const Divider(height: 24),
            Text(
              kind == 'feedings' ? l.summarySinceFeeding : l.summarySinceLast,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              elapsed == null
                  ? l.summaryNoRecord
                  : elapsed.inSeconds < 60
                  ? l.summaryJustNow
                  : summaryDuration(elapsed, l),
              key: Key('summary-elapsed-$kind'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: elapsedColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (last != null)
              Text(
                DateFormat.MMMd(locale).add_Hm().format(last),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if ([
              'feedings',
              'sleep',
              'pumping',
              'tummy-times',
            ].contains(kind)) ...[
              const SizedBox(height: 12),
              Text(
                l.summaryRecordedTime(
                  summaryDuration(Duration(seconds: metric.seconds), l),
                ),
              ),
            ],
            if (active)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.summaryInProgress,
                  style: TextStyle(color: colors.tertiary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
