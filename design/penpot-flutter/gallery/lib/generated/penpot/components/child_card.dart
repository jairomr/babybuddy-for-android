import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ChildCard extends StatelessWidget {
  const ChildCard({super.key, this.label, this.label2, this.label3});

  final String? label;
  final String? label2;
  final String? label3;

  @override
  Widget build(BuildContext context) {
    // ChildCard
    return Container(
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
        child: Row(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar
            Container(
              width: 48,
              decoration: const BoxDecoration(
                color: Color(0xff9ef0de),
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: 10,
                  start: 10,
                  end: 10,
                  bottom: 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Label
                    Expanded(
                      child: SizedBox(
                        width: 28,
                        child: DesignText(
                          label3 ?? 'C',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.roboto20Medium,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // ChildIdentity
            Expanded(
              child: SizedBox(
                width: 294,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 294,
                        child: DesignText(
                          label2 ?? 'Criança de teste',
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontFamilyFallback: ['sans-serif'],
                            fontSize: 18,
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
                        width: 294,
                        child: DesignText(
                          label ?? '4 meses',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto14Regular,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
