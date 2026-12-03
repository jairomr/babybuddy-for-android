import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'amount_scale.dart';

class AmountAdjuster extends StatelessWidget {
  const AmountAdjuster({
    super.key,
    required this.amount,
    required this.setAmount,
  });
  final String amount;
  final ValueChanged<double?> setAmount;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(
      children: [
        IconButton(
          tooltip: l.decreaseAmount,
          onPressed: () {
            final value = double.tryParse(amount.replaceAll(',', '.')) ?? 0;
            setAmount(
              value <= 0 ? null : (value - 1).clamp(0, double.infinity),
            );
          },
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: Slider(
            min: -1,
            max: 46,
            value: AmountScale.position(
              double.tryParse(amount.replaceAll(',', '.')),
            ),
            semanticFormatterCallback: (v) =>
                AmountScale.value(v)?.toString() ?? l.noAmount,
            onChanged: (v) => setAmount(AmountScale.value(v)),
          ),
        ),
        IconButton(
          tooltip: l.increaseAmount,
          onPressed: () {
            final value = double.tryParse(amount.replaceAll(',', '.'));
            setAmount(value == null ? 0 : value + 1);
          },
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
