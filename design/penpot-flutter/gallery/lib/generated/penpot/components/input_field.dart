import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class InputField extends StatelessWidget {
  const InputField({super.key, this.label, this.label2});

  final String? label;
  final String? label2;

  @override
  Widget build(BuildContext context) {
    // InputField
    return SizedBox(
      width: 390,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Label
          SizedBox(
            width: double.infinity,
            child: SizedBox(
              width: 390,
              child: DesignText(
                label2 ?? 'Campo',
                textAlign: TextAlign.left,
                style: AppTextStyles.roboto14Regular,
              ),
            ),
          ),
          // ValueContainer
          SizedBox(
            width: double.infinity,
            child: Container(
              width: 390,
              decoration: const BoxDecoration(
                color: Color(0xfffffdf9),
                border: Border.fromBorderSide(
                  BorderSide(color: Color(0xffe3e6dd), width: 1),
                ),
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: 14,
                  start: 14,
                  end: 14,
                  bottom: 14,
                ),
                child: Row(
                  spacing: 8,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Label
                    Expanded(
                      child: SizedBox(
                        width: 362,
                        child: DesignText(
                          label ?? 'Valor',
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontFamilyFallback: ['sans-serif'],
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            fontStyle: FontStyle.normal,
                            height: 1.35,
                            letterSpacing: 0,
                            color: Color(0xff263533),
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
