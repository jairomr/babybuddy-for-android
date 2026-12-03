import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenFeedingActive extends StatelessWidget {
  const ScreenFeedingActive({
    super.key,
    this.onPrototypeInteraction,
    this.label,
    this.label2,
    this.label3,
  });

  final ValueChanged<PenpotPrototypeInteraction>? onPrototypeInteraction;
  final String? label;
  final String? label2;
  final String? label3;

  @override
  Widget build(BuildContext context) {
    // ScreenFeedingActive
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f27c08e15:0']!,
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
                          label3 ?? 'Alimentação em andamento',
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
                    // Timer
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        width: 390,
                        decoration: const BoxDecoration(
                          color: Color(0xfff8e3d5),
                          borderRadius: BorderRadius.all(Radius.circular(24)),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 16,
                            start: 16,
                            end: 16,
                            bottom: 16,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 4,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Label
                              SizedBox(
                                width: double.infinity,
                                child: SizedBox(
                                  width: 358,
                                  child: DesignText(
                                    label2 ?? '00:12:35',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.roboto36Medium,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: DesignText(
                          label ?? 'Iniciado hoje às 10:24',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto15Regular,
                        ),
                      ),
                    ),
                    // Action · Notas do cronômetro
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f281d722c:0']!,
                              );
                            },
                      child: const SecondaryButton(
                        label: 'Notas do cronômetro',
                      ),
                    ),
                    // Action · Parar e concluir
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f2823844b:0']!,
                              );
                            },
                      child: const PrimaryButton(label: 'Parar e concluir'),
                    ),
                    // Action · Voltar mantendo cronômetro
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f2829b80e:0']!,
                              );
                            },
                      child: const SecondaryButton(
                        label: 'Voltar mantendo cronômetro',
                      ),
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
