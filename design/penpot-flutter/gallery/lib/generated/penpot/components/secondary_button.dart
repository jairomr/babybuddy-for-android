import '../../../design_text.dart';
import 'package:flutter/material.dart';
import '../theme/app_typography.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    // SecondaryButton
    return Container(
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Label
            Expanded(
              child: SizedBox(
                width: 362,
                child: DesignText(
                  label ?? 'Abrir',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.roboto16Medium.copyWith(
                    color: const Color(0xff245c51),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
