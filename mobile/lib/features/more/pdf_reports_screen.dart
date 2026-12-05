import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/api_error_message.dart';
import '../../core/network/care_records.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/language_select.dart';
import '../care/record_date_field.dart';
import '../notes/note_files.dart';
import 'more_store.dart';

class PdfReportsScreen extends StatefulWidget {
  const PdfReportsScreen({super.key, required this.api, required this.childId});
  final BabyBuddyApi api;
  final String childId;
  @override
  State<PdfReportsScreen> createState() => _PdfReportsScreenState();
}

class _PdfReportsScreenState extends State<PdfReportsScreen>
    with WidgetsBindingObserver {
  late final MoreStore store;
  Timer? timer;
  int days = 7;
  String? endDate, language;
  bool opening = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store = MoreStore(
      widget.api,
      widget.childId,
      'pdf-reports/?child_id=${widget.childId}',
    )..addListener(changed);
    store.load();
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!store.uncertain &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
          (store.data?['reports'] as List? ?? []).any(
            (r) => r['status'] == 'queued' || r['status'] == 'analyzing',
          )) {
        store.load();
      }
    });
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) store.load();
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(changed);
    store.dispose();
    super.dispose();
  }

  Future<void> open(Map report) async {
    setState(() => opening = true);
    try {
      await NoteFiles().open(widget.api, {
        'name': 'care-report-${report['id']}.pdf',
        'url': widget.api.base
            .resolve('api/v2/pdf-reports/${report['id']}/download/')
            .toString(),
      });
    } catch (e) {
      if (mounted) setState(() => store.error = e);
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final d = store.data;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final languages = d?['languages'] as List? ?? [];
    final selectedLanguage =
        language ??
        languages
                .where(
                  (v) =>
                      '${v['code']}'.toLowerCase() ==
                      platformLanguageTag(
                        Localizations.localeOf(context),
                      ).toLowerCase(),
                )
                .firstOrNull?['code']
            as String? ??
        languages.firstOrNull?['code'] as String?;
    final date = endDate ?? d?['today'] as String?;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.pdfReports),
        actions: [
          IconButton(
            onPressed: store.busy ? null : store.load,
            tooltip: l.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (store.busy || opening) const LinearProgressIndicator(),
          if (store.error != null) Text(apiErrorMessage(store.error!, l)),
          if (d != null) ...[
            if (d['enabled'] != true) Text(l.pdfDisabled),
            AbsorbPointer(
              absorbing: store.busy || store.uncertain,
              child: Column(
                spacing: 12,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: days,
                    decoration: InputDecoration(labelText: l.reportPeriod),
                    items: [
                      for (final n in [7, 30, 90])
                        DropdownMenuItem(
                          value: n,
                          child: Text(l.reportDays(n)),
                        ),
                    ],
                    onChanged: (v) => setState(() => days = v!),
                  ),
                  if (date != null)
                    RecordDateField(
                      label: l.reportEndDate,
                      value: date,
                      hasTime: false,
                      update: (v) => setState(() => endDate = v),
                    ),
                  DropdownButtonFormField<String>(
                    key: ValueKey(selectedLanguage),
                    initialValue: selectedLanguage,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.language),
                    items: [
                      for (final lang in languages)
                        DropdownMenuItem(
                          value: lang['code'] as String,
                          child: Text(lang['label'] as String),
                        ),
                    ],
                    onChanged: (v) => setState(() => language = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed:
                  store.busy ||
                      store.uncertain ||
                      d['enabled'] != true ||
                      date == null ||
                      selectedLanguage == null
                  ? null
                  : () async {
                      if (DateTime.parse(
                        date,
                      ).isAfter(DateTime.parse(d['today']))) {
                        setState(() => store.error = const ApiException(422));
                        return;
                      }
                      await store.write('pdf-reports/', {
                        'child_id': int.parse(widget.childId),
                        'days': days,
                        'end_date': careDate(DateTime.parse(date)),
                        'language': selectedLanguage,
                      });
                    },
              child: Text(l.generatePdf),
            ),
            const SizedBox(height: 24),
            if ((d['reports'] as List).isEmpty) Text(l.noPdfReports),
            for (final r in d['reports'] as List)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    '${l.reportDays(r['days'] as int)} · ${DateFormat.yMd(locale).format(DateTime.parse(r['end_date']))}',
                  ),
                  subtitle: Text(switch (r['status']) {
                    'ready' => l.pdfReady,
                    'failed' => l.pdfFailed,
                    'analyzing' => l.pdfGenerating,
                    _ => l.pdfQueued,
                  }),
                  trailing: r['status'] == 'ready'
                      ? IconButton(
                          onPressed: opening ? null : () => open(r),
                          tooltip: l.openPdf,
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                        )
                      : null,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
