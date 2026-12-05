import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';

/// Presents the authorized server projection without calculating growth locally.
class DiaperSizeForecast extends StatelessWidget {
  const DiaperSizeForecast({
    super.key,
    required this.data,
    required this.sizes,
  });
  final Map data;
  final List sizes;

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
    final range = reference?['min_kg'] == null
        ? '≤ ${n(reference?['max_kg'])}'
        : reference?['max_kg'] == null
        ? '≥ ${n(reference?['min_kg'])}'
        : '${n(reference?['min_kg'])}–${n(reference?['max_kg'])}';
    final next = sizes.where((s) => s['id'] == data['next_size']).firstOrNull;
    final status = data['status'];
    final reason = switch (status) {
      'estimated' => l.diaperSizeChangeEstimate,
      'reached' => l.diaperSizeLimitReached,
      'stale' => l.diaperWeightStale,
      'not_increasing' => l.diaperWeightNotIncreasing,
      'beyond_horizon' => l.diaperSizeBeyondHorizon,
      'permission_denied' => l.diaperWeightPermission,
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
        if (reference != null) ...[
          Text('${l.diaperSizeAverageRange}: $range kg'),
          Text(
            '${l.diaperSizeSources}: ${(reference['sources'] as List? ?? []).map((s) => s['name']).join(' · ')}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (data['latest_weight_kg'] != null)
          Text(
            '${l.diaperLatestWeight}: ${n(data['latest_weight_kg'])} kg · ${day(data['latest_on'])}',
          ),
        if (data['estimated_weight_kg'] != null)
          Text(
            '${l.diaperEstimatedWeight}: ${n(data['estimated_weight_kg'])} kg · ${day(data['estimated_on'])}',
          ),
        if (next != null) Text('${l.diaperNextSize}: ${next['label']}'),
        const SizedBox(height: 8),
        Text(
          status == 'estimated' ? '$reason: ${day(data['change_on'])}' : reason,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          l.diaperSizeEstimateNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
