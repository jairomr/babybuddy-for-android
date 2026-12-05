import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';
import '../care/care_store.dart';
import '../../core/network/api_error_message.dart';

class DoseCard extends StatefulWidget {
  const DoseCard({
    super.key,
    required this.dose,
    required this.store,
    this.alert = false,
  });
  final ScheduledDose dose;
  final CareStore store;
  final bool alert;
  @override
  State<DoseCard> createState() => _DoseCardState();
}

class _DoseCardState extends State<DoseCard> {
  bool confirming = false;
  bool sending = false;
  bool earlier = false;
  bool skipping = false;
  DateTime? actual;
  String? error;
  Future<void> chooseTime() async {
    final now = widget.store.clock();
    final day = await showDatePicker(
      context: context,
      initialDate: actual ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(actual ?? now),
    );
    if (time == null || !mounted) return;
    setState(() {
      actual = DateTime(day.year, day.month, day.day, time.hour, time.minute);
      error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.MMMd(locale).add_Hm();
    final dose = widget.dose;
    final future = dose.scheduledAt.isAfter(widget.store.clock());
    return Card(
      shape: widget.alert
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(
                color: future || dose.asNeeded ? cs.tertiary : cs.error,
              ),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.alert && !dose.resolved)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  dose.asNeeded
                      ? l.asNeededReminder
                      : future
                      ? l.todayDoseSoon
                      : l.todayDoseOverdue,
                  style: TextStyle(
                    color: future || dose.asNeeded ? cs.tertiary : cs.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.medication_outlined,
                    color: cs.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dose.title ?? l.medications,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (dose.detail?.isNotEmpty == true)
                        Text(
                          dose.detail!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              dose.unscheduled
                  ? l.recordOnlyTreatment
                  : dose.asNeeded
                  ? l.asNeededReminder
                  : l.scheduledAt(date.format(dose.scheduledAt)),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(
              widget.store.childNames[dose.childId] ?? '',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (dose.pending)
              Text(l.offlinePending)
            else if (dose.skippedAt != null)
              Text(
                l.doseNotGiven,
                style: Theme.of(context).textTheme.titleSmall,
              )
            else if (dose.takenAt != null)
              Row(
                children: [
                  Icon(Icons.check_circle, color: cs.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.givenAt(date.format(dose.takenAt!)),
                      style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              )
            else if (!dose.canConfirm)
              Text(l.cannotConfirm)
            else if (!confirming)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => setState(() {
                      confirming = true;
                      earlier = false;
                      skipping = false;
                      error = null;
                    }),
                    child: Text(l.givenNow),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      confirming = true;
                      earlier = true;
                      skipping = false;
                      error = null;
                      actual = null;
                    }),
                    child: Text(l.givenEarlier),
                  ),
                  if (dose.canSkip)
                    TextButton.icon(
                      onPressed: widget.store.busy
                          ? null
                          : () => setState(() {
                              confirming = true;
                              skipping = true;
                              earlier = false;
                              error = null;
                            }),
                      icon: const Icon(Icons.skip_next_outlined),
                      label: Text(l.skipDose),
                    ),
                ],
              )
            else ...[
              Text(
                skipping
                    ? l.skipDoseHint
                    : future
                    ? l.earlyHint
                    : l.realConfirmHint,
              ),
              if (earlier)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: OutlinedButton.icon(
                    onPressed: chooseTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      actual == null ? l.chooseTime : date.format(actual!),
                    ),
                  ),
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!, style: TextStyle(color: cs.error)),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed:
                        sending ||
                            widget.store.busy ||
                            (earlier && actual == null)
                        ? null
                        : () async {
                            setState(() => sending = true);
                            try {
                              if (skipping) {
                                await widget.store.skipDose(dose);
                              } else {
                                await widget.store.confirmDose(
                                  dose,
                                  actualTime: earlier ? actual : null,
                                  allowEarly: future,
                                );
                              }
                              if (!context.mounted) return;
                              setState(() => confirming = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    skipping ? l.doseNotGiven : l.realDoseSaved,
                                  ),
                                ),
                              );
                            } on FormatException {
                              if (mounted) setState(() => error = l.futureTime);
                            } on StateError {
                              if (mounted) {
                                setState(() => error = l.doseConflict);
                              }
                            } catch (e) {
                              if (mounted) {
                                setState(() => error = apiErrorMessage(e, l));
                              }
                            } finally {
                              if (mounted) setState(() => sending = false);
                            }
                          },
                    child: Text(skipping ? l.confirmSkipDose : l.confirmDose),
                  ),
                  TextButton(
                    onPressed: sending
                        ? null
                        : () => setState(() => confirming = false),
                    child: Text(l.cancel),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
