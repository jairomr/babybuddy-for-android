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
  Map<String, dynamic> settings = {};
  bool loading = true, failed = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      await widget.service.refreshProfiles();
      await widget.service.sync();
      final all = await widget.service.gaps.read();
      if (mounted) {
        setState(
          () => settings = Map<String, dynamic>.from(
            all[widget.childId] as Map? ?? {},
          ),
        );
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    String interval(String kind) {
      final minutes = settings['${kind}Minutes'] as num?;
      return minutes == null
          ? l.gapProfileDisabled
          : l.gapProfileMinutes(minutes.toString());
    }

    Widget setting(String title, String value, String hint) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(value),
            const SizedBox(height: 8),
            Text(hint),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.gapTitle),
        actions: [
          IconButton(
            onPressed: loading ? null : load,
            tooltip: l.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                  const SizedBox(height: 12),
                  if (failed)
                    Text(
                      l.gapFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    )
                  else ...[
                    setting(
                      l.summaryFeedings,
                      interval('feeding'),
                      l.gapFeedingHint,
                    ),
                    setting(
                      l.summaryDiapers,
                      settings['diaperDailyTarget'] != null
                          ? l.gapProfileTarget(
                              '${settings['diaperDailyTarget']}',
                            )
                          : interval('diaper'),
                      l.gapDiaperHint,
                    ),
                  ],
                  Text(l.gapSyncHint),
                  CountdownReminderStatus(
                    service: widget.service,
                    readyText: l.gapReady,
                    offText: l.gapOff,
                  ),
                ],
              ),
            ),
    );
  }
}
