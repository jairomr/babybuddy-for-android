import '../notes/notes_screen.dart';
import '../notes/notes_store.dart';
import '../reminders/care_gap_settings_screen.dart';
import '../summary/summary_panel.dart';
import '../reminders/reminder_prompt.dart';
import 'dart:async';
import '../../core/platform_browser.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/care_icon.dart';
import '../../l10n/app_localizations.dart';
import '../medications/dose_card.dart';
import 'care_editor.dart';
import 'care_store.dart';
import 'child_avatar.dart';
import 'labels.dart';
import 'diaper_colors.dart';
import 'api_care_store.dart';
import '../countdowns/countdown_store.dart';
import '../countdowns/countdown_screen.dart';
import '../../core/network/api_error_message.dart';
import '../events/events_screen.dart';
import '../events/events_store.dart';

class CareScreen extends StatefulWidget {
  const CareScreen({
    super.key,
    required this.store,
    required this.theme,
    required this.onTheme,
    required this.onLocale,
    this.onLogout,
  });
  final Future<void> Function()? onLogout;
  final CareStore store;
  final ThemeMode theme;
  final ValueChanged<ThemeMode> onTheme;
  final ValueChanged<Locale?> onLocale;
  @override
  State<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends State<CareScreen> with WidgetsBindingObserver {
  int selected = 0;
  int days = 1;
  Timer? ticker;
  final scroll = ScrollController();
  CareStore get store => widget.store;
  AppLocalizations get l => AppLocalizations.of(context)!;
  ColorScheme get cs => Theme.of(context).colorScheme;
  @override
  void initState() {
    super.initState();
    store.addListener(refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final remote = store;
      if (mounted && remote is ApiCareStore) {
        offerReminders(context, remote.reminders, remote.storage);
      }
    });
    WidgetsBinding.instance.addObserver(this);
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
      if (ticker!.tick % 60 == 0 &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
          !store.busy) {
        final remote = store;
        if (remote is ApiCareStore) remote.reminders.syncQuietly();
      }
    });
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(refresh);
    ticker?.cancel();
    scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !store.busy) {
      run(store.reload);
    } else if (state == AppLifecycleState.inactive) {
      run(store.persistDrafts);
    }
  }

  Future<void> run(
    FutureOr<void> Function() action, {
    bool saved = false,
  }) async {
    try {
      await action();
      if (saved && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(store.isDemo ? l.saveDemo : l.savedOnServer)),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErrorMessage(error, l)),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    }
  }

  Future<void> openPlatform({String? recordId}) async {
    try {
      await PlatformBrowser.open(store.serverAddress, recordId: recordId);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.browserError)));
    }
  }

  void openCountdowns({bool history = false}) {
    final remote = store;
    if (remote is! ApiCareStore || remote.childId.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CountdownScreen(
          reminders: remote.reminders,
          store: CountdownStore(
            remote.api,
            childId: remote.childId,
            childName: remote.childNames[remote.childId] ?? '',
            storage: remote.storage,
            onActivityChanged: remote.reminders.updateCountdown,
          ),
          initialTab: history ? 2 : 0,
        ),
      ),
    );
  }

  Future<void> openEvents() async {
    final remote = store;
    if (remote is! ApiCareStore || remote.childId.isEmpty) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => EventsScreen(
          store: EventsStore(remote.api, remote.childId),
          reminders: remote.reminders,
          childName: remote.childNames[remote.childId] ?? '',
        ),
      ),
    );
    if (mounted) run(store.reload);
  }

  void navigate(int value) {
    setState(() => selected = value);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> openNote({String? id}) async {
    final care = store;
    if (care is! ApiCareStore) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NotesScreen(
          store: NotesStore(
            care.api,
            care.childId,
            id: id,
            initialText: id == null ? care.draft(CareKind.note).notes : '',
            storage: care.storage,
            clock: () => care.serverNow,
          ),
          childName: care.childNames[care.childId] ?? '',
        ),
      ),
    );
    if (saved == true && mounted) {
      if (id == null) {
        care.clearDraft(CareKind.note);
        await care.persistDrafts();
      }
      if (mounted) await run(care.reload, saved: true);
    }
  }

  void edit(CareKind kind) {
    if (kind == CareKind.note && store is ApiCareStore) {
      openNote();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CareEditor(store: store, kind: kind),
    );
  }

  void editNotes(CareKind kind) {
    final draft = store.draft(kind);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: draft.notes,
                autofocus: true,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.notes),
                onChanged: (value) => draft.notes = value,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(l.close),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> settings() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.settings,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              Text(
                l.appearance,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final mode in ThemeMode.values)
                    ChoiceChip(
                      label: Text(switch (mode) {
                        ThemeMode.system => l.system,
                        ThemeMode.light => l.light,
                        ThemeMode.dark => l.dark,
                      }),
                      selected: widget.theme == mode,
                      onSelected: (_) {
                        widget.onTheme(mode);
                        Navigator.pop(sheetContext);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(l.language, style: Theme.of(context).textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () {
                      widget.onLocale(const Locale('pt'));
                      Navigator.pop(sheetContext);
                    },
                    child: Text(l.portuguese),
                  ),
                  TextButton(
                    onPressed: () {
                      widget.onLocale(const Locale('en'));
                      Navigator.pop(sheetContext);
                    },
                    child: Text(l.english),
                  ),
                ],
              ),
              const Divider(),
              if (store is ApiCareStore && store.childId.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(l.gapTitle),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    final care = store as ApiCareStore;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CareGapSettingsScreen(
                          service: care.reminders,
                          childId: care.childId,
                          childName:
                              care.childNames[care.childId] ?? care.childId,
                        ),
                      ),
                    );
                  },
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.favorite_outline),
                title: Text(l.credits),
                subtitle: Text(l.creditsHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final credits = await rootBundle.loadString(
                    'assets/credits/credits.txt',
                  );
                  if (!sheetContext.mounted) return;
                  showDialog<void>(
                    context: sheetContext,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(l.credits),
                      content: SingleChildScrollView(
                        child: SelectableText(credits),
                      ),
                      actions: [
                        if (!store.isDemo)
                          IconButton(
                            onPressed: store.busy
                                ? null
                                : () => run(store.reload),
                            tooltip: l.refresh,
                            icon: const Icon(Icons.refresh),
                          ),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: Text(l.close),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              if (store.isDemo) Text(l.demoDescription),
              if (!store.isDemo) ...[
                Text(store.serverAddress),
                TextButton.icon(
                  onPressed: store.busy
                      ? null
                      : () async {
                          Navigator.pop(sheetContext);
                          await run(widget.onLogout!);
                        },
                  icon: const Icon(Icons.logout),
                  label: Text(l.signOut),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget heading(String title, {VoidCallback? more}) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 14),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (more != null) TextButton(onPressed: more, child: Text(l.viewAll)),
      ],
    ),
  );
  Widget timerCard(CareKind kind, {bool featured = false}) {
    final start = store.startedAt(kind);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fill = featured
        ? (dark ? const Color(0xff513c34) : const Color(0xfff8e3d5))
        : cs.surface;
    return Card(
      color: fill,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surface.withValues(alpha: .65),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: CareIcon(kind, size: featured ? 34 : 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        careLabel(l, kind),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        start == null ? l.ready : l.running,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (featured) ...[
              const SizedBox(height: 20),
              Text(l.timerHint, style: Theme.of(context).textTheme.bodyMedium),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: l.elapsed,
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        start == null
                            ? '00:00:00'
                            : elapsed(start, store.clock()),
                        style: TextStyle(
                          fontSize: featured ? 38 : 27,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -1,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.notes,
                  onPressed: () => editNotes(kind),
                  icon: const CareIcon(CareKind.note, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: Key('timer-${kind.name}'),
                onPressed: store.busy
                    ? null
                    : () {
                        if (start == null) {
                          run(() => store.start(kind));
                        } else if (kind == CareKind.sleep ||
                            kind == CareKind.tummyTime) {
                          run(() => store.save(kind), saved: true);
                        } else {
                          edit(kind);
                        }
                      },
                icon: Icon(
                  start == null ? Icons.play_arrow_rounded : Icons.stop_rounded,
                ),
                label: Text(start == null ? l.start : l.finish),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget diaperCard() {
    final draft = store.draft(CareKind.diaper);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CareIcon(CareKind.diaper, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.diaper,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => SafeArea(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          0,
                          24,
                          24 + MediaQuery.viewInsetsOf(context).bottom,
                        ),
                        child: TextFormField(
                          initialValue: draft.notes,
                          autofocus: true,
                          maxLines: 3,
                          decoration: InputDecoration(labelText: l.notes),
                          onChanged: (v) => draft.notes = v,
                        ),
                      ),
                    ),
                  ),
                  tooltip: l.notes,
                  icon: const CareIcon(CareKind.note, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilterChip(
                  avatar: const CareIcon(
                    CareKind.diaper,
                    asset: 'assets/legacy_icons/wet.png',
                    size: 23,
                  ),
                  label: Text(l.wet),
                  selected: draft.wet,
                  onSelected: (v) => store.setDiaper(wet: v),
                ),
                FilterChip(
                  avatar: const CareIcon(
                    CareKind.diaper,
                    asset: 'assets/legacy_icons/poop.png',
                    size: 23,
                  ),
                  label: Text(l.solid),
                  selected: draft.solid,
                  onSelected: (v) => store.setDiaper(solid: v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l.diaperColor, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final color in ['', ...diaperColors.keys])
                  ChoiceChip(
                    key: Key('diaper-color-$color'),
                    avatar: color.isEmpty
                        ? null
                        : Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: diaperColors[color],
                              shape: BoxShape.circle,
                              border: Border.all(color: cs.outline),
                            ),
                          ),
                    label: Text(diaperColorLabel(l, color)),
                    selected: draft.color == color,
                    onSelected: store.busy
                        ? null
                        : (_) => setState(() => draft.color = color),
                  ),
              ],
            ),
            if (draft.wet || draft.solid) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('save-diaper'),
                  onPressed: store.busy
                      ? null
                      : () =>
                            run(() => store.save(CareKind.diaper), saved: true),
                  icon: const Icon(Icons.check),
                  label: Text(l.save),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget entryCard(CareEntry entry) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final details = [
      ...entry.details,
      if (entry.color.isNotEmpty) diaperColorLabel(l, entry.color),
      if (entry.food != null) foodLabel(l, entry.food!),
      if (entry.method != null) methodLabel(l, entry.method!),
      if (entry.wet) l.wet,
      if (entry.solid) l.solid,
      if (entry.amount != null)
        NumberFormat.decimalPattern(locale).format(entry.amount),
      if (entry.startedAt != null) elapsed(entry.startedAt!, entry.time),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: CareIcon(entry.kind, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.serverLabel ?? careLabel(l, entry.kind),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      DateFormat.MMMd(locale).add_Hm().format(entry.time),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (details.isNotEmpty) Text(details.join(' · ')),
                    if (entry.notes.isNotEmpty) Text(entry.notes),
                    if (entry.tags.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final tag in entry.tags) Chip(label: Text(tag)),
                        ],
                      ),
                    if (entry.noteId != null && !store.isDemo)
                      TextButton.icon(
                        onPressed: () => openNote(id: entry.noteId),
                        icon: const Icon(Icons.attach_file, size: 18),
                        label: Text(l.noteOpen),
                      ),
                    if (!store.isDemo && entry.webRecordId != null)
                      TextButton.icon(
                        onPressed: () =>
                            openPlatform(recordId: entry.webRecordId),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: Text(l.openRecordPlatform),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget emptyHistory() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Center(
      child: Column(
        children: [
          Icon(Icons.auto_stories_outlined, size: 40, color: cs.primary),
          const SizedBox(height: 16),
          Text(l.noEntries, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(l.noEntriesHint, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
  List<Widget> home() => [
    Text(l.dayTogether, style: Theme.of(context).textTheme.headlineLarge),
    const SizedBox(height: 6),
    Text(l.greeting, style: TextStyle(color: cs.onSurfaceVariant)),
    if (store is ApiCareStore)
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: FilledButton.tonalIcon(
          onPressed: openEvents,
          icon: const Icon(Icons.event_outlined),
          label: Text(l.eventsTitle),
        ),
      ),
    if (store is ApiCareStore)
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: OutlinedButton.icon(
          onPressed: () => openCountdowns(),
          icon: const Icon(Icons.hourglass_empty),
          label: Text(l.countdowns),
        ),
      ),
    heading(l.quickCare),
    timerCard(CareKind.feeding, featured: true),
    const SizedBox(height: 12),
    LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns =
            constraints.maxWidth >= 340 &&
            MediaQuery.textScalerOf(context).scale(16) <= 22;
        if (!twoColumns) {
          return Column(
            children: [
              timerCard(CareKind.sleep),
              const SizedBox(height: 12),
              timerCard(CareKind.tummyTime),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: timerCard(CareKind.sleep)),
            const SizedBox(width: 12),
            Expanded(child: timerCard(CareKind.tummyTime)),
          ],
        );
      },
    ),
    const SizedBox(height: 12),
    diaperCard(),
    const SizedBox(height: 12),
    timerCard(CareKind.pumping),
    const SizedBox(height: 12),
    OutlinedButton.icon(
      onPressed: () => edit(CareKind.note),
      icon: const CareIcon(CareKind.note, size: 20),
      label: Text(l.note),
    ),
    heading(l.medicationsToday, more: () => navigate(1)),
    ...store
        .dosesForDays(1)
        .map(
          (dose) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DoseCard(key: ValueKey(dose.id), dose: dose, store: store),
          ),
        ),
    heading(l.recentCare, more: () => navigate(2)),
    if (store.entries.isEmpty)
      emptyHistory()
    else
      ...store.entries.take(3).map(entryCard),
  ];
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_outline, color: cs.primary),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'babybuddy.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: settings,
            icon: const Icon(Icons.tune_rounded),
            tooltip: l.settings,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DateFormat.MMMMEEEEd(locale).format(store.clock()),
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    if (store.isDemo)
                      Tooltip(
                        message: l.demoDescription,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: cs.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            child: Text(
                              l.demo,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: cs.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    leading: ChildAvatar(
                      name: store.childNames[store.childId] ?? '',
                      photo: store.childPhoto(store.childId),
                    ),
                    title: Text(
                      store.childNames[store.childId] ?? l.noChildren,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: store.isDemo ? Text(l.sampleChild) : null,
                    trailing: const Icon(Icons.unfold_more_rounded),
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      builder: (sheetContext) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l.selectChild,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            for (final child in store.childNames.entries)
                              ListTile(
                                leading: ChildAvatar(
                                  name: child.value,
                                  photo: store.childPhoto(child.key),
                                ),
                                title: Text(child.value),
                                subtitle: store.isDemo
                                    ? Text(l.sampleChild)
                                    : null,
                                trailing: child.key == store.childId
                                    ? const Icon(Icons.check)
                                    : null,
                                onTap: () {
                                  run(() => store.selectChild(child.key));
                                  Navigator.pop(sheetContext);
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (store.busy) const LinearProgressIndicator(),
                if (selected == 3 && store.childNames.isNotEmpty)
                  SummaryPanel(
                    key: ValueKey('summary:${store.childId}'),
                    care: store,
                  ),
                if (selected == 0 && store.childNames.isNotEmpty) ...home(),
                if (selected == 1) ...[
                  Text(
                    l.medications,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(l.medicationHint),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(l.todayFilter),
                        selected: days == 1,
                        onSelected: (_) => setState(() => days = 1),
                      ),
                      ChoiceChip(
                        label: Text(l.nextDays),
                        selected: days == 3,
                        onSelected: (_) => setState(() => days = 3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (store.dosesForDays(days).isEmpty) Text(l.noneScheduled),
                  ...store
                      .dosesForDays(days)
                      .map(
                        (dose) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DoseCard(
                            key: ValueKey(dose.id),
                            dose: dose,
                            store: store,
                          ),
                        ),
                      ),
                ],
                if (selected == 2) ...[
                  Text(
                    l.history,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(l.journalHint),
                  if (store is ApiCareStore)
                    TextButton.icon(
                      onPressed: () => openCountdowns(history: true),
                      icon: const Icon(Icons.hourglass_empty),
                      label: Text(l.countdownHistory),
                    ),
                  if (!store.isDemo) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('open-platform'),
                      onPressed: openPlatform,
                      icon: const Icon(Icons.open_in_new),
                      label: Text(l.openPlatform),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (store.entries.isEmpty)
                    emptyHistory()
                  else
                    ...store.entries.map(entryCard),
                  if (store is ApiCareStore && (store as ApiCareStore).hasMore)
                    TextButton(
                      onPressed: store.busy
                          ? null
                          : () => run((store as ApiCareStore).loadMore),
                      child: Text(l.loadMore),
                    ),
                ],
                const SizedBox(height: 24),
                if (store.isDemo)
                  Text(
                    l.demoDescription,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: navigate,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.wb_sunny_outlined),
            selectedIcon: const Icon(Icons.wb_sunny),
            label: l.today,
          ),
          NavigationDestination(
            icon: const Icon(Icons.medication_outlined),
            selectedIcon: const Icon(Icons.medication),
            label: l.medications,
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_stories_outlined),
            selectedIcon: const Icon(Icons.auto_stories),
            label: l.history,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: l.summaryTitle,
          ),
        ],
      ),
    );
  }
}
