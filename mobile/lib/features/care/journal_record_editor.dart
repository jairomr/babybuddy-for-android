import '../baths/bath_time_button.dart';
import 'amount_adjuster.dart';
import 'api_care_store.dart' show methodValues, resourceKinds;
import 'care_store.dart';
import 'labels.dart';
import '../../core/care_icon.dart';
import 'record_date_field.dart';
import 'dart:convert';
import 'journal_field_rules.dart';
import 'journal_tags.dart';
import 'diaper_choices.dart';
import 'diaper_rash_choices.dart';

import 'package:flutter/material.dart';
import '../../core/network/care_records.dart';
import '../../core/network/api_error_message.dart';
import '../../core/network/babybuddy_api.dart';
import '../../l10n/app_localizations.dart';
import '../feeding/feeding_options.dart';
import '../feeding/food_portions_editor.dart';
import '../medications/treatment_fields.dart';

class JournalRecordEditor extends StatefulWidget {
  const JournalRecordEditor({
    super.key,
    required this.api,
    required this.resource,
    required this.id,
    required this.child,
    required this.title,
    this.offlineOperationId,
  });
  final BabyBuddyApi api;
  final String resource, child, title;
  final int? id;
  final int? offlineOperationId;
  @override
  State<JournalRecordEditor> createState() => _JournalRecordEditorState();
}

class _JournalRecordEditorState extends State<JournalRecordEditor> {
  List<Map<String, dynamic>>? fields;
  final changes = <String, dynamic>{};
  final portions = <FoodPortion>[];
  FeedingOptions options = const FeedingOptions();
  Object? error;
  bool saving = false, uncertain = false;
  int revision = 0;
  String? offlineServerRevision;
  Map<String, dynamic> instants = {};
  final amountRevision = <String, int>{};
  String get path => 'workspace/resources/${widget.resource}/${widget.id}/';
  String get formPath => widget.id == null
      ? 'workspace/forms/${widget.resource}/?child_id=${widget.child}'
      : path;
  String get savePath =>
      widget.id == null ? 'workspace/resources/${widget.resource}/' : path;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<List<Map<String, dynamic>>> read() async {
    final data = widget.offlineOperationId == null
        ? await widget.api.request(formPath)
        : await widget.api.offline!.pendingForm(widget.offlineOperationId!);
    instants = Map<String, dynamic>.from(data['instants'] as Map? ?? {});
    final result = (data['fields'] as List).cast<Map<String, dynamic>>();
    if (widget.offlineOperationId != null) {
      if (fields != null && offlineServerRevision != data['revision']) {
        throw const ApiException(409);
      }
      offlineServerRevision = data['revision'] as String?;
      if (data['_offline_conflict'] == true) {
        if (!mounted) return result;
        final l = AppLocalizations.of(context)!;
        for (final field in result) {
          field['help'] =
              '${field['help'] ?? ''}\n${l.offlineServerValue}: ${field['_offline_server_value'] ?? ''}';
        }
      }
    }
    if (data['id'] != widget.id ||
        data['kind'] != widget.resource ||
        !result.any(
          (f) => f['name'] == 'child' && '${f['value']}' == widget.child,
        )) {
      throw const ApiException(404);
    }
    if (data['can_change'] != true) {
      throw const ApiException(403);
    }
    return result;
  }

  Future<void> load() async {
    setState(() {
      fields = null;
      error = null;
    });
    try {
      final data = await read();
      if (!mounted) return;
      final food = data.where((f) => f['name'] == 'food_entries').firstOrNull;
      portions.clear();
      if (food != null) {
        options = FeedingOptions.fromForm({'fields': data});
        final raw = food['value'];
        if (raw is String && raw.isNotEmpty) {
          portions.addAll(
            (jsonDecode(raw) as List).cast<Map>().map(FoodPortion.fromJson),
          );
        }
      }
      setState(() {
        changes.clear();
        revision++;
        fields = data;
        uncertain = false;
      });
    } catch (e) {
      if (mounted) setState(() => error = e);
    }
  }

