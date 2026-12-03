import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class ListItem extends StatelessWidget {
  const ListItem({super.key, this.label, this.label2, this.label3});

  final String? label;
  final String? label2;
  final String? label3;

  @override
  Widget build(BuildContext context) {
    // ListItem
    return Container(
      width: 390,
      decoration: const BoxDecoration(
        color: Color(0xfffffdf9),
        border: Border.fromBorderSide(
          BorderSide(color: Color(0xffe3e6dd), width: 1),
        ),
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          top: 16,
          start: 16,
          end: 16,
          bottom: 16,
        ),
        child: Row(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Content
            Expanded(
              child: SizedBox(
                width: 326,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Label
                    SizedBox(
                      width: double.infinity,
                      child: SizedBox(
                        width: 326,
                        child: DesignText(
                          label3 ?? 'Título',
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontFamilyFallback: ['sans-serif'],
                            fontSize: 17,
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
                        width: 326,
                        child: DesignText(
                          label2 ?? 'Descrição',
                          textAlign: TextAlign.left,
                          style: AppTextStyles.roboto14Regular,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Label
            SizedBox(
              width: 20,
              child: DesignText(
                label ?? '›',
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontFamilyFallback: ['sans-serif'],
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                  height: 1.35,
                  letterSpacing: 0,
                  color: Color(0xff245c51),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
