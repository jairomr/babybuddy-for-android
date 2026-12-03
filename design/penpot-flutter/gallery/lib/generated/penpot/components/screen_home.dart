import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../assets.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'child_card.dart';
import 'choice_chip.dart';
import 'list_item.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenHome extends StatelessWidget {
  const ScreenHome({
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
    // ScreenHome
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930276f17b1:0']!,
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302786b50c:0']!,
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
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontFamilyFallback: ['sans-serif'],
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            fontStyle: FontStyle.normal,
                            height: 1.35,
                            letterSpacing: 0,
                            color: Color(0xff263533),
                          ),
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
                                      penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930ea9dc761:0']!,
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-093027f96196:0']!,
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
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930283b39f0:0']!,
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
                          label25 ?? 'Hoje',
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontFamilyFallback: ['sans-serif'],
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                            fontStyle: FontStyle.normal,
                            height: 1.35,
                            letterSpacing: 0,
                            color: Color(0xff263533),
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
                          label24 ?? 'Quarta-feira, 2 de dezembro',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto15Regular,
                        ),
                      ),
                    ),
                    // Card · Cuidados de hoje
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
                                    label23 ?? 'Cuidados de hoje',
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
                                        'Alimentação há 2 h 40 min · dose às 14:00',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                              // Action · Ver remédios
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-093028ea6337:0']!,
                                        );
                                      },
                                child: const SecondaryButton(
                                  label: 'Ver remédios',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Card · Amamentação / alimentação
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
                              // FeedingHeading
                              SizedBox(
                                width: double.infinity,
                                child: SizedBox(
                                  width: 358,
                                  child: Row(
                                    spacing: 12,
                                    children: [
                                      // OriginalBreastIcon
                                      const SizedBox(
                                        width: 36,
                                        height: 36,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            image: DecorationImage(
                                              image: AssetImage(
                                                AppAssets.breast,
                                              ),
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Label
                                      Expanded(
                                        child: SizedBox(
                                          width: 310,
                                          child: DesignText(
                                            label21 ??
                                                'Amamentação / alimentação',
                                            textAlign: TextAlign.left,
                                            style: AppTextStyles.roboto19Medium,
                                          ),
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
                                  width: 358,
                                  child: DesignText(
                                    label20 ?? '00:00:00 · No seu tempo',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                              // Action · Iniciar
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930295b7ec1:0']!,
                                        );
                                      },
                                child: const PrimaryButton(label: 'Iniciar'),
                              ),
                              // Action · Comida · registro direto
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-0930296e20ff:0']!,
                                        );
                                      },
                                child: const SecondaryButton(
                                  label: 'Comida · registro direto',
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
                              // CareHeading
                              SizedBox(
                                width: double.infinity,
                                child: SizedBox(
                                  width: 358,
                                  child: Row(
                                    spacing: 12,
                                    children: [
                                      // OriginalIcon · Sono
                                      const SizedBox(
                                        width: 36,
                                        height: 36,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            image: DecorationImage(
                                              image: AssetImage(AppAssets.sono),
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Label
                                      Expanded(
                                        child: SizedBox(
                                          width: 310,
                                          child: DesignText(
                                            label19 ?? 'Sono',
                                            textAlign: TextAlign.left,
                                            style: AppTextStyles.roboto19Medium,
                                          ),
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
                                  width: 358,
                                  child: DesignText(
                                    label18 ?? '00:00:00',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                              // Action · Iniciar sono
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-093029d2f4c3:0']!,
                                        );
                                      },
                                child: const PrimaryButton(
                                  label: 'Iniciar sono',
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
                              // CareHeading
                              SizedBox(
                                width: double.infinity,
                                child: SizedBox(
                                  width: 358,
                                  child: Row(
                                    spacing: 12,
                                    children: [
                                      // OriginalIcon · Tempo de bruços
                                      const SizedBox(
                                        width: 36,
                                        height: 36,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            image: DecorationImage(
                                              image: AssetImage(
                                                AppAssets.tempoDeBrucOs,
                                              ),
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Label
                                      Expanded(
                                        child: SizedBox(
                                          width: 310,
                                          child: DesignText(
                                            label17 ?? 'Tempo de bruços',
                                            textAlign: TextAlign.left,
                                            style: AppTextStyles.roboto19Medium,
                                          ),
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
                                  width: 358,
                                  child: DesignText(
                                    label16 ?? '00:00:00',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                              // Action · Iniciar
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302a432845:0']!,
                                        );
                                      },
                                child: const PrimaryButton(label: 'Iniciar'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // DiaperHeading
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 390,
                        child: Row(
                          spacing: 12,
                          children: [
                            // OriginalDiaperIcon
                            const SizedBox(
                              width: 36,
                              height: 36,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage(AppAssets.diaper),
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
                            // Label
                            Expanded(
                              child: SizedBox(
                                width: 342,
                                child: DesignText(
                                  label15 ?? 'Fralda',
                                  textAlign: TextAlign.left,
                                  style: AppTextStyles.roboto20Medium,
                                ),
                              ),
                            ),
                          ],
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
                            // Choice · Xixi
                            const DesignChoiceChip(
                              backgroundColor: const Color(0xff9ef0de),
                              label: 'Xixi',
                            ),
                            // Choice · Cocô
                            const DesignChoiceChip(label: 'Cocô'),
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
                          label14 ?? 'Cor',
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
                            // Choice · Não informada
                            const DesignChoiceChip(label: 'Não informada'),
                            // Choice · Preto
                            const DesignChoiceChip(label: 'Preto'),
                            // Choice · Marrom
                            const DesignChoiceChip(label: 'Marrom'),
                            // Choice · Cinza
                            const DesignChoiceChip(label: 'Cinza'),
                            // Choice · Verde
                            const DesignChoiceChip(label: 'Verde'),
                            // Choice · Laranja
                            const DesignChoiceChip(label: 'Laranja'),
                            // Choice · Vermelho
                            const DesignChoiceChip(label: 'Vermelho'),
                            // Choice · Branco
                            const DesignChoiceChip(label: 'Branco'),
                            // Choice · Amarelo
                            const DesignChoiceChip(
                              backgroundColor: const Color(0xff9ef0de),
                              label: 'Amarelo',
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
                          label13 ?? 'Pomada para assadura',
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
                            // Choice · Sim
                            const DesignChoiceChip(label: 'Sim'),
                            // Choice · Não
                            const DesignChoiceChip(
                              backgroundColor: const Color(0xff9ef0de),
                              label: 'Não',
                            ),
                          ],
                          runSpacing: 8,
                        ),
                      ),
                    ),
                    // Action · Notas da fralda
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302c4c4a2d:0']!,
                              );
                            },
                      child: const SecondaryButton(label: 'Notas da fralda'),
                    ),
                    // Action · Salvar fralda
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302c5fb08f:0']!,
                              );
                            },
                      child: const PrimaryButton(label: 'Salvar fralda'),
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
                              // CareHeading
                              SizedBox(
                                width: double.infinity,
                                child: SizedBox(
                                  width: 358,
                                  child: Row(
                                    spacing: 12,
                                    children: [
                                      // OriginalIcon · Extração
                                      const SizedBox(
                                        width: 36,
                                        height: 36,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            image: DecorationImage(
                                              image: AssetImage(
                                                AppAssets.extracAO,
                                              ),
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Label
                                      Expanded(
                                        child: SizedBox(
                                          width: 310,
                                          child: DesignText(
                                            label12 ?? 'Extração',
                                            textAlign: TextAlign.left,
                                            style: AppTextStyles.roboto19Medium,
                                          ),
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
                                  width: 358,
                                  child: DesignText(
                                    label11 ?? '00:00:00',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                              // Action · Iniciar extração
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302cc3e317:0']!,
                                        );
                                      },
                                child: const PrimaryButton(
                                  label: 'Iniciar extração',
                                ),
                              ),
                            ],
                          ),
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
                                  // Action · Anotação
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: onPrototypeInteraction == null
                                        ? null
                                        : () {
                                            onPrototypeInteraction!(
                                              penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302cee3d5d:0']!,
                                            );
                                          },
                                    child: const SecondaryButton(
                                      label: 'Anotação',
                                    ),
                                  ),
                            ),
                            Expanded(
                              child:
                                  // Action · Banho · há 2 h
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: onPrototypeInteraction == null
                                        ? null
                                        : () {
                                            onPrototypeInteraction!(
                                              penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302d022246:0']!,
                                            );
                                          },
                                    child: const SecondaryButton(
                                      label: 'Banho · há 2 h',
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Action · Intercorrência
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302d182b81:0']!,
                              );
                            },
                      child: const SecondaryButton(label: 'Intercorrência'),
                    ),
                    // Action · Contagens
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302d2b3def:0']!,
                              );
                            },
                      child: const SecondaryButton(label: 'Contagens'),
                    ),
                    // Item · Marcos
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302d3fc5dd:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: 'Veja os marcos pendentes',
                        label3: 'Marcos',
                      ),
                    ),
                    // Item · Cuidados recentes
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrototypeInteraction == null
                          ? null
                          : () {
                              onPrototypeInteraction!(
                                penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302d55ce36:0']!,
                              );
                            },
                      child: const ListItem(
                        label2: 'Última alimentação às 09:20',
                        label3: 'Cuidados recentes',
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
                    // Tab · Remédios
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onPrototypeInteraction == null
                            ? null
                            : () {
                                onPrototypeInteraction!(
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302dca2a96:0']!,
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
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302e1752a2:0']!,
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
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302e7496b3:0']!,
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
                                  penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-09302edc6e59:0']!,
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
