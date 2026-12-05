import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../session/session_storage.dart';
import 'reminder_service.dart';

Future<void> offerReminders(
  BuildContext context,
  ReminderService reminders,
  SessionStorage storage,
) async {
  if (!ReminderService.supported) return;
  const key = 'reminder-permission-offered-v1';
  try {
    if (await storage.read(key) != null) return;
    final status = await reminders.status();
    if (!context.mounted || status['enabled'] == true) return;
    final l = AppLocalizations.of(context)!;
    final enable = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        actionsOverflowButtonSpacing: 8,
        title: Text(l.enableReminderTitle),
        content: Text('${l.reminderTiming}\n\n${l.reminderSyncHint}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.enableNotifications),
          ),
        ],
      ),
    );
    if (enable == null) return;
    await storage.write(key, {'offered': true});
    if (!enable) return;
    await reminders.setEnabled(true);
    final result = await reminders.status();
    if (!context.mounted) return;
    if (result['allowed'] != true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.notificationsBlocked)));
    }
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.reminderSyncFailed)),
    );
  }
}
