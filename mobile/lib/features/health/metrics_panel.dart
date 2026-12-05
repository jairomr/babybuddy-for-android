import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/adaptive_layout.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../care/api_care_store.dart';
import 'health_editor.dart';
import 'health_history.dart';
import 'health_kind.dart';
import 'health_store.dart';

class MetricsPanel extends StatefulWidget {
  const MetricsPanel({super.key, required this.care});
  final ApiCareStore care;
  @override
  State<MetricsPanel> createState() => _MetricsPanelState();
}

class _MetricsPanelState extends State<MetricsPanel>
    with WidgetsBindingObserver {
  late final HealthCatalog store;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store = HealthCatalog(widget.care.api, widget.care.childId)
      ..addListener(changed);
    store.reload();
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) store.reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(changed);
    store.dispose();
    super.dispose();
  }

  Future<void> record(HealthKind kind) async {
    final care = widget.care;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => HealthEditor(
          store: HealthRecordStore(
            care.api,
            care.childId,
            kind,
            storage: care.storage,
            clock: () => care.serverNow,
          ),
          childName: care.childNames[care.childId] ?? '',
        ),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            care.hasPendingWrites
                ? AppLocalizations.of(context)!.offlineSaved
                : AppLocalizations.of(context)!.savedOnServer,
          ),
        ),
      );
      await store.reload();
      try {
        await care.reload();
      } catch (_) {
        /* The new record is already confirmed. */
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.healthMetrics,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              onPressed: store.loading ? null : store.reload,
              tooltip: l.careRetry,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        Text(l.healthMetricsHint),
        const SizedBox(height: 16),
        if (store.loading) const LinearProgressIndicator(),
        if (store.error != null) Text(apiErrorMessage(store.error!, l)),
        if (store.ready &&
            !HealthKind.values.any(
              (k) =>
                  k.isMetric && (store.can(k, 'view') || store.can(k, 'add')),
            ))
          Text(l.featureUnavailable),
        AdaptiveCards(
          children: [
            for (final kind in HealthKind.values.where((k) => k.isMetric))
              if (store.can(kind, 'view') || store.can(kind, 'add'))
                Card(
                  key: Key('metric-${kind.resource}'),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: !store.can(kind, 'view')
                        ? null
                        : () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HealthHistoryScreen(
                                onChanged: () async {
                                  await store.reload();
                                  if (mounted) await widget.care.reload();
                                },
                                store: HealthHistoryStore(
                                  store.api,
                                  store.childId,
                                  kind,
                                  storage: widget.care.storage,
                                ),
                                childName:
                                    widget.care.childNames[store.childId] ?? '',
                              ),
                            ),
                          ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                kind.icon,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  kind.label(l),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (store.latest[kind.resource] case final row?) ...[
                            Text(
                              healthValue(row),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            Builder(
                              builder: (context) {
                                final at = DateTime.parse(row['at'] as String);
                                return Text(
                                  (row['at'] as String).contains('T')
                                      ? DateFormat.yMd(
                                          locale,
                                        ).add_Hm().format(at.toLocal())
                                      : DateFormat.yMd(locale).format(at),
                                );
                              },
                            ),
                          ] else if (!store.loading &&
                              store.failures[kind.resource] == null)
                            Text(
                              store.can(kind, 'view')
                                  ? l.summaryNoRecord
                                  : l.permissionError,
                            ),
                          if (store.failures[kind.resource] case final failure?)
                            Text(apiErrorMessage(failure, l)),
                          if (store.can(kind, 'add')) ...[
                            const SizedBox(height: 12),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: OutlinedButton.icon(
                                key: Key('register-${kind.resource}'),
                                onPressed: () => record(kind),
                                icon: const Icon(Icons.add, size: 18),
                                label: Text(l.healthRegister),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}
