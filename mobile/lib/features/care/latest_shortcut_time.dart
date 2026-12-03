import 'package:flutter/material.dart';
import '../../core/network/babybuddy_api.dart';
import '../../l10n/app_localizations.dart';
import '../summary/summary_panel.dart';

class LatestShortcutTime extends StatefulWidget {
  const LatestShortcutTime({
    super.key,
    required this.api,
    required this.child,
    required this.resource,
    required this.revision,
    required this.now,
  });
  final BabyBuddyApi api;
  final String child, resource;
  final int revision;
  final DateTime now;
  @override
  State<LatestShortcutTime> createState() => _LatestShortcutTimeState();
}

class _LatestShortcutTimeState extends State<LatestShortcutTime> {
  late Future<DateTime?> latest;
  @override
  void initState() {
    super.initState();
    latest = read();
  }

  @override
  void didUpdateWidget(LatestShortcutTime old) {
    super.didUpdateWidget(old);
    if (widget.revision != old.revision ||
        widget.child != old.child ||
        old.api != widget.api ||
        widget.resource != old.resource) {
      latest = read();
    }
  }

  Future<DateTime?> read() async {
    final api = widget.api, child = widget.child, kind = widget.resource;
    String? foodLabel, fieldLabel;
    if (kind == 'feedings') {
      final form = await api.request(
        'workspace/forms/feedings/?child_id=$child',
      );
      final field = (form['fields'] as List)
          .cast<Map>()
          .where((f) => f['name'] == 'type')
          .firstOrNull;
      final choice = (field?['options'] as List? ?? [])
          .cast<Map>()
          .where((o) => o['value'] == 'solid food')
          .firstOrNull;
      foodLabel = choice?['label'] as String?;
      fieldLabel = field?['label'] as String?;
      if (foodLabel == null) return null;
    }
    for (var page = 1; mounted; page++) {
      final res = await api.request(
        'workspace/history/?child_id=$child&kind=$kind&page=$page',
      );
      final rows = res['records'] as List;
      for (final row in rows) {
        if (row['kind'] != kind || row['child_id'].toString() != child) {
          continue;
        }
        if (foodLabel != null &&
            !(row['details'] as List).any(
              (d) =>
                  d['label'].toString().toLowerCase() ==
                      fieldLabel?.toLowerCase() &&
                  d['value'] == foodLabel,
            )) {
          continue;
        }
        return DateTime.parse(row['at'] as String);
      }
      if (rows.isEmpty ||
          page * (res['page_size'] as int) >= (res['count'] as int)) {
        break;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<DateTime?>(
    future: latest,
    builder: (context, s) {
      final at = s.data;
      return Text(
        at == null
            ? '—'
            : summaryDuration(
                widget.now.difference(at),
                AppLocalizations.of(context)!,
              ),
        textAlign: TextAlign.center,
      );
    },
  );
}
