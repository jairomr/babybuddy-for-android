import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

class DiaperRashChoices extends StatelessWidget {
  const DiaperRashChoices({super.key, required this.value, this.onChanged});
  final String value;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final choices = {
      'mild': l.rashMild,
      'moderate': l.rashModerate,
      'severe': l.rashSevere,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.diaperRashOptional,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final choice in choices.entries)
              ChoiceChip(
                key: Key('diaper-rash-${choice.key}'),
                label: Text(choice.value),
                selected: value == choice.key,
                onSelected: onChanged == null
                    ? null
                    : (selected) => onChanged!(selected ? choice.key : ''),
              ),
          ],
        ),
      ],
    );
  }
}
