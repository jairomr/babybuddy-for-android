import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';
import '../prototype_destinations.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ScreenWidgets extends StatelessWidget {
  const ScreenWidgets({
    super.key,
    this.onPrototypeInteraction,
    this.label,
    this.label2,
    this.label3,
    this.label4,
    this.label5,
    this.label6,
    this.label7,
  });

  final ValueChanged<PenpotPrototypeInteraction>? onPrototypeInteraction;
  final String? label;
  final String? label2;
  final String? label3;
  final String? label4;
  final String? label5;
  final String? label6;
  final String? label7;

  @override
  Widget build(BuildContext context) {
    // ScreenWidgets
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
                                            penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092faf5d7e28:0']!,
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
                          label7 ?? 'Widgets Android',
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
                    // Card · Alimentação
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
                                    label6 ?? 'Alimentação',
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
                                    label5 ?? 'Último registro há 2 h 40 min',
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
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092fb006c2b9:0']!,
                                        );
                                      },
                                child: const PrimaryButton(label: 'Iniciar'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Card · Fralda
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
                                    label4 ?? 'Fralda',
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
                                    label3 ?? 'Última troca há 1 h',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                              // Action · Xixi
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092fb0673f5e:0']!,
                                        );
                                      },
                                child: const SecondaryButton(label: 'Xixi'),
                              ),
                              // Action · Cocô
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092fb07b2197:0']!,
                                        );
                                      },
                                child: const SecondaryButton(label: 'Cocô'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Card · Comida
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
                                    label2 ?? 'Comida',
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
                                    label ?? 'Registro direto',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.roboto15Regular,
                                  ),
                                ),
                              ),
                              // Action · Registrar
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onPrototypeInteraction == null
                                    ? null
                                    : () {
                                        onPrototypeInteraction!(
                                          penpotPrototypeInteractions['f1ec444f-7dfd-8001-8009-092fb0da360e:0']!,
                                        );
                                      },
                                child: const PrimaryButton(label: 'Registrar'),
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
