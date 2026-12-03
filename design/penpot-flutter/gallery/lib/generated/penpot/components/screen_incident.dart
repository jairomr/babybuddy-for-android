import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'choice_chip.dart';
import 'input_field.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenIncident extends StatelessWidget {
  const ScreenIncident({
    super.key,
    this.onPrototypeInteraction,
    this.label,
    this.label2,
  });

  final ValueChanged<PenpotPrototypeInteraction>? onPrototypeInteraction;
  final String? label;
  final String? label2;

  @override
  Widget build(BuildContext context) {
    // ScreenIncident
    return Container(
      width: 430,
      decoration: const BoxDecoration(color: Color(0xfff8f7f2)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // AppHeader
          SizedBox(
            width: double.infinity,
            child: Container(
              width: 430,
              decoration: const BoxDecoration(color: Color(0xfff8f7f2)),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: 12,
                  start: 12,
                  end: 12,
                  bottom: 12,
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    // Leading
                    SizedBox(
                      width: 44,
                      child: Row(
                        spacing: 4,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child:
                                // Action · ‹
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: onPrototypeInteraction == null
                                      ? null
                                      : () {
                                          onPrototypeInteraction!(
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092fa46f238a:0']!,
                                          );
                                        },
                                  child: const SecondaryButton(label: '‹'),
                                ),
                          ),
                        ],
                      ),
                    ),
                    // Label
                    Expanded(
                      child: SizedBox(
                        width: 345,
                        child: DesignText(
                          label2 ?? 'Intercorrência',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.roboto21Bold,
                        ),
                      ),
                    ),
                    // Trailing
                    const SizedBox(
                      width: 1,
                      child: Row(
                        spacing: 4,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // ScreenContent
          SizedBox(
            width: double.infinity,
            child: SizedBox(
              width: 430,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: 20,
                  start: 20,
                  end: 20,
                  bottom: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 18,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ChoiceGroup
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: Wrap(
                          spacing: 8,
                          children: [
                            // Choice · Vômito em jato
                            const DesignChoiceChip(label: 'Vômito em jato'),
                            // Choice · Sangramento
                            const DesignChoiceChip(label: 'Sangramento'),
                            // Choice · Febre
                            const DesignChoiceChip(label: 'Febre'),
                            // Choice · Refluxo
                            const DesignChoiceChip(
                              backgroundColor: const Color(0xff9ef0de),
                              label: 'Refluxo',
                            ),
                            // Choice · Tosse forte
                            const DesignChoiceChip(label: 'Tosse forte'),
                          ],
                          runSpacing: 8,
                        ),
                      ),
                    ),
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: DesignText(
                          label ?? 'Intensidade (opcional)',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto20Medium,
                        ),
                      ),
                    ),
                    // ChoiceGroup
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: Wrap(
                          spacing: 8,
                          children: [
                            // Choice · Leve
                            const DesignChoiceChip(label: 'Leve'),
                            // Choice · Moderada
                            const DesignChoiceChip(label: 'Moderada'),
                            // Choice · Intensa
                            const DesignChoiceChip(label: 'Intensa'),
                          ],
                          runSpacing: 8,
                        ),
                      ),
                    ),
                    // Field · Data e horário
                    const InputField(
                      label: '02/12/2026, 10:24',
                      label2: 'Data e horário',
                    ),
                    // Field · Observações (opcional)
                    const InputField(
                      label: ' ',
                      label2: 'Observações (opcional)',
                    ),
                    // Action · Salvar intercorrência
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092fa5e90ece:0']!,
                              );
                            },
                      child: const PrimaryButton(
                        label: 'Salvar intercorrência',
                      ),
                    ),
                    // Action · Ver histórico
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092fa5faca7e:0']!,
                              );
                            },
                      child: const SecondaryButton(label: 'Ver histórico'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
