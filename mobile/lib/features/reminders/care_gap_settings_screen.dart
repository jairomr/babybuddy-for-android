import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'reminder_service.dart';
import 'countdown_reminder_status.dart';

class CareGapSettingsScreen extends StatefulWidget {
  const CareGapSettingsScreen({
    super.key,
    required this.service,
    required this.childId,
    required this.childName,
  });
  final ReminderService service;
  final String childId, childName;
  @override
  State<CareGapSettingsScreen> createState() => _CareGapSettingsScreenState();
}

class _CareGapSettingsScreenState extends State<CareGapSettingsScreen> {
  final form = GlobalKey<FormState>();
  final feeding = TextEditingController(), diaper = TextEditingController();
  final feedingHours = TextEditingController(),
      diaperHours = TextEditingController();
  int? interval(TextEditingController hours, TextEditingController minutes) {
    if (hours.text.trim().isEmpty && minutes.text.trim().isEmpty) return null;
    final h = int.tryParse(hours.text.trim().isEmpty ? '0' : hours.text.trim());
    final m = int.tryParse(
      minutes.text.trim().isEmpty ? '0' : minutes.text.trim(),
    );
    if (h == null || m == null || h < 0 || m < 0 || m > 59) return null;
    return h * 60 + m;
  }

  void restoreInterval(
    int? value,
    TextEditingController hours,
    TextEditingController minutes,
  ) {
    hours.text = value == null ? '' : '${value ~/ 60}';
    minutes.text = value == null ? '' : '${value % 60}';
  }

  bool feedingEnabled = false,
      diaperEnabled = false,
      loading = true,
      saving = false;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final all = await widget.service.gaps.read();
      if (!mounted) return;
      final row = all[widget.childId] as Map? ?? {};
      setState(() {
        feedingEnabled = row['feedingEnabled'] == true;
        diaperEnabled = row['diaperEnabled'] == true;
        restoreInterval(row['feedingMinutes'] as int?, feedingHours, feeding);
        restoreInterval(row['diaperMinutes'] as int?, diaperHours, diaper);
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    feedingHours.dispose();
    diaperHours.dispose();
    feeding.dispose();
    diaper.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      saving = true;
      failed = false;
    });
    try {
      await widget.service.configureGaps(widget.childId, {
        'name': widget.childName,
        'feedingEnabled': feedingEnabled,
        'feedingMinutes': interval(feedingHours, feeding),
        'diaperEnabled': diaperEnabled,
        'diaperMinutes': interval(diaperHours, diaper),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.gapSaved)),
        );
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    Widget setting(
      String kind,
      String title,
      String hint,
      bool enabled,
      TextEditingController hours,
      TextEditingController controller,
      ValueChanged<bool> onChanged,
    ) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              key: Key('$kind-enabled'),
              title: Text(title),
              value: enabled,
              onChanged: saving ? null : onChanged,
            ),
            Text(hint),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    key: Key('$kind-hours'),
                    controller: hours,
                    enabled: !saving,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l.gapHours),
                    validator: (value) {
                      if (!enabled) return null;
                      final h = int.tryParse(
                        value?.trim().isEmpty == true
                            ? '0'
                            : value?.trim() ?? '0',
                      );
                      return h == null || h < 0 || h > 8760
                          ? l.gapInvalidHours
                          : null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    key: Key('$kind-minutes'),
                    controller: controller,
                    enabled: !saving,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l.gapMinutes),
                    validator: (value) {
                      if (!enabled) return null;
                      final m = int.tryParse(
                        value?.trim().isEmpty == true
                            ? '0'
                            : value?.trim() ?? '0',
                      );
                      if (m == null || m < 0 || m > 59) {
                        return l.gapInvalidMinutes;
                      }
                      final total = interval(hours, controller);
                      return total == null || total < 1 || total > 525600
                          ? l.gapInvalid
                          : null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.gapTitle)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: form,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.childName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(l.gapHint),
                    setting(
                      'feeding',
                      l.summaryFeedings,
                      l.gapFeedingHint,
                      feedingEnabled,
                      feedingHours,
                      feeding,
                      (value) => setState(() => feedingEnabled = value),
                    ),
                    setting(
                      'diaper',
                      l.summaryDiapers,
                      l.gapDiaperHint,
                      diaperEnabled,
                      diaperHours,
                      diaper,
                      (value) => setState(() => diaperEnabled = value),
                    ),
                    Text(l.gapSyncHint),
                    if (failed)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          l.gapFailed,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: saving ? null : save,
                      child: Text(saving ? l.gapSaving : l.gapSave),
                    ),
                    CountdownReminderStatus(
                      key: ValueKey(saving),
                      service: widget.service,
                      readyText: l.gapReady,
                      offText: l.gapOff,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