  Future<void> save() async {
    if (saving || uncertain || (changes.isEmpty && widget.id != null)) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final current = await read();
      final original = {for (final f in fields!) f['name']: f['value']};
      final values = <String, dynamic>{};
      for (final f in current) {
        final name = f['name'] as String;
        if (f['disabled'] == true || f['type'] == 'file') continue;
        if (changes.containsKey(name) && original[name] != f['value']) {
          throw const ApiException(409);
        }
        values[name] = changes.containsKey(name) ? changes[name] : f['value'];
      }
      // The form projects wall-clock times to seconds. Keep the stored instants
      // (including fractional seconds) when another field alone was edited.
      final dateFields = current.where(
        (f) =>
            f['type'] == 'datetime-local' &&
            !changes.containsKey(f['name']) &&
            (f['value'] ?? '') != '',
      );
      for (final field in dateFields) {
        if (instants[field['name']] != null) {
          values[field['name'] as String] = instants[field['name']];
        }
      }
      if (dateFields.any((field) => instants[field['name']] == null) &&
          widget.resource != 'treatments') {
        final day = careDate(
          DateTime.parse(
            (current.where((f) => f['name'] == 'start').firstOrNull ??
                    dateFields.first)['value']
                as String,
          ),
        );
        final chart = await widget.api.request(
          'activity-charts/?child_id=${widget.child}&start_date=$day&end_date=$day',
        );
        final activity = (chart['activities'] as List)
            .where((a) => a['id'] == '${widget.resource}:${widget.id}')
            .firstOrNull;
        if (activity == null) throw const ApiException(409);
        for (final f in dateFields) {
          final key = f['name'] as String;
          values[key] =
              activity[key == 'end' ? 'end_at' : 'start_at'] ?? values[key];
        }
      }
      if (!changes.containsKey('food_entries')) values.remove('food_entries');
      if (!changes.keys.every(values.containsKey)) {
        throw const ApiException(409);
      }
      normalizeJournalValues(values);
      if (widget.resource == 'treatments') normalizeTreatmentValues(values);
      if (widget.offlineOperationId != null) {
        await widget.api.offline!.reviseRejected(
          widget.offlineOperationId!,
          values,
          expectedRevision: offlineServerRevision,
        );
      } else {
        await widget.api.request(
          savePath,
          form: {'values': jsonEncode(values)},
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e;
          uncertain = e is ApiException && (e.uncertain || e.status == 409);
        });
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Map<String, dynamic> get currentValues => {
    for (final f in fields!) f['name'] as String: f['value'],
    ...changes,
  };

  Widget field(Map<String, dynamic> f) {
    final name = f['name'] as String, label = f['label'] as String;
    final value = changes[name] ?? f['value'] ?? '';
    final decoration = InputDecoration(
      labelText: label,
      suffixText: f['unit']?.toString(),
      helperText: (f['help'] ?? '') == '' ? null : f['help'].toString(),
      helperMaxLines: 3,
    );
    void update(dynamic v) => setState(() {
      changes[name] = v;
      if (name == 'type') {
        final before = currentValues, next = {...before};
        final unit = fields!
            .where((item) => item['name'] == 'amount_unit')
            .firstOrNull;
        reconcileJournalType(
          next,
          (unit?['options'] as List? ?? []).cast<Map>(),
        );
        for (final e in next.entries) {
          if (before[e.key] != e.value) changes[e.key] = e.value;
        }
      }
    });
    if (widget.resource == 'changes' && name == 'wet') {
      final solid = fields!.where((f) => f['name'] == 'solid').firstOrNull;
      return DiaperContents(
        wet: '$value' == 'true',
        solid: '${currentValues['solid']}' == 'true',
        onWet: update,
        onSolid: solid == null || solid['disabled'] == true
            ? null
            : (v) => setState(() => changes['solid'] = v),
      );
    }
    if (widget.resource == 'changes' && name == 'rash_severity') {
      return DiaperRashChoices(value: '$value', onChanged: update);
    }
    if (widget.resource == 'changes' && name == 'color') {
      return DiaperColorChoices(value: '$value', onChanged: update);
    }
    if (name == 'amount' && currentValues['amount_mode'] == 'sides') {
      final totals = currentValues;
      normalizeJournalValues(totals);
      return InputDecorator(
        decoration: decoration,
        child: Text('${totals['amount']}'),
      );
    }
    if (f['type'] == 'tags') {
      return JournalTags(
        key: ValueKey('$revision:$name'),
        label: label,
        value: '$value',
        suggestions: (f['suggestions'] as List? ?? []).cast<Map>(),
        onChanged: update,
      );
    }
    if (name == 'food_entries') {
      return FoodPortionsEditor(
        portions: portions,
        options: options,
        onChanged: () =>
            update(jsonEncode(portions.map((p) => p.toJson()).toList())),
      );
    }
    if (widget.resource == 'sleep' && name == 'nap') {
      return Align(
        alignment: Alignment.centerLeft,
        child: FilterChip(
          label: Text(label),
          selected: value == true || value == 'true',
          onSelected: update,
        ),
      );
    }
    if (f['type'] == 'checkbox') {
      return CheckboxListTile(
        title: Text(label),
        value: value == true || value == 'true',
        onChanged: update,
      );
    }
    if (widget.resource == 'baths' && name == 'time') {
      final at = DateTime.tryParse('$value');
      if (at != null) {
        return BathTimeButton(
          at: at,
          label: AppLocalizations.of(context)!.bathTime,
          onPressed: () async {
            final next = await pickBathTime(context, at);
            if (next != null && mounted) update(next.toIso8601String());
          },
        );
      }
    }
    if (f['type'] == 'datetime-local' || f['type'] == 'date') {
      return RecordDateField(
        label: label,
        value: '$value',
        hasTime: f['type'] == 'datetime-local',
        update: update,
      );
    }
    final opts = journalOptions(
      name,
      (f['options'] as List? ?? []).cast<Map>(),
      currentValues,
    );
    FeedingMethod? side(dynamic v) {
      if (widget.resource != 'feedings') return null;
      if (name == 'method') {
        return methodValues.entries.where((e) => e.value == v).firstOrNull?.key;
      }
      if (name == 'last_breast') {
        return v == 'left'
            ? FeedingMethod.left
            : v == 'right'
            ? FeedingMethod.right
            : null;
      }
      return null;
    }

    if (f['type'] == 'radio') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final o in opts)
                if (o['value'] != '' || f['required'] != true)
                  ChoiceChip(
                    avatar: side(o['value']) == null
                        ? null
                        : CareIcon(
                            CareKind.feeding,
                            asset: methodAsset(side(o['value'])!),
                            size: 23,
                          ),
                    label: Text(
                      side(o['value']) == null
                          ? '${o['label']}'
                          : methodLabel(
                              AppLocalizations.of(context)!,
                              side(o['value'])!,
                            ),
                    ),
                    selected: '${o['value']}' == '$value',
                    onSelected: (selected) => update(
                      !selected && name == 'last_breast' ? '' : o['value'],
                    ),
                  ),
            ],
          ),
        ],
      );
    }
    if (opts.isNotEmpty) {
      final choices = {for (final o in opts) '${o['value']}': '${o['label']}'};
      if (f['required'] != true) choices.putIfAbsent('', () => '—');
      return DropdownButtonFormField<String>(
        key: ValueKey('$revision:$name:$value'),
        decoration: decoration,
        isExpanded: true,
        initialValue: choices.containsKey('$value') ? '$value' : null,
        items: [
          for (final o in choices.entries)
            DropdownMenuItem(
              value: o.key,
              child: Text(o.value.isEmpty ? '—' : o.value),
            ),
        ],
        onChanged: update,
      );
    }
    final input = TextFormField(
      key: ValueKey(
        amountRevision.containsKey(name)
            ? '$revision:$name:${amountRevision[name]}'
            : '$revision:$name',
      ),
      initialValue: '$value',
      decoration: decoration,
      maxLength: int.tryParse('${f['max_length']}'),
      minLines: f['type'] == 'textarea' ? 2 : 1,
      maxLines: f['type'] == 'textarea' ? 5 : 1,
      keyboardType: f['type'] == 'number'
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : null,
      validator: (s) =>
          f['required'] == true && (s ?? '').trim().isEmpty ? label : null,
      onChanged: (v) =>
          update(f['type'] == 'number' ? v.replaceAll(',', '.') : v),
    );
    if ((widget.resource == 'feedings' || widget.resource == 'pumping') &&
        ['amount', 'left_amount', 'right_amount'].contains(name)) {
      return Column(
        children: [
          AmountAdjuster(
            amount: '$value',
            setAmount: (v) {
              amountRevision[name] = (amountRevision[name] ?? 0) + 1;
              update(v?.toStringAsFixed(1) ?? '');
            },
          ),
          input,
        ],
      );
    }
    return input;
  }

  final formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final advanced = (fields ?? <Map<String, dynamic>>[])
        .where(
          (f) =>
              f['advanced'] == true &&
              f['disabled'] != true &&
              (f['name'] == 'notes' || f['name'] == 'tags'),
        )
        .toList();
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              CareIcon(
                resourceKinds.entries
                        .where((e) => e.value == widget.resource)
                        .firstOrNull
                        ?.key ??
                    (widget.resource == 'treatments'
                        ? CareKind.medication
                        : CareKind.note),
                resource: widget.resource,
                size: 24,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.id == null
                      ? widget.title
                      : '${l.editRecord} · ${widget.title}',
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (fields == null && error == null)
                  const LinearProgressIndicator(),
                if (error != null) Text(apiErrorMessage(error!, l)),
                if (fields == null && error != null || uncertain)
                  TextButton(
                    onPressed: saving ? null : load,
                    child: Text(l.refresh),
                  ),
                if (fields != null) ...[
                  for (final f in fields!)
                    if (journalFieldVisible(
                          f['name'] as String,
                          currentValues,
                        ) &&
                        (widget.resource != 'treatments' ||
                            treatmentFieldVisible(
                              f['name'] as String,
                              currentValues,
                            )) &&
                        !(widget.resource == 'changes' &&
                            f['name'] == 'solid' &&
                            fields!.any(
                              (entry) =>
                                  entry['name'] == 'wet' &&
                                  entry['disabled'] != true,
                            )) &&
                        !advanced.contains(f) &&
                        f['name'] != 'child' &&
                        f['type'] != 'hidden' &&
                        f['type'] != 'file' &&
                        f['disabled'] != true)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: AbsorbPointer(
                          absorbing: saving || uncertain,
                          child: field(f),
                        ),
                      ),
                  if (advanced.isNotEmpty)
                    ExpansionTile(
                      key: ValueKey('record-details-$revision'),
                      title: Text(advanced.map((f) => f['label']).join(' · ')),
                      initiallyExpanded: advanced.any(
                        (f) => (f['value'] ?? '') != '',
                      ),
                      maintainState: true,
                      children: [
                        for (final f in advanced)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: AbsorbPointer(
                              absorbing: saving || uncertain,
                              child: field(f),
                            ),
                          ),
                      ],
                    ),
                  FilledButton(
                    key: const Key('journal-save-edit'),
                    onPressed:
                        saving ||
                            uncertain ||
                            (changes.isEmpty && widget.id != null)
                        ? null
                        : () {
                            if (formKey.currentState!.validate()) save();
                          },
                    child: Text(l.save),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
