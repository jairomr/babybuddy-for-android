import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'child_card.dart';
import 'choice_chip.dart';
import 'list_item.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenSummary extends StatelessWidget {
  const ScreenSummary({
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
    this.label15,
    this.label16,
    this.label17,
    this.label18,
    this.label19,
    this.label20,
    this.label21,
    this.label22,
    this.label23,
    this.label24,
    this.label25,
    this.label26,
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
  final String? label15;
  final String? label16;
  final String? label17;
  final String? label18;
  final String? label19;
  final String? label20;
  final String? label21;
  final String? label22;
  final String? label23;
  final String? label24;
  final String? label25;
  final String? label26;

  @override
  Widget build(BuildContext context) {
    // ScreenSummary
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09305517c59a:0']!,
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09305534e790:0']!,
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
                          label26 ?? 'babybuddy.',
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
                                      penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930ebd36f39:0']!,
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930559a3720:0']!,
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
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-093055cb57da:0']!,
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
                          label25 ?? 'Resumo',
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
                            // Choice · Cuidados
                            const DesignChoiceChip(
                              backgroundColor: const Color(0xff9ef0de),
                              label: 'Cuidados',
                            ),
                            // Choice · Métricas
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onPrototypeInteraction == null
                                  ? null
                                  : () {
                                      onPrototypeInteraction!(
                                        penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930563330d3:0']!,
                                      );
                                    },
                              child: const DesignChoiceChip(label: 'Métricas'),
                            ),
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
                          label24 ?? '2 de dezembro · horário deste aparelho',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto15Regular,
                        ),
                      ),
                    ),
                    // Card · Mamadas e alimentação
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
                                    label23 ?? 'Mamadas e alimentação',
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
                                    label22 ??
                                        '5 registros · desde o fim: 2 h 40 min',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Card · Trocas de fralda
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
                                    label21 ?? 'Trocas de fralda',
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
                                    label20 ??
                                        '4 registros · última troca há 1 h',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Card · Sono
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
                                    label19 ?? 'Sono',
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
                                    label18 ?? '3 registros · 4 h 20 min',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Card · Extração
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
                                    label17 ?? 'Extração',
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
                                    label16 ?? '1 registro · 80 mL',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Card · Tempo de bruços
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
                                    label15 ?? 'Tempo de bruços',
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
                                    label14 ?? '2 registros · 18 min',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Card · Anotações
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
                                    label13 ?? 'Anotações',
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
                                    label12 ?? '2 registros',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Action · Diário completo
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-093058bc4f33:0']!,
                              );
                            },
                      child: const SecondaryButton(label: 'Diário completo'),
                    ),
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: DesignText(
                          label11 ?? 'Diário',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto20Medium,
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
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930594a5519:0']!,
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
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-093059765f0a:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: '10:00 · xixi e cocô',
                        label3: 'Fralda',
                      ),
                    ),
                    // Action · Abrir plataforma
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-093059a4b66f:0']!,
                              );
                            },
                      child: const SecondaryButton(label: 'Abrir plataforma'),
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
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-093059c62421:0']!,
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
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onPrototypeInteraction == null
                            ? null
                            : () {
                                onPrototypeInteraction!(
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09305a37ea4f:0']!,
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
                    ),
                    // Tab · Marcos
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onPrototypeInteraction == null
                            ? null
                            : () {
                                onPrototypeInteraction!(
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09305ab69d26:0']!,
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
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09305b1e0307:0']!,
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
