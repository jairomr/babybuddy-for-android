import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'choice_chip.dart';
import 'input_field.dart';
import 'list_item.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenJournal extends StatelessWidget {
  const ScreenJournal({super.key, this.onPrototypeInteraction, this.label});

  final ValueChanged<PenpotPrototypeInteraction>? onPrototypeInteraction;
  final String? label;

  @override
  Widget build(BuildContext context) {
    // ScreenJournal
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f5ae6248d:0']!,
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
                          label ?? 'Diário',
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
                    // Field · Período
                    const InputField(label: 'Hoje', label2: 'Período'),
                    // ChoiceGroup
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: Wrap(
                          spacing: 8,
                          children: [
                            // Choice · Todos
                            const DesignChoiceChip(
                              backgroundColor: const Color(0xff9ef0de),
                              label: 'Todos',
                            ),
                            // Choice · Alimentação
                            const DesignChoiceChip(label: 'Alimentação'),
                            // Choice · Fralda
                            const DesignChoiceChip(label: 'Fralda'),
                            // Choice · Sono
                            const DesignChoiceChip(label: 'Sono'),
                          ],
                          runSpacing: 8,
                        ),
                      ),
                    ),
                    // Item · Alimentação
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f5b8d874a:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: '09:20 · 15 min',
                        label3: 'Alimentação',
                      ),
                    ),
                    // Item · Fralda
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f5b9bdcd3:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: '10:00 · xixi e cocô',
                        label3: 'Fralda',
                      ),
                    ),
                    // Item · Anotação
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f5ba92ba4:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: '10:10 · Rotina',
                        label3: 'Anotação',
                      ),
                    ),
                    // Action · Carregar mais
                    const SecondaryButton(label: 'Carregar mais'),
                    // Action · Abrir plataforma
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f5bc28f9b:0']!,
                              );
                            },
                      child: const SecondaryButton(label: 'Abrir plataforma'),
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
