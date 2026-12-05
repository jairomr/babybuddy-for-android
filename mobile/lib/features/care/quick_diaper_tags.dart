import 'package:flutter/material.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../notes/notes_store.dart' show noteTagNames, noteTagValue;
import 'care_store.dart';
import '../feeding/feeding_options.dart' show foodSearchKey;

/// Five frequent choices and a local search over the complete scoped catalog.
class QuickDiaperTags extends StatefulWidget {
  const QuickDiaperTags({super.key, required this.store});
  final CareStore store;

  @override
  State<QuickDiaperTags> createState() => _QuickDiaperTagsState();
}

class _QuickDiaperTagsState extends State<QuickDiaperTags> {
  late Future<List<Map>> catalog;
  String query = '';

  @override
  void initState() {
    super.initState();
    catalog = widget.store.diaperTags();
  }

  void select(String name, bool selected) {
    final draft = widget.store.draft(CareKind.diaper);
    final names = noteTagNames(draft.tags).toSet();
    selected ? names.add(name) : names.remove(name);
    setState(() => draft.tags = noteTagValue(names.toList()));
    // The screen persists all drafts on lifecycle changes and before saving.
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final selected = noteTagNames(widget.store.draft(CareKind.diaper).tags);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.noteTags, style: Theme.of(context).textTheme.labelLarge),
        Wrap(
          runSpacing: 8,
          spacing: 6,
          children: [
            for (final name in selected)
              InputChip(
                label: Text(name),
                onDeleted: widget.store.busy ? null : () => select(name, false),
              ),
          ],
        ),
        TextField(
          key: const Key('diaper-tag-search'),
          enabled: !widget.store.busy,
          decoration: InputDecoration(
            labelText: l.searchTags,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (value) => setState(() => query = foodSearchKey(value)),
        ),
        FutureBuilder<List<Map>>(
          future: catalog,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            if (snapshot.hasError) {
              return TextButton.icon(
                onPressed: () => setState(() {
                  catalog = widget.store.diaperTags();
                }),
                icon: const Icon(Icons.refresh),
                label: Text(apiErrorMessage(snapshot.error!, l)),
              );
            }
            final tags = List<Map>.of(snapshot.data!)
              ..sort((a, b) {
                final frequency = ((b['usage_count'] as num?) ?? 0).compareTo(
                  (a['usage_count'] as num?) ?? 0,
                );
                return frequency != 0
                    ? frequency
                    : (a['name'] as String).compareTo(b['name'] as String);
              });
            final visible = query.isEmpty
                ? tags.take(5)
                : tags.where(
                    (tag) =>
                        foodSearchKey(tag['name'] as String).contains(query),
                  );
            if (visible.isEmpty) return Text(l.noMatchingTags);
            return Wrap(
              runSpacing: 8,
              spacing: 6,
              children: [
                for (final tag in visible)
                  FilterChip(
                    label: Text(tag['name'] as String),
                    selected: selected.contains(tag['name']),
                    onSelected: widget.store.busy
                        ? null
                        : (value) => select(tag['name'] as String, value),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
