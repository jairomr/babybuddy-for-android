import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../care/journal_record_editor.dart';
import 'dose_card.dart';
import 'treatment_store.dart';

class TreatmentScreen extends StatefulWidget {
  const TreatmentScreen({super.key, required this.store});
  final TreatmentStore store;
  @override
  State<TreatmentScreen> createState() => _TreatmentScreenState();
}

class _TreatmentScreenState extends State<TreatmentScreen> {
  bool loading = true, busy = false;
  Object? error;
  AppLocalizations get l => AppLocalizations.of(context)!;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await widget.store.load();
    } catch (e) {
      if (mounted) error = e;
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> edit([Map<String, dynamic>? item]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JournalRecordEditor(
          api: widget.store.care.api,
          resource: 'treatments',
          id: item?['id'] as int?,
          child: widget.store.care.childId,
          title: item?['name'] as String? ?? l.newTreatment,
        ),
      ),
    );
    try {
      await widget.store.care.reload();
      if (mounted) await load();
    } catch (e) {
      if (mounted) setState(() => error = e);
    }
  }

  Future<void> toggleActive(Map<String, dynamic> item) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.store.activate(item);
    } catch (e) {
      if (mounted) error = e;
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Scaffold(
      appBar: AppBar(title: Text(l.treatments)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (loading) const LinearProgressIndicator(),
          if (error != null) ...[
            Text(apiErrorMessage(error!, l)),
            TextButton(onPressed: busy ? null : load, child: Text(l.refresh)),
          ],
          if (widget.store.canAdd)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FilledButton.icon(
                onPressed: busy ? null : () => edit(),
                icon: const Icon(Icons.add),
                label: Text(l.newTreatment),
              ),
            ),
          for (final item in widget.store.items)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'] as String,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(item['detail'] as String),
                    Text(
                      item['active'] == true
                          ? l.activeTreatment
                          : l.inactiveTreatment,
                    ),
                    if (item['mode'] == 'manual') Text(l.recordOnlyTreatment),
                    if (item['mode'] == 'when_needed') Text(l.asNeededReminder),
                    Text(
                      item['end'] == null
                          ? l.noEndDate
                          : DateFormat.yMd(locale).add_Hm().format(
                              DateTime.parse(item['end'] as String).toLocal(),
                            ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (item['can_change'] == true) ...[
                          OutlinedButton(
                            onPressed: busy ? null : () => toggleActive(item),
                            child: Text(
                              item['active'] == true
                                  ? l.deactivateTreatment
                                  : l.activateTreatment,
                            ),
                          ),
                          TextButton(
                            onPressed: busy ? null : () => edit(item),
                            child: Text(l.editRecord),
                          ),
                        ],
                        if (item['can_record'] == true)
                          FilledButton(
                            onPressed: busy
                                ? null
                                : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => Scaffold(
                                        appBar: AppBar(
                                          title: Text(item['name'] as String),
                                        ),
                                        body: SingleChildScrollView(
                                          child: DoseCard(
                                            dose: widget.store.dose(item),
                                            store: widget.store.care,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                            child: Text(l.givenNow),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
