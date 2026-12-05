import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/adaptive_layout.dart';
import '../../core/network/api_error_message.dart';
import '../../core/platform_browser.dart';
import '../../l10n/app_localizations.dart';
import 'health_chart.dart';
import 'health_editor.dart';
import 'health_kind.dart';
import 'health_store.dart';

class HealthHistoryScreen extends StatelessWidget {
  const HealthHistoryScreen({
    super.key,
    required this.store,
    required this.childName,
    this.onChanged,
  });
  final HealthHistoryStore store;
  final String childName;
  final Future<void> Function()? onChanged;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(store.kind.label(AppLocalizations.of(context)!)),
    ),
    body: ReadingWidth(
      maxWidth: 840,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(childName, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          HealthHistoryPanel(
            store: store,
            childName: childName,
            onChanged: onChanged,
          ),
        ],
      ),
    ),
  );
}

class HealthHistoryPanel extends StatefulWidget {
  const HealthHistoryPanel({
    super.key,
    required this.store,
    this.childName,
    this.onChanged,
  });
  final HealthHistoryStore store;
  final String? childName;
  final Future<void> Function()? onChanged;
  @override
  State<HealthHistoryPanel> createState() => _HealthHistoryPanelState();
}

class _HealthHistoryPanelState extends State<HealthHistoryPanel>
    with WidgetsBindingObserver {
  late final HealthHistoryStore store;
  @override
  void initState() {
    super.initState();
    store = widget.store;
    WidgetsBinding.instance.addObserver(this);
    store.addListener(changed);
    store.reload();
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) store.reload(store.page);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(changed);
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (store.loading) const LinearProgressIndicator(),
        if (store.error != null) Text(apiErrorMessage(store.error!, l)),
        if (store.chartError != null)
          Text(apiErrorMessage(store.chartError!, l)),
        if (store.figure != null) HealthChart(figure: store.figure!),
        Row(
          children: [
            Expanded(
              child: Text(
                l.history,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              onPressed: store.loading ? null : () => store.reload(store.page),
              tooltip: l.careRetry,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (!store.loading && store.error == null && store.rows.isEmpty)
          Text(l.summaryNoRecord),
        for (final row in store.rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      healthValue(row),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Builder(
                      builder: (context) {
                        final at = DateTime.parse(row['at'] as String);
                        // Calendar dates are not UTC instants. Weight may include an optional local time.
                        final hasTime = (row['at'] as String).contains('T');
                        return Text(
                          hasTime
                              ? DateFormat.yMd(
                                  locale,
                                ).add_Hm().format(at.toLocal())
                              : DateFormat.yMd(locale).format(at),
                        );
                      },
                    ),
                    if ('${row['notes'] ?? ''}'.isNotEmpty)
                      Text('${row['notes']}'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (row['can_change'] == true)
                          TextButton(
                            key: ValueKey(
                              'edit-${store.kind.resource}-${row['id']}',
                            ),
                            onPressed: () async {
                              final saved = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HealthEditor(
                                    childName:
                                        widget.childName ??
                                        '${row['child'] ?? ''}',
                                    store: HealthRecordStore(
                                      store.api,
                                      store.childId,
                                      store.kind,
                                      recordId: row['id'] as int,
                                      storage: store.storage,
                                      recordTime: DateTime.tryParse(
                                        '${row['at']}',
                                      ),
                                    ),
                                  ),
                                ),
                              );
                              if (saved == true && mounted) {
                                await store.reload(store.page);
                                if (mounted) await widget.onChanged?.call();
                              }
                            },
                            child: Text(l.editRecord),
                          ),
                        TextButton.icon(
                          onPressed: () async {
                            try {
                              await PlatformBrowser.open(
                                store.api.base.toString(),
                                recordId: '${store.kind.resource}:${row['id']}',
                              );
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l.browserError)),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: Text(l.openRecordPlatform),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        Wrap(
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          children: [
            TextButton(
              onPressed: store.loading || store.page <= 1
                  ? null
                  : () => store.reload(store.page - 1),
              child: Text(l.bathPrevious),
            ),
            TextButton(
              onPressed:
                  store.loading || store.page * store.pageSize >= store.total
                  ? null
                  : () => store.reload(store.page + 1),
              child: Text(l.bathNext),
            ),
          ],
        ),
      ],
    );
  }
}
