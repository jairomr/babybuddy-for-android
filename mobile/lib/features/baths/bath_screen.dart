import '../../core/adaptive_layout.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';
import '../../core/network/api_error_message.dart';
import '../summary/summary_panel.dart';
import 'bath_store.dart';

class BathScreen extends StatefulWidget {
  const BathScreen({super.key, required this.store, required this.childName});
  final BathStore store;
  final String childName;
  @override
  State<BathScreen> createState() => _BathScreenState();
}

class _BathScreenState extends State<BathScreen> with WidgetsBindingObserver {
  BathStore get store => widget.store;
  final notes = TextEditingController();
  Timer? ticker;
  bool ready = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.addListener(changed);
    store.initialize().then((_) {
      if (mounted) {
        notes.text = store.notes;
        setState(() => ready = true);
      }
    });
    ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) store.history(store.page);
  }

  @override
  void dispose() {
    ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(changed);
    store.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> pickTime() async {
    final initial = (store.occurredAt ?? store.now).toLocal();
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: store.now.toLocal(),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time != null) {
      store.update(
        time: DateTime(day.year, day.month, day.day, time.hour, time.minute),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String date(DateTime time) =>
        DateFormat.yMd(locale).add_Hm().format(time.toLocal());
    return Scaffold(
      appBar: AppBar(title: Text('${l.bath} · ${widget.childName}')),
      body: ReadingWidth(
        maxWidth: 840,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (store.loading) const LinearProgressIndicator(),
            if (store.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  apiErrorMessage(store.error!, l),
                  key: const Key('bath-error'),
                ),
              ),
            if (!ready || store.error != null)
              TextButton(
                onPressed: store.loading
                    ? null
                    : () async {
                        await store.initialize();
                        if (mounted) {
                          notes.text = store.notes;
                          setState(() => ready = true);
                        }
                      },
                child: Text(l.careRetry),
              ),
            if (ready && !store.supported) Text(l.featureUnavailable),
            if (ready && store.canAdd) ...[
              OutlinedButton.icon(
                key: const Key('bath-time'),
                onPressed: store.saving || store.uncertain ? null : pickTime,
                icon: const Icon(Icons.schedule),
                label: Text(
                  '${l.bathTime}: ${date(store.occurredAt ?? store.now)}',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('bath-notes'),
                controller: notes,
                enabled: !store.saving && !store.uncertain,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.bathNotes),
                onChanged: (value) => store.update(text: value),
              ),
              if (store.uncertain) ...[
                Text(l.bathUncertain),
                TextButton(
                  onPressed: store.saving
                      ? null
                      : () => store.acknowledgeMissing(),
                  child: Text(l.bathChecked),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('save-bath'),
                onPressed: store.saving || store.loading || store.uncertain
                    ? null
                    : () async {
                        final saved = await store.save();
                        if (saved && context.mounted) {
                          notes.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l.bathRecorded)),
                          );
                        }
                      },
                icon: const Icon(Icons.check),
                label: Text(l.save),
              ),
            ],
            if (store.canView) ...[
              const SizedBox(height: 24),
              Text(l.lastBath, style: Theme.of(context).textTheme.titleMedium),
              if (store.latestAt == null)
                Text(l.bathEmpty)
              else ...[
                Text(date(store.latestAt!)),
                Text(
                  '${l.bathSince}: ${summaryDuration(store.now.difference(store.latestAt!), l)}',
                ),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.bathHistory,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: store.loading || store.saving
                        ? null
                        : () => store.history(store.page),
                    tooltip: l.careRetry,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              for (final row in store.rows)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.bathtub_outlined),
                    title: Text(date(DateTime.parse(row['at'] as String))),
                    subtitle: row['notes'] == ''
                        ? null
                        : Text(row['notes'] as String),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: store.loading || store.page <= 1
                        ? null
                        : () => store.history(store.page - 1),
                    child: Text(l.bathPrevious),
                  ),
                  TextButton(
                    onPressed:
                        store.loading ||
                            store.page * store.pageSize >= store.total
                        ? null
                        : () => store.history(store.page + 1),
                    child: Text(l.bathNext),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
