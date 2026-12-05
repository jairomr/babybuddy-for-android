import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'reminder_service.dart';

class CountdownReminderStatus extends StatefulWidget {
  const CountdownReminderStatus({
    super.key,
    required this.service,
    this.readyText,
    this.offText,
  });
  final String? readyText, offText;
  final ReminderService service;
  @override
  State<CountdownReminderStatus> createState() =>
      _CountdownReminderStatusState();
}

class _CountdownReminderStatusState extends State<CountdownReminderStatus>
    with WidgetsBindingObserver {
  Map<String, dynamic>? status;
  bool busy = false;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    try {
      final next = await widget.service.status();
      if (mounted) {
        setState(() {
          status = next;
          failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  Future<void> configure(String action) async {
    setState(() => busy = true);
    try {
      if (action == 'enable') {
        await widget.service.setEnabled(true);
      } else {
        await ReminderService.channel.invokeMethod<void>(action);
      }
      await refresh();
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (!ReminderService.supported) return Text(l.featureUnavailable);
    if (status == null && !failed) return const SizedBox.shrink();
    final enabled = status?['enabled'] == true;
    final allowed = status?['allowed'] == true;
    final exact = status?['exact'] == true;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              enabled && allowed
                  ? (widget.readyText ?? l.countdownNotificationReady)
                  : (widget.offText ?? l.countdownNotificationOff),
            ),
            if (failed || widget.service.error != null)
              Text(l.reminderSyncFailed),
            if (!enabled)
              TextButton(
                onPressed: busy ? null : () => configure('enable'),
                child: Text(l.enableNotifications),
              ),
            if (!allowed)
              TextButton(
                onPressed: busy
                    ? null
                    : () => configure('notificationSettings'),
                child: Text(l.notificationSettings),
              ),
            if (!exact) ...[
              Text(l.exactAlarmHint),
              TextButton(
                onPressed: busy ? null : () => configure('exactSettings'),
                child: Text(l.allowExactAlarms),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
