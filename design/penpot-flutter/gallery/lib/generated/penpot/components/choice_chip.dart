import '../../../design_text.dart';
import 'package:flutter/material.dart';

// Generated reusable design-system component. Regeneration may replace this file.
class DesignChoiceChip extends StatelessWidget {
  const DesignChoiceChip({super.key, this.backgroundColor, this.label});

  final Color? backgroundColor;
  final String? label;

  @override
  Widget build(BuildContext context) {
    // DesignChoiceChip
    return Container(
      width: 120,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xfffffdf9),
        border: const Border.fromBorderSide(
          const BorderSide(color: Color(0xffe3e6dd), width: 1),
        ),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          top: 12,
          start: 12,
          end: 12,
          bottom: 12,
        ),
        child: Row(
          spacing: 6,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Label
            Expanded(
              child: SizedBox(
                width: 96,
                child: DesignText(
                  label ?? 'Opção',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontFamilyFallback: ['sans-serif'],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.normal,
                    height: 1.35,
                    letterSpacing: 0,
                    color: Color(0xff245c51),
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
