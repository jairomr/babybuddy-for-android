import '../care/journal_tags.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/adaptive_layout.dart';
import '../../core/network/api_error_message.dart';
import '../../core/network/care_records.dart';
import '../../l10n/app_localizations.dart';
import 'health_kind.dart';
import 'health_store.dart';
import 'health_history.dart';

class HealthEditor extends StatefulWidget {
  const HealthEditor({super.key, required this.store, required this.childName});
  final HealthRecordStore store;
  final String childName;
  @override
  State<HealthEditor> createState() => _HealthEditorState();
}

class _HealthEditorState extends State<HealthEditor> {
  HealthRecordStore get store => widget.store;
  final controllers = <String, TextEditingController>{};
  @override
  void initState() {
    super.initState();
    store.addListener(changed);
    store.initialize();
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(changed);
    store.dispose();
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get locked => store.saving || store.uncertain;
  TextEditingController controller(String name) => controllers.putIfAbsent(
    name,
    () => TextEditingController(text: store.value(name)),
  );
  Future<void> pickDate() async {
    final initial =
        DateTime.tryParse(store.value(store.kind.timeField))?.toLocal() ??
        store.clock().toLocal();
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (day == null || !mounted) return;
    if (!store.kind.hasTime) {
      store.update(store.kind.timeField, careDate(day));
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time != null && mounted) {
      store.update(
        'time',
        DateTime(
          day.year,
          day.month,
          day.day,
          time.hour,
          time.minute,
        ).toUtc().toIso8601String(),
      );
    }
  }

  Future<void> pickMeasuredTime() async {
    final parts = store.value('measured_time').split(':');
    final initial = parts.length >= 2
        ? TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]))
        : TimeOfDay.fromDateTime(store.clock());
    final time = await showTimePicker(context: context, initialTime: initial);
    if (time != null && mounted) {
      store.update(
        'measured_time',
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      );
    }
  }

  Widget choices(String name, String title) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final option in store.options(name))
            if ('${option['value']}'.isNotEmpty)
              ChoiceChip(
                key: Key('health-$name-${option['value']}'),
                label: Text('${option['label']}'),
                selected: store.value(name) == '${option['value']}',
                onSelected: locked
                    ? null
                    : (selected) => store.update(
                        name,
                        selected ? '${option['value']}' : '',
                      ),
              ),
        ],
      ),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final kind = store.kind;
    final at = DateTime.tryParse(store.value(kind.timeField));
    final unit = store.value('unit');
    final unitLabel = switch (unit) {
      'C' => '°C',
      'F' => '°F',
      _ => unit,
    };
    return PopScope(
      canPop: !store.saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            store.recordId == null
                ? (kind == HealthKind.incident
                      ? l.healthIncident
                      : kind.label(l))
                : '${l.editRecord} · ${kind == HealthKind.incident ? l.healthIncident : kind.label(l)}',
          ),
        ),
        body: ReadingWidth(
          maxWidth: 640,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                widget.childName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              if (store.loading) const LinearProgressIndicator(),
              if (store.error != null) ...[
                Text(
                  apiErrorMessage(store.error!, l),
                  key: const Key('health-error'),
                ),
                if (!store.ready)
                  TextButton(
                    onPressed: store.loading ? null : store.initialize,
                    child: Text(l.careRetry),
                  ),
              ],
              if (store.ready && !store.canAdd) Text(l.permissionError),
              if (store.ready && store.canAdd) ...[
                if (kind == HealthKind.incident) ...[
                  choices('situation', l.healthSituation),
                  if (store
                      .options('situation')
                      .where((o) => '${o['value']}'.isNotEmpty)
                      .isEmpty)
                    Text(l.healthNoSituations),
                  const SizedBox(height: 20),
                  choices('intensity', l.healthIntensity),
                ] else ...[
                  TextField(
                    key: const Key('health-value'),
                    controller: controller(kind.field),
                    enabled: !locked,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(
                      labelText: kind.label(l),
                      suffixText: unitLabel.isEmpty ? null : unitLabel,
                    ),
                    onChanged: (text) => store.update(kind.field, text),
                  ),
                  if (unitLabel.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(l.healthProfileUnit(unitLabel)),
                    ),
                ],
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  key: const Key('health-date'),
                  onPressed: locked ? null : pickDate,
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    at == null
                        ? l.healthDate
                        : (kind.hasTime
                              ? DateFormat.yMd(
                                  locale,
                                ).add_Hm().format(at.toLocal())
                              : DateFormat.yMd(locale).format(at)),
                  ),
                ),
                if (store.fields.containsKey('measured_time')) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    runSpacing: 8,
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: locked ? null : pickMeasuredTime,
                        icon: const Icon(Icons.access_time),
                        label: Text(
                          store.value('measured_time').isEmpty
                              ? l.healthOptionalTime
                              : store.value('measured_time'),
                        ),
                      ),
                      if (store.value('measured_time').isNotEmpty)
                        IconButton(
                          onPressed: locked
                              ? null
                              : () => store.update('measured_time', ''),
                          tooltip: l.cancel,
                          icon: const Icon(Icons.close),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                if (store.fields.containsKey('notes'))
                  TextField(
                    key: const Key('health-notes'),
                    controller: controller('notes'),
                    enabled: !locked,
                    minLines: 2,
                    maxLines: 5,
                    decoration: InputDecoration(labelText: l.healthNotes),
                    onChanged: (text) => store.update('notes', text),
                  ),
                if (store.fields['tags'] case final Map tagField)
                  if (store.recordId != null && tagField['disabled'] != true)
                    AbsorbPointer(
                      absorbing: locked,
                      child: JournalTags(
                        label: tagField['label'] ?? l.noteTags,
                        value: store.value('tags'),
                        suggestions: (tagField['suggestions'] as List? ?? [])
                            .cast<Map>(),
                        onChanged: (v) => store.update('tags', v),
                      ),
                    ),
                if (store.editNeedsRefresh && !store.saving)
                  TextButton(
                    onPressed: () async {
                      await store.discardEdit();
                      if (!mounted || !store.ready) return;
                      for (final e in controllers.entries) {
                        e.value.text = store.value(e.key);
                      }
                    },
                    child: Text(l.refresh),
                  ),
                if (store.recordId == null &&
                    store.uncertain &&
                    !store.saving) ...[
                  const SizedBox(height: 16),
                  Text(l.uncertainSave),
                  TextButton(
                    onPressed: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HealthHistoryScreen(
                          store: HealthHistoryStore(
                            store.api,
                            store.childId,
                            kind,
                            storage: store.storage,
                          ),
                          childName: widget.childName,
                        ),
                      ),
                    ),
                    child: Text(l.history),
                  ),
                  TextButton(
                    onPressed: store.acknowledgeMissing,
                    child: Text(l.healthChecked),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('health-save'),
                  onPressed: !store.valid
                      ? null
                      : () async {
                          final saved = await store.save();
                          if (saved && context.mounted) {
                            Navigator.pop(context, true);
                          }
                        },
                  icon: store.saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(l.save),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
