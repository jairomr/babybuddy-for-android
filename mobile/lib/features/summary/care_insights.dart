import 'package:flutter/material.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../../core/care_icon.dart';
import '../care/care_store.dart';

/// Displays server-localized metrics with a narrative fallback for older servers.
class CareInsightSections extends StatelessWidget {
  const CareInsightSections({super.key, required this.sections});
  final List<dynamic> sections;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final section in sections) _InsightCard(section: section)],
  );
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.section});
  final dynamic section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final metrics = section['metrics'] as List? ?? [];
    final comparison = section['comparison'] as Map?;
    final paragraphs = [
      for (final text in section['paragraphs'] as List)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(text as String),
        ),
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.primary, width: 3)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ExcludeSemantics(
                    child: CareIcon(
                      CareKind.feeding,
                      resource: section['kind'] as String,
                      color: colors.onPrimaryContainer,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    section['title'] as String,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            if (metrics.isNotEmpty) ...[
              const SizedBox(height: 20),
              _InsightMetric(metric: metrics.first, primary: true),
              if (metrics.length > 1) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 24,
                  runSpacing: 16,
                  children: [
                    for (final metric in metrics.skip(1))
                      _InsightMetric(metric: metric),
                  ],
                ),
              ],
            ],
            if (comparison != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      comparison['title'] as String,
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      comparison['label'] as String,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (comparison['position'] != null) ...[
                      const SizedBox(height: 18),
                      ExcludeSemantics(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final position = (comparison['position'] as num)
                                .toDouble()
                                .clamp(0.0, 100.0);
                            final history = comparison['status'] == 'history';
                            final width = constraints.maxWidth - 8;
                            return SizedBox(
                              height: 20,
                              child: Stack(
                                children: [
                                  Positioned(
                                    left: 4,
                                    right: 4,
                                    top: 6,
                                    height: 8,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: colors.outlineVariant,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 4 + (history ? 0 : width * .2),
                                    width: width * (history ? 1 : .6),
                                    top: 6,
                                    height: 8,
                                    child: ColoredBox(
                                      color: colors.primary.withValues(
                                        alpha: .55,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 1 + width * position / 100,
                                    top: 1,
                                    width: 6,
                                    height: 18,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: colors.onSurface,
                                        border: Border.all(
                                          color: colors.surface,
                                        ),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              comparison['lower'] as String,
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              comparison['upper'] as String,
                              textAlign: TextAlign.end,
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      comparison['description'] as String,
                      style: theme.textTheme.bodySmall,
                    ),
                    if ((comparison['source_url'] as String).isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        comparison['source_label'] as String,
                        style: theme.textTheme.labelSmall,
                      ),
                      SelectableText(
                        comparison['source_url'] as String,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (metrics.isNotEmpty &&
                (section['details_label'] as String? ?? '').isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  section['details_label'] as String,
                  style: theme.textTheme.labelLarge,
                ),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: paragraphs,
                  ),
                ],
              )
            else
              ...paragraphs,
          ],
        ),
      ),
    );
  }
}

class _InsightMetric extends StatelessWidget {
  const _InsightMetric({required this.metric, this.primary = false});
  final dynamic metric;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(metric['label'] as String, style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(
          metric['value'] as String,
          style:
              (primary
                      ? theme.textTheme.headlineLarge
                      : theme.textTheme.titleLarge)
                  ?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: primary
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
        ),
        Text(metric['detail'] as String, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class CareInsights extends StatefulWidget {
  const CareInsights({
    super.key,
    required this.api,
    required this.childId,
    required this.refreshKey,
  });
  final BabyBuddyApi api;
  final String childId;
  final Object refreshKey;

  @override
  State<CareInsights> createState() => _CareInsightsState();
}

class _CareInsightsState extends State<CareInsights> {
  late Future<dynamic> pending;

  void reload() {
    pending = widget.api.request(
      'care-insights/?child_id=${Uri.encodeQueryComponent(widget.childId)}',
    );
  }

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void didUpdateWidget(CareInsights oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.api != widget.api ||
        oldWidget.childId != widget.childId ||
        oldWidget.refreshKey != widget.refreshKey) {
      reload();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<dynamic>(
    future: pending,
    builder: (context, snapshot) {
      final l = AppLocalizations.of(context)!;
      if (snapshot.hasError) {
        return Column(
          children: [
            Text(apiErrorMessage(snapshot.error!, l)),
            TextButton(
              onPressed: () => setState(reload),
              child: Text(l.refresh),
            ),
          ],
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const LinearProgressIndicator();
      }
      return CareInsightSections(
        sections: snapshot.data?['sections'] as List? ?? [],
      );
    },
  );
}
