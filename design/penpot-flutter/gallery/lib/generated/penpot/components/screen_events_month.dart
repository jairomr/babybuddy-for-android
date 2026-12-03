import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'list_item.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenEventsMonth extends StatelessWidget {
  const ScreenEventsMonth({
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
    // ScreenEventsMonth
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f5f7cc255:0']!,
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
                          label4 ?? 'Calendário mensal',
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
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: DesignText(
                          label3 ?? '‹ Dezembro 2026 ›',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto15Regular,
                        ),
                      ),
                    ),
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: DesignText(
                          label2 ?? 'SEG   TER   QUA   QUI   SEX   SÁB   DOM',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto15Regular,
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
                              '          1       2       3       4       5       6\n 7       8       9     10     11     12     13\n14     15     16     17     18     19     20\n21     22     23     24     25     26     27\n28     29     30     31',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto15Regular,
                        ),
                      ),
                    ),
                    // Item · Consulta de teste
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f60519a60:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: '2 de dezembro, 15:00',
                        label3: 'Consulta de teste',
                      ),
                    ),
                    // Action · Novo evento
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f6064d900:0']!,
                              );
                            },
                      child: const PrimaryButton(label: 'Novo evento'),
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
