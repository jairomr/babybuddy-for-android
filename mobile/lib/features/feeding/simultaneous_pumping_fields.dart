import 'package:flutter/material.dart';
import '../../core/care_icon.dart';
import '../../l10n/app_localizations.dart';
import '../care/care_store.dart';
import '../care/labels.dart';

class SimultaneousPumpingFields extends StatelessWidget {
  const SimultaneousPumpingFields({
    super.key,
    required this.draft,
    required this.available,
    required this.onChanged,
  });
  final CareDraft draft;
  final bool available;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const Key('simultaneous-pumping'),
          contentPadding: EdgeInsets.zero,
          secondary: const CareIcon(CareKind.pumping),
          title: Text(l.simultaneousPumping),
          subtitle: Text(
            available ? l.pumpingSeparateAmount : l.pumpingUnavailable,
          ),
          value: draft.simultaneousPumping,
          onChanged: !available && !draft.simultaneousPumping
              ? null
              : (enabled) {
                  draft.simultaneousPumping = enabled;
                  draft.pumpingSide ??= switch (draft.method) {
                    FeedingMethod.left => 'right',
                    FeedingMethod.right => 'left',
                    _ => null,
                  };
                  onChanged();
                },
        ),
        if (draft.simultaneousPumping && available) ...[
          const SizedBox(height: 12),
          FormField<String>(
            validator: (_) =>
                !['left', 'right'].contains(draft.pumpingSide) ||
                    (draft.method == FeedingMethod.left &&
                        draft.pumpingSide == 'left') ||
                    (draft.method == FeedingMethod.right &&
                        draft.pumpingSide == 'right')
                ? l.chooseExpressionBreast
                : null,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.expressionBreast),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final side in ['left', 'right'])
                      ChoiceChip(
                        key: Key('pumping-side-$side'),
                        avatar: CareIcon(
                          CareKind.feeding,
                          asset: methodAsset(
                            side == 'left'
                                ? FeedingMethod.left
                                : FeedingMethod.right,
                          ),
                          size: 23,
                        ),
                        label: Text(
                          side == 'left' ? l.leftBreast : l.rightBreast,
                        ),
                        selected: draft.pumpingSide == side,
                        onSelected: (_) {
                          draft.pumpingSide = side;
                          onChanged();
                        },
                      ),
                  ],
                ),
                if (field.hasError)
                  Text(
                    field.errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FormField<String>(
            validator: (_) =>
                ['active', 'passive'].contains(draft.pumpingMethod)
                ? null
                : l.chooseExpressionMethod,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.expressionMethod),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final method in ['active', 'passive'])
                      ChoiceChip(
                        key: Key('pumping-method-$method'),
                        label: Text(
                          method == 'active'
                              ? l.activeExpression
                              : l.passiveExpression,
                        ),
                        selected: draft.pumpingMethod == method,
                        onSelected: (_) {
                          draft.pumpingMethod = method;
                          onChanged();
                        },
                      ),
                  ],
                ),
                if (field.hasError)
                  Text(
                    field.errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('pumping-amount-ml'),
            initialValue: draft.pumpingAmountMl,
            decoration: InputDecoration(labelText: l.expressedMilkMl),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (v) {
              draft.pumpingAmountMl = v;
              onChanged();
            },
            validator: (v) {
              try {
                final amount = CareStore.parseAmount(v ?? '');
                return amount != null && amount > 0
                    ? null
                    : l.invalidExpressionAmount;
              } on FormatException {
                return l.invalidExpressionAmount;
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}
