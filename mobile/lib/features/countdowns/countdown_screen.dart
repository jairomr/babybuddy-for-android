import '../../core/adaptive_layout.dart';
import '../reminders/reminder_service.dart';
import '../reminders/countdown_reminder_status.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import 'countdown_store.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({
    super.key,
    required this.store,
    this.reminders,
    this.initialTab = 0,
  });
  final CountdownStore store;
  final ReminderService? reminders;
  final int initialTab;
  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen>
    with WidgetsBindingObserver {
  CountdownStore get store => widget.store;
  AppLocalizations get l => AppLocalizations.of(context)!;
  late int tab = widget.initialTab;
  Timer? ticker;
  int ticks = 0;
  bool editing = false, visible = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.addListener(changed);
    run(() async {
      await store.initialize();
      if (tab == 2) await store.refresh(status: 'history', nextPage: 1);
    });
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !visible) return;
      setState(() {});
      if (++ticks % 5 == 0 && store.loaded && !store.busy && !editing) {
        run(store.refresh);
      }
    });
  }

  void changed() {
    if (mounted) setState(() {});
  }

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      changed();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    visible = state == AppLifecycleState.resumed;
    if (visible && !editing && !store.busy) run(store.refresh);
  }

  @override
  void dispose() {
    ticker?.cancel();
    store.removeListener(changed);
    store.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> chooseTab(int value) async {
    if (store.busy) return;
    setState(() => tab = value);
    await run(
      () => store.refresh(
        status: value == 2 ? 'history' : 'running',
        nextPage: 1,
      ),
    );
    if (mounted && store.error != null) {
      setState(
        () => tab = store.filter == 'history'
            ? 2
            : value == 1
            ? 1
            : 0,
      );
    }
  }

  Future<void> editPreset([CountdownPreset? preset]) async {
    final reason = TextEditingController(text: preset?.reason ?? '');
    final minutes = TextEditingController(text: '${preset?.minutes ?? 20}');
    final form = GlobalKey<FormState>();
    bool active = preset?.active ?? true, saving = false;
    String? error;
    editing = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, update) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            24 + MediaQuery.viewInsetsOf(sheet).bottom,
          ),
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  preset == null ? l.newCountdownPreset : l.editCountdownPreset,
                  style: Theme.of(sheet).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('countdown-reason'),
                  controller: reason,
                  enabled: !saving,
                  maxLength: 255,
                  decoration: InputDecoration(
                    labelText: l.countdownReason,
                    hintText: l.countdownExample,
                  ),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l.requiredField : null,
                ),
                TextFormField(
                  key: const Key('countdown-minutes'),
                  controller: minutes,
                  enabled: !saving,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.countdownMinutes),
                  validator: (v) {
                    final value = int.tryParse(v ?? '');
                    return value == null || value < 1 || value > 1440
                        ? l.countdownDurationError
                        : null;
                  },
                ),
                if (preset != null)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.activeCountdownPreset),
                    value: active,
                    onChanged: saving ? null : (v) => update(() => active = v),
                  ),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(color: Theme.of(sheet).colorScheme.error),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!form.currentState!.validate()) return;
                          update(() {
                            saving = true;
                            error = null;
                          });
                          try {
                            await store.savePreset(
                              preset: preset,
                              reason: reason.text,
                              minutes: int.parse(minutes.text),
                              active: active,
                            );
                            if (sheet.mounted) Navigator.pop(sheet);
                          } catch (e) {
                            if (sheet.mounted) {
                              update(() => error = apiErrorMessage(e, l));
                            }
                          } finally {
                            if (sheet.mounted) update(() => saving = false);
                          }
                        },
                  child: Text(l.save),
                ),
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(sheet),
                  child: Text(l.cancel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    editing = false;
    // Controllers may still be used by the sheet's closing animation.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    reason.dispose();
    minutes.dispose();
  }

  Future<void> editNotes(CountdownActivity item) async {
    editing = true;
    try {
      await editCountdownNotes(
        context,
        item,
        (notes) => store.saveNotes(item, notes),
      );
    } finally {
      editing = false;
    }
  }

  Widget activityCard(CountdownActivity item) {
    final remaining = item.remaining(store.now);
    final date = DateFormat.MMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.hourglass_empty),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.reason,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.status == 'running'
                  ? l.running
                  : item.status == 'completed'
                  ? l.countdownCompleted
                  : l.countdownCancelled,
            ),
            const SizedBox(height: 12),
            if (item.status == 'running') ...[
              Text(
                countdownClock(remaining),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              LinearProgressIndicator(value: item.progress(store.now)),
              const SizedBox(height: 8),
              Text(l.countdownEnds(date.format(item.due))),
              if (remaining == 0) Text(l.countdownWaiting),
              if (store.canChange && remaining > 0)
                TextButton(
                  onPressed: store.busy
                      ? null
                      : () => run(() => store.cancel(item)),
                  child: Text(l.cancelCountdown),
                ),
            ] else ...[
              Text(
                '${date.format(item.started)} — ${item.ended == null ? '' : date.format(item.ended!)}',
              ),
              Text(countdownClock(item.elapsed)),
              if (item.notes.isNotEmpty) Text(item.notes),
              if (store.canChange)
                TextButton.icon(
                  onPressed: store.busy ? null : () => editNotes(item),
                  icon: const Icon(Icons.edit_note),
                  label: Text(l.countdownNotes),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(l.countdowns),
      actions: [
        IconButton(
          tooltip: l.refresh,
          onPressed: store.busy ? null : () => run(store.refresh),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: ReadingWidth(
      maxWidth: 840,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            store.childName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(l.countdownHint),
          if (widget.reminders != null)
            CountdownReminderStatus(service: widget.reminders!),
          const SizedBox(height: 16),
          Wrap(
            runSpacing: 8,
            spacing: 8,
            children: [
              for (final entry in [
                l.running,
                l.savedCountdowns,
                l.history,
              ].asMap().entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: tab == entry.key,
                  onSelected: store.busy ? null : (_) => chooseTab(entry.key),
                ),
            ],
          ),
          if (!store.loaded && (store.busy || store.syncing))
            const LinearProgressIndicator(),
          if (store.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                '${apiErrorMessage(store.error!, l)}\n${l.countdownSyncHint}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (store.completed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l.countdownFinished),
            ),
          const SizedBox(height: 16),
          if (tab != 2 && store.loaded) ...[
            if (store.canCreatePreset)
              FilledButton.icon(
                onPressed: store.busy ? null : () => editPreset(),
                icon: const Icon(Icons.add),
                label: Text(l.newCountdownPreset),
              ),
            const SizedBox(height: 12),
            if (store.presets.isEmpty) Text(l.noCountdownPresets),
            for (final preset in store.presets.where(
              (p) => tab == 1 || p.active,
            ))
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.reason,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(l.countdownDuration(preset.minutes)),
                      if (!preset.active) Text(l.countdownArchived),
                      const SizedBox(height: 12),
                      Wrap(
                        runSpacing: 8,
                        spacing: 8,
                        children: [
                          if (store.canStart && preset.active)
                            FilledButton.icon(
                              key: Key('start-countdown-${preset.id}'),
                              onPressed: store.busy
                                  ? null
                                  : () async {
                                      try {
                                        await store.start(preset);
                                        if (mounted) {
                                          setState(
                                            () =>
                                                tab = store.filter == 'history'
                                                ? 2
                                                : 0,
                                          );
                                        }
                                      } catch (_) {
                                        changed();
                                      }
                                    },
                              icon: const Icon(Icons.play_arrow),
                              label: Text(l.start),
                            ),
                          if (store.canEditPreset)
                            TextButton(
                              onPressed: store.busy
                                  ? null
                                  : () => editPreset(preset),
                              child: Text(l.editCountdownPreset),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
          if (tab != 1 && store.loaded) ...[
            if (store.items.isEmpty)
              Text(tab == 0 ? l.noRunningCountdowns : l.noCountdownHistory),
            ...store.items.map(activityCard),
            if (tab == 0)
              OutlinedButton.icon(
                onPressed: store.busy ? null : () => chooseTab(1),
                icon: const Icon(Icons.hourglass_empty),
                label: Text(l.savedCountdowns),
              ),
            if (store.page > 1 || store.page * 20 < store.total)
              Wrap(
                runSpacing: 8,
                spacing: 8,
                children: [
                  if (store.page > 1)
                    TextButton(
                      onPressed: store.busy
                          ? null
                          : () => run(
                              () => store.refresh(nextPage: store.page - 1),
                            ),
                      child: Text(l.previousPage),
                    ),
                  if (store.page * 20 < store.total)
                    TextButton(
                      onPressed: store.busy
                          ? null
                          : () => run(
                              () => store.refresh(nextPage: store.page + 1),
                            ),
                      child: Text(l.loadMore),
                    ),
                ],
              ),
          ],
        ],
      ),
    ),
  );
}

Future<void> editCountdownNotes(
  BuildContext context,
  CountdownActivity item,
  Future<void> Function(String) save,
) async {
  final l = AppLocalizations.of(context)!;
  final notes = TextEditingController(text: item.notes);
  bool saving = false;
  String? error;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, update) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          24 + MediaQuery.viewInsetsOf(sheet).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.reason, style: Theme.of(sheet).textTheme.titleLarge),
            TextField(
              controller: notes,
              enabled: !saving,
              maxLines: 4,
              maxLength: 10000,
              decoration: InputDecoration(labelText: l.notes),
            ),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(sheet).colorScheme.error),
              ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      update(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        await save(notes.text);
                        if (sheet.mounted) Navigator.pop(sheet);
                      } catch (e) {
                        if (sheet.mounted) {
                          update(() => error = apiErrorMessage(e, l));
                        }
                      } finally {
                        if (sheet.mounted) update(() => saving = false);
                      }
                    },
              child: Text(l.save),
            ),
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(sheet),
              child: Text(l.cancel),
            ),
          ],
        ),
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 300));
  notes.dispose();
}
