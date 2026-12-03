import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'choice_chip.dart';
import 'list_item.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenNotifications extends StatelessWidget {
  const ScreenNotifications({
    super.key,
    this.onPrototypeInteraction,
    this.label,
  });

  final ValueChanged<PenpotPrototypeInteraction>? onPrototypeInteraction;
  final String? label;

  @override
  Widget build(BuildContext context) {
    // ScreenNotifications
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f6622b435:0']!,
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
                          label ?? 'Notificações',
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
                            // Choice · Não lidas
                            const DesignChoiceChip(
                              backgroundColor: const Color(0xff9ef0de),
                              label: 'Não lidas',
                            ),
                            // Choice · Todas
                            const DesignChoiceChip(label: 'Todas'),
                          ],
                          runSpacing: 8,
                        ),
                      ),
                    ),
                    // Item · Contagem encerrada
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f66b19e3d:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: 'Arroto · prazo concluído',
                        label3: 'Contagem encerrada',
                      ),
                    ),
                    // Item · Dose prevista
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f66cb08ca:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: 'Medicamento de teste · 14:00',
                        label3: 'Dose prevista',
                      ),
                    ),
                    // Action · Marcar todas como lidas
                    const SecondaryButton(label: 'Marcar todas como lidas'),
                    // Action · Preferências
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f66eece01:0']!,
                              );
                            },
                      child: const SecondaryButton(label: 'Preferências'),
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
