import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'child_card.dart';
import 'choice_chip.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenMedications extends StatelessWidget {
  const ScreenMedications({
    super.key,
    this.onPrototypeInteraction,
    this.label,
    this.label2,
    this.label3,
    this.label4,
    this.label5,
    this.label6,
    this.label7,
    this.label8,
    this.label9,
    this.label10,
    this.label11,
    this.label12,
    this.label13,
    this.label14,
  });

  final ValueChanged<PenpotPrototypeInteraction>? onPrototypeInteraction;
  final String? label;
  final String? label2;
  final String? label3;
  final String? label4;
  final String? label5;
  final String? label6;
  final String? label7;
  final String? label8;
  final String? label9;
  final String? label10;
  final String? label11;
  final String? label12;
  final String? label13;
  final String? label14;

  @override
  Widget build(BuildContext context) {
    // ScreenMedications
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
                      width: 88,
                      child: Row(
                        spacing: 4,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child:
                                // Action · +
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: onPrototypeInteraction == null
                                      ? null
                                      : () {
                                          onPrototypeInteraction!(
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f37ea0442:0']!,
                                          );
                                        },
                                  child: const SecondaryButton(label: '+'),
                                ),
                          ),
                          Expanded(
                            child:
                                // Action · ▦
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: onPrototypeInteraction == null
                                      ? null
                                      : () {
                                          onPrototypeInteraction!(
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f37f4886e:0']!,
                                          );
                                        },
                                  child: const SecondaryButton(label: '▦'),
                                ),
                          ),
                        ],
                      ),
                    ),
                    // Label
                    Expanded(
                      child: SizedBox(
                        width: 214,
                        child: DesignText(
                          label14 ?? 'babybuddy.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.roboto18Bold,
                        ),
                      ),
                    ),
                    // Trailing
                    SizedBox(
                      width: 88,
                      child: Row(
                        spacing: 4,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Notifications
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onPrototypeInteraction == null
                                ? null
                                : () {
                                    onPrototypeInteraction!(
                                      penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930eaf02802:0']!,
                                    );
                                  },
                            child: Container(
                              width: 40,
                              decoration: BoxDecoration(
                                color: Color(0xfffffdf9),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(16),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  top: 8,
                                  start: 8,
                                  end: 8,
                                  bottom: 8,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Bell
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          // BellBody
                                          Positioned(
                                            left: 5,
                                            top: 2,
                                            child: SizedBox(
                                              width: 14,
                                              height: 16,
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  border: Border.fromBorderSide(
                                                    BorderSide(
                                                      color: Color(0xff245c51),
                                                      width: 1.7,
                                                    ),
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(7),
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          // BellLip
                                          Positioned(
                                            left: 2,
                                            top: 17,
                                            child: SizedBox(
                                              width: 20,
                                              height: 2,
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  color: Color(0xff245c51),
                                                ),
                                              ),
                                            ),
                                          ),
                                          // BellClapper
                                          Positioned(
                                            left: 10,
                                            top: 21,
                                            child: SizedBox(
                                              width: 4,
                                              child: ClipOval(
                                                child: DecoratedBox(
                                                  decoration: BoxDecoration(
                                                    color: Color(0xff245c51),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child:
                                // Action · ⚙
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: onPrototypeInteraction == null
                                      ? null
                                      : () {
                                          onPrototypeInteraction!(
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f382badce:0']!,
                                          );
                                        },
                                  child: const SecondaryButton(label: '⚙'),
                                ),
                          ),
                        ],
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
                    // ChildCard
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f384ba486:0']!,
                              );
                            },
                      child: const ChildCard(),
                    ),
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: DesignText(
                          label13 ?? 'Remédios',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto26Medium,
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
                            // Choice · Hoje
                            const DesignChoiceChip(
                              backgroundColor: const Color(0xff9ef0de),
                              label: 'Hoje',
                            ),
                            // Choice · Próximas doses
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onPrototypeInteraction == null
                                  ? null
                                  : () {
                                      onPrototypeInteraction!(
                                        penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f387be10f:0']!,
                                      );
                                    },
                              child: const DesignChoiceChip(
                                label: 'Próximas doses',
                              ),
                            ),
                            // Choice · Histórico
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onPrototypeInteraction == null
                                  ? null
                                  : () {
                                      onPrototypeInteraction!(
                                        penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f3886db6d:0']!,
                                      );
                                    },
                              child: const DesignChoiceChip(label: 'Histórico'),
                            ),
                          ],
                          runSpacing: 8,
                        ),
                      ),
                    ),
                    // Card · Medicamento de teste
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        width: 390,
                        decoration: const BoxDecoration(
                          color: Color(0xfffffdf9),
                          border: Border.fromBorderSide(
                            BorderSide(color: Color(0xffe3e6dd), width: 1),
                          ),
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
                            spacing: 12,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Label
                              SizedBox(
                                width: double.infinity,
                                child: SizedBox(
                                  width: 358,
                                  child: DesignText(
                                    label12 ?? 'Medicamento de teste',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto19Medium,
                                  ),
                                ),
                              ),
                              // Label
                              SizedBox(
                                width: double.infinity,
                                child: SizedBox(
                                  width: 358,
                                  child: DesignText(
                                    label11 ?? '1 mL · 14:00 · pendente',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                              // Action · Dei agora
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f38c5fcca:0']!,
                                        );
                                      },
                                child: const PrimaryButton(label: 'Dei agora'),
                              ),
                              // Action · Já dei antes
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f38cf9ffc:0']!,
                                        );
                                      },
                                child: const SecondaryButton(
                                  label: 'Já dei antes',
                                ),
                              ),
                              // Action · Pular dose
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f38d8c8b6:0']!,
                                        );
                                      },
                                child: const SecondaryButton(
                                  label: 'Pular dose',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // BottomNavigation
          SizedBox(
            width: double.infinity,
            child: Container(
              width: 430,
              decoration: const BoxDecoration(color: Color(0xfffffdf9)),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: 8,
                  start: 8,
                  end: 8,
                  bottom: 8,
                ),
                child: Row(
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Tab · Hoje
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onPrototypeInteraction == null
                            ? null
                            : () {
                                onPrototypeInteraction!(
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f38ec9bd7:0']!,
                                );
                              },
                        child: Container(
                          width: 79.6,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: 5,
                              start: 5,
                              end: 5,
                              bottom: 5,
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
                                    width: 69.6,
                                    child: DesignText(
                                      label10 ?? '☼',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.roboto22Regular,
                                    ),
                                  ),
                                ),
                                // Label
                                SizedBox(
                                  width: double.infinity,
                                  child: SizedBox(
                                    width: 69.6,
                                    child: DesignText(
                                      label9 ?? 'Hoje',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.roboto11Regular,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Tab · Remédios
                    Expanded(
                      child: Container(
                        width: 79.6,
                        decoration: const BoxDecoration(
                          color: Color(0xff9ef0de),
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 5,
                            start: 5,
                            end: 5,
                            bottom: 5,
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
                                  width: 69.6,
                                  child: DesignText(
                                    label8 ?? '✚',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.roboto22Regular,
                                  ),
                                ),
                              ),
                              // Label
                              SizedBox(
                                width: double.infinity,
                                child: SizedBox(
                                  width: 69.6,
                                  child: DesignText(
                                    label7 ?? 'Remédios',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.roboto11Regular,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Tab · Marcos
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onPrototypeInteraction == null
                            ? null
                            : () {
                                onPrototypeInteraction!(
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f3951a4e4:0']!,
                                );
                              },
                        child: Container(
                          width: 79.6,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: 5,
                              start: 5,
                              end: 5,
                              bottom: 5,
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
                                    width: 69.6,
                                    child: DesignText(
                                      label6 ?? '⚑',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.roboto22Regular,
                                    ),
                                  ),
                                ),
                                // Label
                                SizedBox(
                                  width: double.infinity,
                                  child: SizedBox(
                                    width: 69.6,
                                    child: DesignText(
                                      label5 ?? 'Marcos',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.roboto11Regular,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Tab · Atividades
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onPrototypeInteraction == null
                            ? null
                            : () {
                                onPrototypeInteraction!(
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f398669de:0']!,
                                );
                              },
                        child: Container(
                          width: 79.6,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: 5,
                              start: 5,
                              end: 5,
                              bottom: 5,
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
                                    width: 69.6,
                                    child: DesignText(
                                      label4 ?? '◇',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.roboto22Regular,
                                    ),
                                  ),
                                ),
                                // Label
                                SizedBox(
                                  width: double.infinity,
                                  child: SizedBox(
                                    width: 69.6,
                                    child: DesignText(
                                      label3 ?? 'Atividades',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.roboto11Regular,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Tab · Resumo
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onPrototypeInteraction == null
                            ? null
                            : () {
                                onPrototypeInteraction!(
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092f39ba6075:0']!,
                                );
                              },
                        child: Container(
                          width: 79.6,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: 5,
                              start: 5,
                              end: 5,
                              bottom: 5,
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
                                    width: 69.6,
                                    child: DesignText(
                                      label2 ?? '↗',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.roboto22Regular,
                                    ),
                                  ),
                                ),
                                // Label
                                SizedBox(
                                  width: double.infinity,
                                  child: SizedBox(
                                    width: 69.6,
                                    child: DesignText(
                                      label ?? 'Resumo',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.roboto11Regular,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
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
