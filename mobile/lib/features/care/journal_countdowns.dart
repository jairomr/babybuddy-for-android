import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_error_message.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/platform_browser.dart';
import '../../l10n/app_localizations.dart';
import '../countdowns/countdown_screen.dart';
import '../countdowns/countdown_store.dart';
import 'api_care_store.dart';
import 'care_store.dart';

class JournalCountdowns extends StatefulWidget {
  const JournalCountdowns({
    super.key,
    required this.care,
    required this.entryCard,
    required this.empty,
  });
  final ApiCareStore care;
  final Widget Function(CareEntry) entryCard;
  final Widget Function() empty;
  @override
  State<JournalCountdowns> createState() => _JournalCountdownsState();
}

class _JournalCountdownsState extends State<JournalCountdowns> {
  List<CountdownActivity> activities = [];
  int revision = -1, generation = 0;
  bool editable = false, loading = true;
  Object? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(JournalCountdowns old) {
    super.didUpdateWidget(old);
    if (revision != widget.care.dataRevision) load();
  }

  Future<void> load() async {
    final care = widget.care, child = care.childId, request = ++generation;
    revision = care.dataRevision;
    final results = <int, CountdownActivity>{};
    try {
      int seen = 0;
      for (int page = 1; ; page++) {
        final data = await care.api.request(
          'countdowns/?child_id=$child&status=history&page=$page',
        );
        if (!mounted || generation != request) return;
        final rows = (data['items'] as List);
        for (final row in rows) {
          final item = CountdownActivity.fromJson(row as Map<String, dynamic>);
          if (item.ended != null && item.childId.toString() == child) {
            results[item.id] = item;
          }
        }
        seen += rows.length;
        if (rows.isEmpty || seen >= (data['total'] as int)) {
          editable = data['can_change'] == true;
          break;
        }
      }
      setState(() {
        activities = results.values.toList();
        error = null;
        loading = false;
      });
    } catch (e) {
      if (!mounted || request != generation) return;
      setState(() {
        loading = false;
        if (e is ApiException && (e.status == 403 || e.status == 404)) {
          activities = [];
          error = null;
        } else {
          error = e;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final care = widget.care;
    final rows = <({DateTime time, Widget card})>[
      for (final e in care.entries) (time: e.time, card: widget.entryCard(e)),
      for (final a in activities)
        (
          time: a.ended!,
          card: Card(
            key: ValueKey('journal-countdown-${a.id}'),
            child: ListTile(
              leading: const Icon(Icons.hourglass_empty),
              title: Text(a.reason),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormat.MMMd(l.localeName).add_Hm().format(a.ended!)),
                  Text(
                    a.status == 'completed'
                        ? l.countdownCompleted
                        : l.countdownCancelled,
                  ),
                  if (a.ended!.difference(a.started) >
                      const Duration(minutes: 1))
                    Text(
                      '${l.elapsed}: ${countdownClock(a.ended!.difference(a.started).inSeconds)}',
                    ),
                  if (a.notes.isNotEmpty) Text(a.notes),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (editable)
                        TextButton(
                          onPressed: () async {
                            await editCountdownNotes(context, a, (notes) async {
                              await care.api.request(
                                'countdowns/${a.id}/notes/',
                                json: {'notes': notes, 'version': a.version},
                              );
                            });
                            if (mounted) await load();
                          },
                          child: Text(l.editRecord),
                        ),
                      TextButton(
                        onPressed: () async {
                          try {
                            await PlatformBrowser.openSection(
                              care.serverAddress,
                              'countdowns',
                            );
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l.browserError)),
                              );
                            }
                          }
                        },
                        child: Text(l.openRecordPlatform),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
    ]..sort((a, b) => b.time.compareTo(a.time));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null)
          TextButton.icon(
            onPressed: load,
            icon: const Icon(Icons.refresh),
            label: Text(apiErrorMessage(error!, l)),
          ),
        if (loading) const LinearProgressIndicator(),
        if (rows.isEmpty && !loading && error == null) widget.empty(),
        for (final row in rows) row.card,
      ],
    );
  }
}
