import 'package:flutter/material.dart';

bool isDiaperBrandField(String name) =>
    name == 'diaper_limit_mode' ||
    name == 'diaper_brand' ||
    RegExp(r'^diaper_size_0[1-7]_(min|max)_kg$').hasMatch(name);

/// Groups server-projected brand fields without duplicating validation rules.
class DiaperBrandFields extends StatelessWidget {
  const DiaperBrandFields({
    super.key,
    required this.fields,
    required this.changes,
    required this.render,
  });
  final List fields;
  final Map<String, dynamic> changes;
  final Widget Function(Map) render;

  @override
  Widget build(BuildContext context) {
    final selected = fields
        .where((f) => isDiaperBrandField('${f['name']}'))
        .toList();
    final mode =
        changes['diaper_limit_mode'] ??
        selected
            .where((f) => f['name'] == 'diaper_limit_mode')
            .firstOrNull?['value'];
    return Column(
      children: [
        for (final f in selected)
          if (f['disabled'] != true &&
              (f['name'] == 'diaper_limit_mode' || mode == 'custom'))
            Padding(
              key: ValueKey('${f['name']}:${f['value']}'),
              padding: const EdgeInsets.only(bottom: 16),
              child: render(f),
            ),
      ],
    );
  }
}
