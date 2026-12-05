import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';
import '../network/api_error_message.dart';
import '../network/babybuddy_api.dart';
import 'offline_client.dart';
import 'offline_projection.dart';

class OfflineStatus extends StatelessWidget {
  const OfflineStatus({
    super.key,
    required this.client,
    required this.onSync,
    this.onEdit,
  });
  final OfflineClient client;
  final Future<void> Function() onSync;
  final Future<void> Function(Map<String, dynamic>)? onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: client,
      builder: (context, _) {
        final label = client.authenticationRequired
            ? l.sessionExpired
            : client.disconnected
            ? l.offlineMode
            : client.pending.isEmpty
            ? l.offlineData
            : l.offlinePending;
        return TextButton.icon(
          icon: Icon(
            client.disconnected
                ? Icons.cloud_off_outlined
                : Icons.cloud_upload_outlined,
            size: 18,
          ),
          label: Text(
            '$label · ${client.pending.length}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (context) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * .65,
                  child: ListenableBuilder(
                    listenable: client,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l.offlineData,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Text(l.offlineDataHint),
                        if (client.lastSync != null)
                          Text(
                            '${l.offlineLastSync}: ${DateFormat.yMd().add_Hm().format(client.lastSync!.toLocal())}',
                          ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.separated(
                            itemCount: client.pending.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (context, index) {
                              final operation = client.pending[index];
                              final value = operationValues(operation);
                              final notes =
                                  value['notes'] ?? value['note'] ?? '';
                              final error = operation['error'] as int?;
                              final rejected = [
                                'failed',
                                'conflict',
                              ].contains(operation['state']);
                              return ListTile(
                                leading: Icon(
                                  error != null && error > 0 && error < 500
                                      ? Icons.error_outline
                                      : Icons.schedule,
                                ),
                                title: Text(
                                  '${offlineOperationTitle(operation['path'] as String, l)} · ${DateFormat.yMd().add_Hm().format(DateTime.parse(operation['created_at'] as String).toLocal())}',
                                ),
                                subtitle: Text(
                                  '${error != null && error > 0 ? apiErrorMessage(ApiException(error), l) : l.offlinePending}${notes == '' ? '' : '\n$notes'}',
                                ),
                                trailing: rejected
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (onEdit != null &&
                                              RegExp(
                                                r'^workspace/resources/[^/]+/(\d+/)?$',
                                              ).hasMatch(
                                                operation['path'] as String,
                                              ))
                                            IconButton(
                                              tooltip: l.editRecord,
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                              ),
                                              onPressed: () =>
                                                  onEdit!(operation),
                                            ),
                                          IconButton(
                                            tooltip: l.offlineDismiss,
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            onPressed: () async {
                                              final confirmed =
                                                  await showDialog<bool>(
                                                    context: context,
                                                    builder: (context) =>
                                                        AlertDialog(
                                                          title: Text(
                                                            l.offlineDismiss,
                                                          ),
                                                          content: Text(
                                                            l.offlineDismissHint,
                                                          ),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                    context,
                                                                    false,
                                                                  ),
                                                              child: Text(
                                                                l.cancel,
                                                              ),
                                                            ),
                                                            FilledButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                    context,
                                                                    true,
                                                                  ),
                                                              child: Text(
                                                                l.offlineDismiss,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                  );
                                              if (confirmed == true) {
                                                try {
                                                  await client.dismissRejected(
                                                    operation['id'] as int,
                                                  );
                                                } catch (error) {
                                                  if (context.mounted) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          apiErrorMessage(
                                                            error,
                                                            l,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      )
                                    : null,
                              );
                            },
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () async {
                            try {
                              await onSync();
                            } catch (error) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(apiErrorMessage(error, l)),
                                  ),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.sync),
                          label: Text(l.offlineSyncNow),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String offlineOperationTitle(String path, AppLocalizations l) {
  final resource = path.startsWith('workspace/resources/')
      ? path.split('/')[2]
      : path.split('/').first;
  return switch (resource) {
    'feedings' => l.feeding,
    'changes' => l.diaper,
    'sleep' => l.sleep,
    'pumping' => l.pumping,
    'tummy-times' => l.tummyTime,
    'notes' => l.note,
    'baths' => l.bath,
    'events' => l.eventsTitle,
    'treatments' || 'medication' => l.medications,
    'weight' => l.healthWeight,
    'height' => l.healthHeight,
    'incidents' => l.healthIncident,
    'children' => l.childProfile,
    _ => l.activitiesTab,
  };
}
