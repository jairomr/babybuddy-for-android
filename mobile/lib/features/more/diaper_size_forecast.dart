import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';

/// Presents the authorized server projection without calculating growth locally.
class DiaperSizeForecast extends StatelessWidget {
  const DiaperSizeForecast({
    super.key,
    required this.data,
    required this.sizes,
    this.currentSize,
  });
  final Map data;
  final List sizes;
  final String? currentSize;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 2;
    String n(dynamic value) => value is num ? number.format(value) : '—';
    String day(dynamic value) {
      final date = DateTime.tryParse('$value');
      return date == null ? '—' : DateFormat.yMd(locale).format(date);
    }

    final reference = data['reference'] as Map?;
    final range = reference?['min_kg'] == null && reference?['max_kg'] == null
        ? '—'
        : reference?['min_kg'] == null
        ? '≤ ${n(reference?['max_kg'])}'
        : reference?['max_kg'] == null
        ? '≥ ${n(reference?['min_kg'])}'
        : '${n(reference?['min_kg'])}–${n(reference?['max_kg'])}';
    final next = sizes.where((s) => s['id'] == data['next_size']).firstOrNull;
    final current = sizes.where((s) => s['id'] == currentSize).firstOrNull;
    final days = data['days_until_change'];
    final status = data['status'];
    final reason = switch (status) {
      'estimated' => l.diaperSizeChangeEstimate,
      'reached' => l.diaperSizeLimitReached,
      'stale' => l.diaperWeightStale,
      'not_increasing' => l.diaperWeightNotIncreasing,
      'beyond_horizon' => l.diaperSizeBeyondHorizon,
      'permission_denied' => l.diaperWeightPermission,
      'no_upper_bound' => l.diaperSizeNoUpperBound,
      _ => l.diaperSizeInsufficient,
    };
    return Column(
      key: const Key('diaper-size-forecast'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),
        Text(
          l.diaperSizePlanning,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Text(
          status == 'estimated'
              ? current != null && next != null && days is num
                    ? l.diaperSizeChangePrediction(
                        '${current['label']}',
                        '${next['label']}',
                        l.childAgeDays(days.toInt()),
                        day(data['change_on']),
                      )
                    : '$reason: ${day(data['change_on'])}'
              : reason,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (reference != null) ...[
          Text(
            '${reference['kind'] == 'custom' ? l.diaperSizeCustomRange : l.diaperSizeAverageRange}: $range kg',
          ),
          if (reference['kind'] == 'custom' &&
              (reference['brand'] as String? ?? '').isNotEmpty)
            Text('${reference['brand']}'),
          if (reference['kind'] != 'custom')
            Text(
              '${l.diaperSizeSources}: ${(reference['sources'] as List? ?? []).map((s) => s['name']).join(' · ')}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
        const SizedBox(height: 4),
        Text(
          l.diaperSizeEstimateNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
