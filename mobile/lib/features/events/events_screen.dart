import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_error_message.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/platform_browser.dart';
import '../../l10n/app_localizations.dart';
import '../reminders/reminder_service.dart';
import 'events_store.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({
    super.key,
    required this.store,
    required this.reminders,
    required this.childName,
  });
  final EventsStore store;
  final ReminderService reminders;
  final String childName;
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen>
    with WidgetsBindingObserver {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  bool busy = true, medications = false;
  bool loading = false;
  bool editorOpen = false;
  Object? error;
  Map<String, dynamic> notificationState = {};
  AppLocalizations get l => AppLocalizations.of(context)!;
  String get locale => Localizations.localeOf(context).toLanguageTag();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !busy && !editorOpen) load();
  }

  Future<void> load({DateTime? target}) async {
    if (loading || editorOpen || !mounted) return;
    loading = true;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final next = target ?? month;
      await widget.store.load(next);
      month = next;
      await widget.reminders.syncQuietly();
      notificationState = await widget.reminders.status();
    } catch (e) {
      error = e;
    }
    loading = false;
    if (mounted) setState(() => busy = false);
  }

  Future<void> configure(bool enabled) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.reminders.setEnabled(enabled);
    } catch (e) {
      error = e;
    }
    try {
      notificationState = await widget.reminders.status();
    } catch (e) {
      error = e;
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> settings(String method) async {
    try {
      await ReminderService.channel.invokeMethod<void>(method);
    } catch (e) {
      if (mounted) setState(() => error = e);
    }
  }

  Future<void> edit([CalendarEntry? entry]) async {
    setState(() => busy = true);
    try {
      final data = await widget.store.form(entry?.id);
      if (!mounted) return;
      setState(() {
        busy = false;
        editorOpen = true;
      });
      final saved = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) =>
            EventEditor(store: widget.store, data: data, entry: entry),
      );
      editorOpen = false;
      if (saved == true) {
        await load();
        return;
      }
    } catch (e) {
      error = e;
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.store.entries
        .where((e) => e.medication == medications)
        .toList();
    final enabled = notificationState['enabled'] == true;
    final until = notificationState['until'] as int? ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.eventsTitle),
        actions: [
          IconButton(
            tooltip: l.refreshAgenda,
            onPressed: busy ? null : () => load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: widget.store.canAdd && !medications
          ? FloatingActionButton.extended(
              onPressed: busy ? null : () => edit(),
              icon: const Icon(Icons.add),
              label: Text(l.newEvent),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            Text(
              widget.childName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.careReminders),
                      subtitle: Text(l.reminderTiming),
                      value: enabled,
                      onChanged: busy ? null : configure,
                    ),
                    Text(
                      l.reminderSyncHint,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (enabled && until > 0)
                      Text(
                        l.reminderCoverage(
                          DateFormat.MMMd(locale).add_Hm().format(
                            DateTime.fromMillisecondsSinceEpoch(until),
                          ),
                        ),
                      ),
                    if (enabled && notificationState['allowed'] != true)
                      Text(
                        l.notificationsBlocked,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    if (enabled && notificationState['exact'] != true) ...[
                      Text(l.exactAlarmHint),
                      TextButton(
                        onPressed: () => settings('exactSettings'),
                        child: Text(l.allowExactAlarms),
                      ),
                    ],
                    TextButton(
                      onPressed: () => settings('notificationSettings'),
                      child: Text(l.notificationSettings),
                    ),
                    if (widget.reminders.error != null)
                      Text(
                        l.reminderSyncFailed,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                IconButton(
                  tooltip: l.previousMonth,
                  onPressed: busy
                      ? null
                      : () =>
                            load(target: DateTime(month.year, month.month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(locale).format(month),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l.nextMonth,
                  onPressed: busy
                      ? null
                      : () =>
                            load(target: DateTime(month.year, month.month + 1)),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l.eventsTitle),
                  selected: !medications,
                  onSelected: (_) => setState(() => medications = false),
                ),
                ChoiceChip(
                  label: Text(l.medications),
                  selected: medications,
                  onSelected: (_) => setState(() => medications = true),
                ),
              ],
            ),
            if (busy) const LinearProgressIndicator(),
            if (error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  apiErrorMessage(error!, l),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (!busy && rows.isEmpty && error == null)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l.noCalendarItems),
              ),
            for (final row in rows)
              Card(
                child: ListTile(
                  leading: Icon(
                    row.medication
                        ? Icons.medication_outlined
                        : Icons.event_outlined,
                  ),
                  title: Text(row.title),
                  subtitle: Text(
                    '${DateFormat.MMMEd(locale).add_Hm().format(row.at)}${row.end == null ? '' : ' — ${DateFormat.MMMd(locale).add_Hm().format(row.end!)}'}\n${row.detail}${row.taken ? '\n${l.doseRecorded}' : ''}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: busy
                      ? null
                      : () async {
                          if (!row.medication) {
                            await edit(row);
                            return;
                          }
                          try {
                            await PlatformBrowser.open(
                              widget.store.api.base.toString(),
                            );
                          } catch (e) {
                            if (mounted) setState(() => error = e);
                          }
                        },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class EventEditor extends StatefulWidget {
  const EventEditor({
    super.key,
    required this.store,
    required this.data,
    this.entry,
  });
  final EventsStore store;
  final Map<String, dynamic> data;
  final CalendarEntry? entry;
  @override
  State<EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<EventEditor> {
  final form = GlobalKey<FormState>();
  late final Map<String, dynamic> values;
  late final TextEditingController title, location, notes;
  late DateTime start;
  DateTime? end;
  bool cancelled = false, busy = false, uncertain = false;
  Object? error;
  AppLocalizations get l => AppLocalizations.of(context)!;
  bool get writable => widget.entry == null
      ? widget.store.canAdd
      : widget.data['can_change'] == true;
  @override
  void initState() {
    super.initState();
    values = {
      for (final field in widget.data['fields'] as List)
        field['name'] as String: field['value'],
    };
    title = TextEditingController(text: values['title'] as String? ?? '');
    location = TextEditingController(text: values['location'] as String? ?? '');
    notes = TextEditingController(text: values['notes'] as String? ?? '');
    start = widget.entry?.at ?? DateTime.now().add(const Duration(hours: 1));
    end = widget.entry?.end;
    cancelled = values['cancelled'] == true;
  }

  @override
  void dispose() {
    title.dispose();
    location.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> pick(bool ending) async {
    final initial = ending ? end ?? start.add(const Duration(hours: 1)) : start;
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      final value = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      );
      if (ending) {
        end = value;
      } else {
        start = value;
      }
    });
  }

  Future<void> save() async {
    if (busy || uncertain || !writable || !form.currentState!.validate()) {
      return;
    }
    if (end != null && !end!.isAfter(start)) {
      setState(() => error = const ApiException(400));
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.store.save({
        'child': values['child'] ?? widget.store.childId,
        'title': title.text.trim(),
        'location': location.text.trim(),
        'notes': notes.text,
        'start': start.toUtc().toIso8601String(),
        'end': end?.toUtc().toIso8601String() ?? '',
        'cancelled': cancelled,
      }, id: widget.entry?.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e;
          uncertain = e is ApiException && e.uncertain;
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = writable && !busy && !uncertain;
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    return PopScope(
      canPop: !busy,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.entry == null ? l.newEvent : l.eventDetails,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              TextFormField(
                key: const Key('event-title'),
                controller: title,
                enabled: enabled,
                maxLength: 255,
                decoration: InputDecoration(labelText: l.eventTitleLabel),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? l.requiredField : null,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.eventStart),
                subtitle: Text(dateFormat.format(start)),
                trailing: const Icon(Icons.calendar_month),
                onTap: enabled ? () => pick(false) : null,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.eventEnd),
                subtitle: Text(
                  end == null ? l.optionalEnd : dateFormat.format(end!),
                ),
                onTap: enabled ? () => pick(true) : null,
                trailing: end == null
                    ? const Icon(Icons.more_time)
                    : IconButton(
                        tooltip: l.removeEnd,
                        onPressed: enabled
                            ? () => setState(() => end = null)
                            : null,
                        icon: const Icon(Icons.clear),
                      ),
              ),
              TextFormField(
                controller: location,
                enabled: enabled,
                maxLength: 255,
                decoration: InputDecoration(labelText: l.eventLocation),
              ),
              TextFormField(
                controller: notes,
                enabled: enabled,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.notes),
              ),
              if (widget.entry != null)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.cancelEvent),
                  value: cancelled,
                  onChanged: enabled
                      ? (v) => setState(() => cancelled = v)
                      : null,
                ),
              if (error != null)
                Text(
                  uncertain ? l.eventUncertain : apiErrorMessage(error!, l),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 16),
              if (writable)
                FilledButton(
                  onPressed: enabled ? save : null,
                  child: Text(l.saveEvent),
                ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => Navigator.pop(context, uncertain),
                child: Text(l.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
