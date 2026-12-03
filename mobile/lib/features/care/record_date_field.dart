import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/care_records.dart';

class RecordDateField extends StatelessWidget {
  const RecordDateField({
    super.key,
    required this.label,
    required this.value,
    required this.hasTime,
    required this.update,
  });
  final String label, value;
  final bool hasTime;
  final ValueChanged<String> update;
  @override
  Widget build(BuildContext context) {
    final current = DateTime.tryParse(value);

    final locale = Localizations.localeOf(context).toLanguageTag();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(
        current == null
            ? '—'
            : (hasTime
                      ? DateFormat.yMd(locale).add_Hms()
                      : DateFormat.yMd(locale))
                  .format(current),
      ),
      trailing: const Icon(Icons.calendar_today_outlined),
      onTap: () async {
        final initial = current ?? DateTime.now();
        final date = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: DateTime(1900),
          lastDate: DateTime(2200),
        );
        if (date == null || !context.mounted) return;
        if (!hasTime) {
          update(careDate(date));
          return;
        }
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(initial),
        );
        if (time != null && context.mounted) {
          update(
            DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
              initial.second,
            ).toIso8601String(),
          );
        }
      },
    );
  }
}
