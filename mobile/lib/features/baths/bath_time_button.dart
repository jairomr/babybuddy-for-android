import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BathTimeButton extends StatelessWidget {
  const BathTimeButton({
    super.key,
    required this.at,
    required this.label,
    required this.onPressed,
  });
  final DateTime at;
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: const Icon(Icons.schedule),
    label: Text(
      '$label: ${DateFormat.yMd(Localizations.localeOf(context).toLanguageTag()).add_Hm().format(at)}',
    ),
  );
}

Future<DateTime?> pickBathTime(
  BuildContext context,
  DateTime initial, {
  DateTime? latest,
  bool preserveSeconds = true,
}) async {
  final day = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(1900),
    lastDate: latest ?? DateTime.now(),
  );
  if (day == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
  );
  return time == null
      ? null
      : DateTime(
          day.year,
          day.month,
          day.day,
          time.hour,
          time.minute,
          preserveSeconds ? initial.second : 0,
          preserveSeconds ? initial.millisecond : 0,
          preserveSeconds ? initial.microsecond : 0,
        );
}
