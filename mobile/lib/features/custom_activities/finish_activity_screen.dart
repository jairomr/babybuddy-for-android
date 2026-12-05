import '../../core/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_error_message.dart';
import '../../core/network/babybuddy_api.dart';
import '../../l10n/app_localizations.dart';
import 'activity_store.dart';

String answerLabel(
  Map<String, dynamic> field,
  dynamic value,
  AppLocalizations l,
) {
  if (value is bool) return value ? l.activityYes : l.activityNo;
  if (field['kind'] == 'choice') {
    return '${activityRows(field['options']).where((o) => o['id'] == value).firstOrNull?['label'] ?? value}';
  }
  if (field['kind'] == 'number') {
    final n = num.tryParse('$value');
    if (n != null) return NumberFormat.decimalPattern(l.localeName).format(n);
  }
  return '$value';
}

class FinishActivityScreen extends StatefulWidget {
  const FinishActivityScreen({
    super.key,
    required this.store,
    required this.row,
  });
  final ActivityStore store;
  final Map<String, dynamic> row;
  @override
  State<FinishActivityScreen> createState() => _FinishActivityScreenState();
}

class _FinishActivityScreenState extends State<FinishActivityScreen> {
  final form = GlobalKey<FormState>();
  Map<String, dynamic>? draft;
  Object? error;
  bool saving = false;
  Future<void> queue = Future.value();
  AppLocalizations get l => AppLocalizations.of(context)!;
  bool get locked => saving || draft?['submitted'] == true;
  Map<String, dynamic> get answers => draft!['answers'] as Map<String, dynamic>;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final value = await widget.store.finishDraft(widget.row);
      if (mounted) setState(() => draft = value);
    } catch (e) {
      if (mounted) setState(() => error = e);
    }
  }

  void persist() {
    final copy = Map<String, dynamic>.from(draft!)
      ..['answers'] = Map<String, dynamic>.from(answers);
    queue = queue
        .then((_) => widget.store.persistFinish(widget.row['id'] as int, copy))
        .catchError((Object e) {
          if (mounted) setState(() => error = e);
        });
  }

  void answer(String key, dynamic value) {
    setState(() => answers[key] = value);
    persist();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    for (final field in activityRows(widget.row['fields'])) {
      final value = answers[field['id']];
      if (field['required'] == true &&
          (value == null || '$value'.trim().isEmpty)) {
        setState(() => error = const ApiException(422));
        return;
      }
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await queue;
      await widget.store.finish(widget.row['id'] as int, draft!);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e;
          draft!['submitted'] = e is ApiException && e.uncertain;
        });
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(l.finish)),
    bottomNavigationBar: draft == null
        ? null
        : SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: saving ? null : save,
                child: Text(draft!['submitted'] == true ? l.careRetry : l.save),
              ),
            ),
          ),
    body: ReadingWidth(
      maxWidth: 840,
      child: draft == null
          ? Center(
              child: error == null
                  ? const CircularProgressIndicator()
                  : TextButton(onPressed: load, child: Text(l.careRetry)),
            )
          : Form(
              key: form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.row['name'] as String,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(l.activityFinishHint),
                  Text(
                    DateFormat.yMd(l.localeName).add_Hms().format(
                      DateTime.parse(draft!['ended_at'] as String).toLocal(),
                    ),
                  ),
                  if (error != null)
                    Text(
                      apiErrorMessage(error!, l),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  if (draft!['submitted'] == true) Text(l.activityRetryHint),
                  for (final field in activityRows(widget.row['fields'])) ...[
                    if (['boolean', 'choice'].contains(field['kind'])) ...[
                      Text(field['label'] as String),
                      Wrap(
                        runSpacing: 8,
                        spacing: 8,
                        children: [
                          for (final option
                              in field['kind'] == 'boolean'
                                  ? [
                                      {'id': true, 'label': l.activityYes},
                                      {'id': false, 'label': l.activityNo},
                                    ]
                                  : activityRows(field['options']))
                            ChoiceChip(
                              label: Text(option['label'] as String),
                              selected: answers[field['id']] == option['id'],
                              onSelected: locked
                                  ? null
                                  : (_) => answer(
                                      field['id'] as String,
                                      option['id'],
                                    ),
                            ),
                          if (field['required'] != true)
                            TextButton(
                              onPressed: locked
                                  ? null
                                  : () => answer(field['id'] as String, null),
                              child: Text(l.activityClear),
                            ),
                        ],
                      ),
                    ] else
                      TextFormField(
                        initialValue: '${answers[field['id']] ?? ''}',
                        enabled: !locked,
                        maxLines: field['kind'] == 'multiline' ? 3 : 1,
                        keyboardType: field['kind'] == 'number'
                            ? const TextInputType.numberWithOptions(
                                decimal: true,
                                signed: true,
                              )
                            : TextInputType.text,
                        decoration: InputDecoration(
                          labelText: field['label'] as String,
                        ),
                        validator: (v) {
                          if (field['required'] == true &&
                              (v == null || v.trim().isEmpty)) {
                            return l.requiredField;
                          }
                          if (field['kind'] == 'number' &&
                              v != null &&
                              v.isNotEmpty) {
                            final value = num.tryParse(v.replaceAll(',', '.'));
                            if (value == null || !value.isFinite) {
                              return l.careNumberInvalid;
                            }
                          }
                          return null;
                        },
                        onChanged: (v) => answer(
                          field['id'] as String,
                          field['kind'] == 'number'
                              ? v.replaceAll(',', '.')
                              : v,
                        ),
                      ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    initialValue: draft!['notes'] as String,
                    enabled: !locked,
                    maxLines: 3,
                    decoration: InputDecoration(labelText: l.notes),
                    onChanged: (v) {
                      draft!['notes'] = v;
                      persist();
                    },
                  ),
                ],
              ),
            ),
    ),
  );
}
