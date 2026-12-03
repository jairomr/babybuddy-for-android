import 'package:flutter/material.dart';

/// Semantic equivalents for the prototype's icon glyphs. Roboto alone does not
/// contain these symbols; Material icons remain vector widgets at every size.
class DesignText extends StatelessWidget {
  const DesignText(this.data, {super.key, this.style, this.textAlign});
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  static const glyphs = <String, IconData>{
    '⚙': Icons.settings_outlined,
    '▦': Icons.calendar_month_outlined,
    '☼': Icons.home_outlined,
    '✚': Icons.medication_outlined,
    '⚑': Icons.flag_outlined,
    '◇': Icons.extension_outlined,
    '↗': Icons.insights_outlined,
    '‹': Icons.chevron_left,
    '›': Icons.chevron_right,
  };
  @override
  Widget build(BuildContext context) {
    final icon = glyphs[data];
    if (icon != null)
      return Icon(
        icon,
        size: 22,
        color: style?.color ?? const Color(0xff245c51),
      );
    return Text(data, style: style, textAlign: textAlign);
  }
}
