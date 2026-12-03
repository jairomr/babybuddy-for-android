import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'choice_chip.dart';
import 'input_field.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenProfile7 extends StatelessWidget {
  const ScreenProfile7({
    super.key,
    this.onPrototypeInteraction,
    this.label,
    this.label2,
    this.label3,
    this.label4,
  });

  final ValueChanged<PenpotPrototypeInteraction>? onPrototypeInteraction;
  final String? label;
  final String? label2;
  final String? label3;
  final String? label4;

  @override
  Widget build(BuildContext context) {
    // ScreenProfile7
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f769906ea:0']!,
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
                          label4 ?? 'Criança',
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
                    // PhotoAndAction
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 12,
                          children: [
                            // Photo
                            Container(
                              width: 80,
                              decoration: const BoxDecoration(
                                color: Color(0xff9ef0de),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(40),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  top: 20,
                                  start: 20,
                                  end: 20,
                                  bottom: 20,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    // Label
                                    Expanded(
                                      child: SizedBox(
                                        width: 40,
                                        child: DesignText(
                                          label3 ?? 'C',
                                          textAlign: TextAlign.center,
                                          style: AppTextStyles.roboto30Medium,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Action · Alterar foto
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onPrototypeInteraction == null
                                  ? null
                                  : () {
                                      onPrototypeInteraction!(
                                        penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f772ff51d:0']!,
                                      );
                                    },
                              child: const SecondaryButton(
                                label: 'Alterar foto',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Field · Nome
                    const InputField(label: 'Criança de teste', label2: 'Nome'),
                    // Field · Data de nascimento
                    const InputField(
                      label: '02/08/2026',
                      label2: 'Data de nascimento',
                    ),
                    // Field · Alimentação · intervalo
                    const InputField(
                      label: '3 h 00 min',
                      label2: 'Alimentação · intervalo',
                    ),
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: DesignText(
                          label2 ?? 'Fraldas',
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
                            // Choice · Desativado
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onPrototypeInteraction == null
                                  ? null
                                  : () {
                                      onPrototypeInteraction!(
                                        penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f779adf28:0']!,
                                      );
                                    },
                              child: const DesignChoiceChip(
                                label: 'Desativado',
                              ),
                            ),
                            // Choice · Intervalo
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onPrototypeInteraction == null
                                  ? null
                                  : () {
                                      onPrototypeInteraction!(
                                        penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f77ac5ea0:0']!,
                                      );
                                    },
                              child: const DesignChoiceChip(label: 'Intervalo'),
                            ),
                            // Choice · Meta diária
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onPrototypeInteraction == null
                                  ? null
                                  : () {
                                      onPrototypeInteraction!(
                                        penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f77bfc0c8:0']!,
                                      );
                                    },
                              child: const DesignChoiceChip(
                                backgroundColor: const Color(0xff9ef0de),
                                label: 'Meta diária',
                              ),
                            ),
                          ],
                          runSpacing: 8,
                        ),
                      ),
                    ),
                    // ActionRow
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: Row(
                          spacing: 10,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child:
                                  // Action · −
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: onPrototypeInteraction == null
                                        ? null
                                        : () {
                                            onPrototypeInteraction!(
                                              penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f77e24bec:0']!,
                                            );
                                          },
                                    child: const SecondaryButton(label: '−'),
                                  ),
                            ),
                            Expanded(
                              child:
                                  // Action · 7 trocas / dia
                                  const SecondaryButton(label: '7 trocas/dia'),
                            ),
                            Expanded(
                              child:
                                  // Action · +
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: onPrototypeInteraction == null
                                        ? null
                                        : () {
                                            onPrototypeInteraction!(
                                              penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f780211a0:0']!,
                                            );
                                          },
                                    child: const SecondaryButton(label: '+'),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: DesignText(
                          label ??
                              'Aproximadamente 3 h 26 min entre cada troca',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto15Regular,
                        ),
                      ),
                    ),
                    // Action · Salvar alterações
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f7829754a:0']!,
                              );
                            },
                      child: const PrimaryButton(label: 'Salvar alterações'),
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
