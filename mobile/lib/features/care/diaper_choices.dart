import 'package:flutter/material.dart';
import '../../core/care_icon.dart';
import '../../l10n/app_localizations.dart';
import 'care_store.dart';
import 'diaper_colors.dart';

class DiaperContents extends StatelessWidget {
  const DiaperContents({
    super.key,
    required this.wet,
    required this.solid,
    required this.onWet,
    required this.onSolid,
  });
  final bool wet, solid;
  final ValueChanged<bool>? onWet, onSolid;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final (name, asset, value, update) in [
          (l.wet, 'wet', wet, onWet),
          (l.solid, 'poop', solid, onSolid),
        ])
          FilterChip(
            avatar: CareIcon(
              CareKind.diaper,
              asset: 'assets/legacy_icons/$asset.png',
              size: 23,
            ),
            label: Text(name),
            selected: value,
            onSelected: update,
          ),
      ],
    );
  }
}

class DiaperColorChoices extends StatelessWidget {
  const DiaperColorChoices({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final String value;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.diaperColor, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final color in ['', ...diaperColors.keys])
              ChoiceChip(
                key: Key('diaper-color-$color'),
                avatar: color.isEmpty
                    ? null
                    : Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: diaperColors[color],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ),
                label: Text(diaperColorLabel(l, color)),
                selected: value == color,
                onSelected: onChanged == null ? null : (_) => onChanged!(color),
              ),
          ],
        ),
      ],
    );
  }
}
