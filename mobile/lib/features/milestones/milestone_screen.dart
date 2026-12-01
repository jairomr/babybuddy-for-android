import '../../core/adaptive_layout.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import 'milestone_store.dart';

class MilestoneScreen extends StatefulWidget {
  const MilestoneScreen({
    super.key,
    required this.store,
    required this.childName,
    this.embedded = false,
  });
  final MilestoneStore store;
  final String childName;
  final bool embedded;
  @override
  State<MilestoneScreen> createState() => _MilestoneScreenState();
}

class _MilestoneScreenState extends State<MilestoneScreen>
    with WidgetsBindingObserver {
  late final MilestoneStore store = widget.store;
  Timer? timer;
  int filter = 0;
  @override
  void initState() {
    super.initState();
    store.periodView = true;
    WidgetsBinding.instance.addObserver(this);
    store.addListener(update);
    store.refresh();
    timer = Timer.periodic(const Duration(minutes: 1), (_) => store.refresh());
  }

  void update() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) store.refresh();
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(update);
    store.dispose();
    super.dispose();
  }

  Future<void> seenBefore(Milestone item) async {
    final day = await showDatePicker(
      context: context,
      initialDate: store.cutoff.isBefore(store.birthDate!)
          ? store.birthDate!
          : store.cutoff,
      firstDate: store.birthDate!,
      lastDate: calendarDay(store.clock()),
    );
    if (day != null && mounted) await store.mark(item, day);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dates = DateFormat.yMMMd(locale);
    final colors = Theme.of(context).colorScheme;
    final busy = store.loading || store.saving;
    final enabled = store.canMark && !busy && store.uncertainCode == null;
    final pending = store.pendingItems;
    final achieved = store.achievedItems;
    final items = [if (filter != 2) ...pending, if (filter != 1) ...achieved];
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.developmentalMilestones,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              onPressed: busy ? null : store.refresh,
              tooltip: l.refreshMilestones,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (!widget.embedded)
          Text(widget.childName, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              key: const Key('milestone-previous'),
              tooltip: l.milestonesPrevious,
              onPressed:
                  busy ||
                      (store.birthDate != null &&
                          !store.month.isAfter(
                            DateTime(
                              store.birthDate!.year,
                              store.birthDate!.month,
                            ),
                          ))
                  ? null
                  : () => store.changeMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(locale).format(store.month),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: const Key('milestone-next'),
              tooltip: l.milestonesNext,
              onPressed:
                  busy ||
                      !store.month.isBefore(
                        DateTime(store.clock().year, store.clock().month),
                      )
                  ? null
                  : () => store.changeMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Text(
          l.milestonesPeriodHint(
            dates.format(store.month),
            dates.format(store.cutoff),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: Text(l.milestonesAll),
              selected: filter == 0,
              onSelected: (_) => setState(() => filter = 0),
            ),
            ChoiceChip(
              key: const Key('milestones-pending'),
              label: Text('${l.milestonesPending} (${pending.length})'),
              selected: filter == 1,
              onSelected: (_) => setState(() => filter = 1),
            ),
            ChoiceChip(
              key: const Key('milestones-achieved'),
              label: Text('${l.milestonesAchieved} (${achieved.length})'),
              selected: filter == 2,
              onSelected: (_) => setState(() => filter = 2),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (busy) const LinearProgressIndicator(),
        if (store.error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(apiErrorMessage(store.error!, l)),
          ),
        if (!busy && store.error == null && items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l.milestonesEmptyPeriod),
          ),
        for (final item in items)
          Builder(
            builder: (context) {
              final done =
                  item.achievedOn != null &&
                  !item.achievedOn!.isAfter(store.cutoff);
              final overdue = !done && item.end.isBefore(store.cutoff);
              final accent = overdue
                  ? colors.error
                  : done
                  ? colors.primary
                  : colors.onSurfaceVariant;
              return Card(
                key: ValueKey('milestone-${item.code}'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: overdue ? colors.error : colors.outlineVariant,
                    width: overdue ? 1.5 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            done
                                ? Icons.check_circle_outline
                                : overdue
                                ? Icons.flag_outlined
                                : Icons.outlined_flag,
                            color: accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              done
                                  ? l.milestonesAchieved
                                  : overdue
                                  ? l.milestonesOverdue
                                  : l.milestonesPending,
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.text,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: overdue ? colors.error : null),
                      ),
                      if (item.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(item.description),
                        ),
                      if (item.source.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            item.source,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      Text(
                        item.start == null
                            ? l.milestoneExpectedUntil(dates.format(item.end))
                            : l.milestonesReferenceRange(
                                dates.format(item.start!),
                                dates.format(item.end),
                              ),
                      ),
                      if (item.achievedOn != null)
                        Text(
                          l.milestoneRecordedOn(dates.format(item.achievedOn!)),
                        ),
                      if (item.achievedOn != null && !done)
                        Text(l.milestoneRecordedLater),
                      if (!done && item.achievedOn == null) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: enabled
                                  ? () => store.mark(item, store.clock())
                                  : null,
                              icon: const Icon(Icons.check),
                              label: Text(l.markMilestoneAchieved),
                            ),
                            OutlinedButton(
                              onPressed: enabled
                                  ? () => seenBefore(item)
                                  : null,
                              child: Text(l.milestoneSeenBefore),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
    if (widget.embedded) return content;
    return Scaffold(
      body: ReadingWidth(
        maxWidth: 840,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: store.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [content],
            ),
          ),
        ),
      ),
    );
  }
}
