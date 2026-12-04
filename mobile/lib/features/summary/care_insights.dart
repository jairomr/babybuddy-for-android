import 'package:flutter/material.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';

/// Renders server-localized narratives without duplicating statistical rules.
class CareInsightSections extends StatelessWidget {
  const CareInsightSections({super.key, required this.sections});
  final List<dynamic> sections;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final section in sections)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  section['title'] as String,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final paragraph in section['paragraphs'] as List)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(paragraph as String),
                  ),
              ],
            ),
          ),
        ),
    ],
  );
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
