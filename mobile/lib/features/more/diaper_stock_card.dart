import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/care_icon.dart';
import '../care/care_store.dart';
import '../../core/network/api_error_message.dart';
import '../../core/network/babybuddy_api.dart';
import '../../l10n/app_localizations.dart';
import 'diaper_inventory_screen.dart';
import 'more_store.dart';
import 'diaper_size_forecast.dart';

/// Stock and forecast are authoritative server values, never local estimates.
class DiaperStockCard extends StatefulWidget {
  const DiaperStockCard({
    super.key,
    required this.api,
    required this.childId,
    this.refreshKey,
  });
  final BabyBuddyApi api;
  final String childId;
  final Object? refreshKey;

  @override
  State<DiaperStockCard> createState() => _DiaperStockCardState();
}

class _DiaperStockCardState extends State<DiaperStockCard> {
  late MoreStore store;
  void bind() {
    store = MoreStore(
      widget.api,
      widget.childId,
      'children/${widget.childId}/diaper-inventory/',
    )..addListener(changed);
    store.load();
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    bind();
  }

  @override
  void didUpdateWidget(covariant DiaperStockCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.childId != widget.childId || oldWidget.api != widget.api) {
      store.removeListener(changed);
      store.dispose();
      bind();
    } else if (oldWidget.refreshKey != widget.refreshKey) {
      store.load();
    }
  }

  @override
  void dispose() {
    store.removeListener(changed);
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 1;
    String n(dynamic value) => value is num ? number.format(value) : '—';
    final d = store.data;
    final size = (d?['sizes'] as List? ?? [])
        .where((s) => s['id'] == d?['current_size'])
        .firstOrNull;
    final configured = d?['current_size'] != null;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final low = d?['status'] == 'low' || d?['status'] == 'empty';
    return Card(
      key: const Key('care-diaper-stock'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: CareIcon(
                      CareKind.diaper,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.diaperStock,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (configured)
                  Text(
                    n(d!['available']),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            if (configured)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(l.currentStock, style: theme.textTheme.bodySmall),
              ),
            const Divider(height: 24),
            if (store.busy) const LinearProgressIndicator(),
            if (store.error != null) Text(apiErrorMessage(store.error!, l)),
            if (d != null) ...[
              if (configured) ...[
                Text('${l.diaperSize}: ${size?['label'] ?? '—'}'),
                Text('${l.dailyConsumption}: ${n(d['daily_average'])}'),
                if (d['sufficient_data'] == true) ...[
                  Text(l.stockDaysRemaining, style: theme.textTheme.bodySmall),
                  Text(
                    n(d['days_remaining']),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: low ? colors.error : colors.primary,
                    ),
                  ),
                  if (d['estimated_end'] != null)
                    Text(
                      '${l.stockEstimatedEnd}: ${DateFormat.yMd(locale).format(DateTime.parse(d['estimated_end']).toLocal())}',
                    ),
                ] else
                  Text(l.stockInsufficientData),
                if ((d['alert_message'] ?? '') != '') Text(d['alert_message']),
                if (d['size_forecast'] is Map)
                  DiaperSizeForecast(
                    data: d['size_forecast'] as Map,
                    sizes: d['sizes'] as List? ?? [],
                    currentSize: d['current_size'] as String?,
                  ),
              ] else
                Text(l.inventorySettings),
            ],
            TextButton.icon(
              key: const Key('open-care-diaper-stock'),
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => DiaperInventoryScreen(
                      api: widget.api,
                      childId: widget.childId,
                    ),
                  ),
                );
                if (mounted) await store.load();
              },
              icon: const Icon(Icons.inventory_2_outlined),
              label: Text(l.diaperStock),
            ),
          ],
        ),
      ),
    );
  }
}
