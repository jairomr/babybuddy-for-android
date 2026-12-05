import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../notes/notes_store.dart' show noteTagNames, noteTagValue;

class JournalTags extends StatefulWidget {
  const JournalTags({
    super.key,
    required this.label,
    required this.value,
    required this.suggestions,
    required this.onChanged,
  });
  final String label, value;
  final List<Map> suggestions;
  final ValueChanged<String> onChanged;
  @override
  State<JournalTags> createState() => _JournalTagsState();
}

class _JournalTagsState extends State<JournalTags> {
  final draft = TextEditingController();
  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final names = noteTagNames(widget.value);
    void add(String name) {
      final clean = name.trim();
      if (clean.isEmpty) return;
      if (!names.contains(clean)) {
        widget.onChanged(noteTagValue([...names, clean]));
      }
      draft.clear();
    }

    final groups = <Object, List<Map>>{};
    for (final s in widget.suggestions) {
      if (s['name'] is! String || names.contains(s['name'])) continue;
      groups
          .putIfAbsent(s['category_id'] ?? s['category'] ?? '', () => [])
          .add(s);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.titleMedium),
        Wrap(
          runSpacing: 8,
          spacing: 6,
          children: [
            for (final name in names)
              InputChip(
                label: Text(name),
                onDeleted: () => widget.onChanged(
                  noteTagValue(names.where((n) => n != name).toList()),
                ),
              ),
          ],
        ),
        for (final group in groups.values) ...[
          Text(
            (group.first['category'] as String? ?? '').isEmpty
                ? l.noteGeneralTags
                : group.first['category'] as String,
          ),
          Wrap(
            runSpacing: 8,
            spacing: 6,
            children: [
              for (final s in group)
                ActionChip(
                  label: Text(s['name']),
                  avatar: Icon(
                    Icons.circle,
                    size: 14,
                    color: _color(s['color']),
                  ),
                  onPressed: () => add(s['name']),
                ),
            ],
          ),
        ],
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: draft,
                decoration: InputDecoration(labelText: l.noteTagName),
                onSubmitted: add,
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: draft,
              builder: (_, v, child) => IconButton(
                tooltip: l.noteAddTag,
                onPressed: v.text.trim().isEmpty ? null : () => add(v.text),
                icon: const Icon(Icons.add),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color? _color(dynamic raw) {
    final hex = raw.toString().replaceFirst('#', '');
    final n = hex.length == 6 ? int.tryParse(hex, radix: 16) : null;
    return n == null ? null : Color(0xff000000 | n);
  }
}
