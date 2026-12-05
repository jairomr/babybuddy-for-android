import '../more/child_profile_screen.dart';
import '../../core/offline/offline_status.dart';
import '../../core/offline/offline_projection.dart';
import '../more/diaper_inventory_screen.dart';
import '../more/pdf_reports_screen.dart';
import '../health/health_editor.dart';
import '../app_updates/app_updates.dart';
import '../app_updates/app_updates_screen.dart';
import '../health/health_kind.dart';
import '../health/health_store.dart';
import '../health/metrics_panel.dart';
import '../health/health_history.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/care_events.dart';
import '../home_widgets/home_widgets.dart';
import '../../core/adaptive_layout.dart';
import 'child_age.dart';
import '../custom_activities/activity_store.dart';
import '../custom_activities/activity_screen.dart';
import '../../l10n/language_select.dart';
import '../reminders/notification_inbox.dart';
import '../alerts/today_alerts_panel.dart';
import '../milestones/milestone_screen.dart';
import '../milestones/milestone_store.dart';
import '../baths/bath_overview.dart';
import '../baths/bath_screen.dart';
import '../baths/bath_store.dart';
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
import '../medications/treatment_screen.dart';
import '../medications/treatment_store.dart';
import 'care_editor.dart';
import 'care_store.dart';
import 'diaper_rash_choices.dart';
import 'quick_care_card.dart';
import 'latest_shortcut_time.dart';
import 'journal_countdowns.dart';
import 'journal_record_editor.dart';
import 'child_avatar.dart';
import 'labels.dart';
import 'diaper_colors.dart';
import 'diaper_choices.dart';
import 'quick_diaper_tags.dart';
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
  int summarySection = 0;
  bool journalIncidents = false;
  Timer? ticker;
  CareEventWatcher? careEvents;
  final scroll = ScrollController();
  bool handlingWidget = false;
  bool widgetLaunchFailed = false;
  String? widgetCatalog;
  CareStore get store => widget.store;
  AppLocalizations get l => AppLocalizations.of(context)!;
  ColorScheme get cs => Theme.of(context).colorScheme;
  @override
  void initState() {
    super.initState();
    store.addListener(refresh);
    final liveStore = store;
    if (liveStore is ApiCareStore && liveStore.api.supportsCareEvents) {
      careEvents = CareEventWatcher(
        connect: liveStore.api.careEvents,
        refresh: () async {
          if (!mounted || liveStore.busy || handlingWidget) {
            throw StateError('Care read deferred');
          }
          await liveStore.reload();
        },
        onExpired: () {
          if (mounted) {
            run(() async {
              throw const ApiException(401);
            });
          }
        },
      )..start();
    }
    if (HomeWidgets.supported && store is ApiCareStore) {
      HomeWidgets.channel.setMethodCallHandler((call) async {
        if (call.method == 'launch') {
          widgetLaunchFailed = false;
          await handleWidgetLaunch();
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final remote = store;
      if (mounted && remote is ApiCareStore) {
        syncWidgets();
        handleWidgetLaunch();
        offerReminders(context, remote.reminders, remote.storage);
        if (AppUpdateService.supported) checkAppUpdate(remote);
      }
    });
    WidgetsBinding.instance.addObserver(this);
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
      if (mounted && !handlingWidget) handleWidgetLaunch();
      if (ticker!.tick % 60 == 0 &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
          !store.busy) {
        final remote = store;
        if (remote is ApiCareStore) remote.reminders.syncQuietly();
      }
      if (ticker!.tick % 30 == 0 &&
          mounted &&
          !store.busy &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        unawaited(syncOffline());
      }
    });
  }

  @override
  void didUpdateWidget(covariant CareScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.theme != widget.theme) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) syncWidgets();
      });
    }
  }

  void refresh() {
    if (mounted) {
      setState(() {});
      syncWidgets();
    }
  }

  Future<void> syncOffline() async {
    final care = store;
    if (care is! ApiCareStore || care.api.offline == null || care.busy) return;
    try {
      await care.api.offline!.synchronize(probe: true);
      if (mounted &&
          !care.api.offline!.disconnected &&
          !care.api.offline!.authenticationRequired) {
        await care.reload();
      }
    } on ApiException {
      /* The persistent status exposes connection failures. */
    }
  }

  void syncWidgets() {
    final care = store;
    if (care is! ApiCareStore || !HomeWidgets.supported) return;
    final signature =
        '${HomeWidgets.scope(care)}|${care.childNames}|${care.childId}|${care.startedAt(CareKind.feeding)}|${l.localeName}|${widget.theme}|${care.dataRevision}|${care.draft(CareKind.feeding).stoppedAt}';
    if (signature == widgetCatalog) return;
    widgetCatalog = signature;
    unawaited(run(() => HomeWidgets.sync(care, l, themeMode: widget.theme)));
  }

  Future<void> handleWidgetLaunch() async {
    final care = store;
    if (!mounted ||
        handlingWidget ||
        widgetLaunchFailed ||
        care is! ApiCareStore ||
        !HomeWidgets.supported ||
        care.busy ||
        ModalRoute.of(context)?.isCurrent != true ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused) {
      return;
    }
    handlingWidget = true;
    try {
      final target = await HomeWidgets.channel
          .invokeMapMethod<Object?, Object?>('consume');
      if (target == null || !mounted) return;
      if (!HomeWidgets.accepts(care, target)) {
        await HomeWidgets.channel.invokeMethod<void>('ack');
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.widgetUnavailable)));
        return;
      }
      await care.selectChild(target['child'] as String);
      if (!mounted) return;
      if (care.childId != target['child'] ||
          !HomeWidgets.accepts(care, target)) {
        await HomeWidgets.channel.invokeMethod<void>('ack');
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.widgetUnavailable)));
        return;
      }
      await HomeWidgets.channel.invokeMethod<void>('ack');
      if (!mounted) return;
      setState(() => selected = 0);
      if (scroll.hasClients) scroll.jumpTo(0);
      if (target['action'] == 'food') {
        edit(CareKind.feeding, quickFood: true);
      } else if (target['action'] == 'feeding') {
        final start = care.startedAt(CareKind.feeding);
        final expected = DateTime.tryParse(
          target['timerStart'] as String? ?? '',
        );
        final stopped = int.tryParse(target['stoppedAt'] as String? ?? '');
        if (start != null &&
            expected != null &&
            start.isAtSameMomentAs(expected) &&
            stopped != null) {
          final draft = care.draft(CareKind.feeding);
          if (draft.stoppedTimerStart?.isAtSameMomentAs(start) != true) {
            draft.stoppedAt = DateTime.fromMillisecondsSinceEpoch(
              stopped,
            ).add(care.serverNow.difference(DateTime.now()));
            draft.stoppedTimerStart = start;
          }
          await care.persistDrafts();
          if (mounted) {
            syncWidgets();
            edit(CareKind.feeding);
          }
        }
      } else if (target['action'] == 'diaper') {
        edit(CareKind.diaper);
      }
    } on MissingPluginException {
      /* Native bridge is absent in widget tests. */
    } catch (error) {
      widgetLaunchFailed = true;
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l))));
      }
    } finally {
      handlingWidget = false;
    }
  }

  Future<void> homeWidgets() async {
    final care = store;
    if (care is! ApiCareStore) return;
    await HomeWidgets.sync(
      care,
      l,
      themeMode: widget.theme,
      includeHistory: true,
    );
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              care.childNames[care.childId] ?? '',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final item in [
              ('child', l.childShortcut, Icons.person_add_alt),
              ('feeding', l.widgetFeeding, Icons.widgets_outlined),
              ('diaper', l.widgetDiaper, Icons.widgets_outlined),
              ('food', l.solidFood, Icons.restaurant),
            ])
              ListTile(
                leading: Icon(item.$3),
                title: Text(item.$2),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await run(() async {
                    if (!await HomeWidgets.pin(care, item.$1) && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.launcherUnavailable)),
                      );
                    }
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(refresh);
    if (HomeWidgets.supported && store is ApiCareStore) {
      HomeWidgets.channel.setMethodCallHandler(null);
    }
    careEvents?.stop();
    ticker?.cancel();
    scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      careEvents?.start();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      careEvents?.stop();
    }
    if (state == AppLifecycleState.resumed && !store.busy) {
      widgetLaunchFailed = false;
      unawaited(syncOffline());
      run(store.reload);
      handleWidgetLaunch();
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
          SnackBar(
            content: Text(
              store.hasPendingWrites ? l.offlineSaved : l.savedOnServer,
            ),
          ),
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

  Future<void> openMorePage(Widget page) async {
    Navigator.pop(context);
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) await run(store.reload);
  }

  void navigate(int value) {
    setState(() => selected = value);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> openMilestones() async {
    navigate(2);
  }

  Future<void> openIncident() async {
    final care = store;
    if (care is! ApiCareStore) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => HealthEditor(
          store: HealthRecordStore(
            care.api,
            care.childId,
            HealthKind.incident,
            storage: care.storage,
            clock: () => care.serverNow,
          ),
          childName: care.childNames[care.childId] ?? '',
        ),
      ),
    );
    if (saved == true && mounted) await run(care.reload, saved: true);
  }

  Future<void> openBath() async {
    final care = store;
    if (care is! ApiCareStore) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => BathScreen(
          store: BathStore(care.api, care.childId, storage: care.storage),
          childName: care.childNames[care.childId] ?? '',
        ),
      ),
    );
    if (mounted) await run(care.reload);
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

  void edit(CareKind kind, {bool quickFood = false}) {
    if (kind == CareKind.note && store is ApiCareStore) {
      openNote();
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          CareEditor(store: store, kind: kind, quickFood: quickFood),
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

  Future<void> checkAppUpdate(ApiCareStore remote) async {
    try {
      final service = AppUpdateService(remote.api);
      final release = await service.check();
      if (!mounted || release == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l.updateAvailable}: ${release['version_name']}'),
          action: SnackBarAction(
            label: l.appUpdates,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AppUpdatesScreen(service: service),
                ),
              );
            },
          ),
        ),
      );
    } catch (_) {
      // Older or unreachable servers must not interrupt care logging.
    }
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
                runSpacing: 8,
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
              LanguageSelect(
                onChanged: (value) {
                  widget.onLocale(value);
                  Navigator.pop(sheetContext);
                },
              ),
              const Divider(),
              if (store is ApiCareStore && AppUpdateService.supported)
                ListTile(
                  leading: const Icon(Icons.system_update),
                  title: Text(l.appUpdates),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AppUpdatesScreen(
                          service: AppUpdateService(
                            (store as ApiCareStore).api,
                          ),
                        ),
                      ),
                    );
                  },
                ),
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
                      actionsOverflowButtonSpacing: 8,
                      title: Text(l.credits),
                      content: SingleChildScrollView(
                        child: SelectableText(credits),
                      ),
                      actions: [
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
              if (widget.onLogout != null) ...[
                Text(store.serverAddress),
                TextButton.icon(
                  onPressed: store.busy
                      ? null
                      : () async {
                          Navigator.pop(sheetContext);
                          careEvents?.stop();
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
                            : elapsed(
                                start,
                                store
                                            .draft(kind)
                                            .stoppedTimerStart
                                            ?.isAtSameMomentAs(start) ==
                                        true
                                    ? store.draft(kind).stoppedAt ??
                                          store.clock()
                                    : store.clock(),
                              ),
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
            DiaperContents(
              wet: draft.wet,
              solid: draft.solid,
              onWet: (v) => store.setDiaper(wet: v),
              onSolid: (v) => store.setDiaper(solid: v),
            ),
            const SizedBox(height: 12),
            DiaperColorChoices(
              value: draft.color,
              onChanged: store.busy
                  ? null
                  : (color) => setState(() => draft.color = color),
            ),
            const SizedBox(height: 12),
            DiaperRashChoices(
              value: draft.rashSeverity,
              onChanged: store.busy
                  ? null
                  : (value) => store.setDiaper(rashSeverity: value),
            ),
            const SizedBox(height: 12),
            Text(l.rashCream, style: Theme.of(context).textTheme.labelLarge),
            Wrap(
              runSpacing: 8,
              spacing: 8,
              children: [
                for (final value in [true, false])
                  ChoiceChip(
                    key: Key('rash-cream-$value'),
                    label: Text(value ? l.activityYes : l.activityNo),
                    selected: draft.rashCream == value,
                    onSelected: store.busy
                        ? null
                        : (_) => store.setDiaper(rashCream: value),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            QuickDiaperTags(key: ObjectKey(draft), store: store),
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

  Widget entryCard(CareEntry entry, {bool journal = false}) {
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
      if (journal && entry.durationSeconds > 60)
        '${l.elapsed}: ${countdownClock(entry.durationSeconds)}',
      if (!journal && entry.startedAt != null)
        elapsed(entry.startedAt!, entry.time),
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
                child: CareIcon(entry.kind, size: 24, resource: entry.resource),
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
                    if (entry.pending) Text(l.offlinePending),
                    if (entry.tags.isNotEmpty)
                      Wrap(
                        runSpacing: 8,
                        spacing: 6,
                        children: [
                          for (final tag in entry.tags) Chip(label: Text(tag)),
                        ],
                      ),
                    if (entry.noteId != null)
                      TextButton.icon(
                        onPressed: () => openNote(id: entry.noteId),
                        icon: const Icon(Icons.attach_file, size: 18),
                        label: Text(l.noteOpen),
                      ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (journal && entry.editPath != null)
                          TextButton(
                            onPressed: () async {
                              final kind = HealthKind.fromResource(
                                entry.resource,
                              );
                              final care = store;
                              if (kind != null && care is ApiCareStore) {
                                final id = int.parse(
                                  entry.webRecordId!.split(':').last,
                                );
                                final saved = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => HealthEditor(
                                      childName:
                                          care.childNames[care.childId] ?? '',
                                      store: HealthRecordStore(
                                        care.api,
                                        care.childId,
                                        kind,
                                        recordId: id,
                                        recordTime: entry.time,
                                        storage: care.storage,
                                      ),
                                    ),
                                  ),
                                );
                                if (saved == true && mounted) {
                                  await run(care.reload);
                                }
                                return;
                              }
                              if (entry.noteId != null) {
                                await openNote(id: entry.noteId);
                                return;
                              }
                              if (care is ApiCareStore) {
                                final saved = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => JournalRecordEditor(
                                      api: care.api,
                                      resource: entry.resource!,
                                      id: int.parse(
                                        entry.webRecordId!.split(':').last,
                                      ),
                                      child: care.childId,
                                      title:
                                          entry.serverLabel ??
                                          careLabel(l, entry.kind),
                                    ),
                                  ),
                                );
                                if (saved == true && mounted) {
                                  await run(care.reload);
                                }
                              }
                            },
                            child: Text(l.editRecord),
                          ),
                        if (entry.webRecordId != null &&
                            !entry.pending &&
                            !entry.webRecordId!.contains(':-'))
                          TextButton.icon(
                            onPressed: () =>
                                openPlatform(recordId: entry.webRecordId),
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: Text(l.openRecordPlatform),
                          ),
                      ],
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
  Widget quickCard(
    String title,
    Widget icon,
    String key,
    String resource,
    bool Function(CareEntry) matches,
    VoidCallback open,
  ) {
    final last = store.entries.where(matches).firstOrNull;
    return QuickCareCard(
      key: Key(key),
      title: title,
      icon: icon,
      caption: l.summarySinceLast,
      value: store is ApiCareStore
          ? LatestShortcutTime(
              key: ValueKey('${store.childId}:$resource'),
              api: (store as ApiCareStore).api,
              child: store.childId,
              resource: resource,
              revision: (store as ApiCareStore).dataRevision,
              now: store.clock(),
            )
          : Text(
              last == null
                  ? '—'
                  : summaryDuration(store.clock().difference(last.time), l),
              textAlign: TextAlign.center,
            ),
      action: l.healthRegister,
      onPressed: store.busy ? null : open,
    );
  }

  List<Widget> home() => [
    TodayAlertsPanel(
      key: ValueKey('alerts-${store.childId}'),
      care: store,
      openCalendar: openEvents,
    ),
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
    AdaptiveCards(
      children: [
        timerCard(CareKind.feeding, featured: true),
        diaperCard(),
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
        timerCard(CareKind.pumping),
        LayoutBuilder(
          builder: (context, bounds) {
            final two =
                bounds.maxWidth >= 320 &&
                MediaQuery.textScalerOf(context).scale(16) <= 22;
            final width = two ? (bounds.maxWidth - 12) / 2 : bounds.maxWidth;
            final shortcuts = [
              if (store case final ApiCareStore care)
                BathOverview(
                  key: ValueKey('bath-${care.childId}'),
                  store: BathStore(
                    care.api,
                    care.childId,
                    storage: care.storage,
                  ),
                  open: openBath,
                ),
              quickCard(
                l.solidFood,
                const CareIcon(
                  CareKind.feeding,
                  asset: 'assets/legacy_icons/solid_food.png',
                  size: 32,
                ),
                'quick-food',
                'feedings',
                (e) => e.food == Food.solidFood,
                () => edit(CareKind.feeding, quickFood: true),
              ),
              if (store is ApiCareStore)
                quickCard(
                  l.healthIncident,
                  const Icon(Icons.assignment_outlined, size: 32),
                  'quick-incident',
                  'incidents',
                  (e) => e.resource == 'incidents',
                  openIncident,
                ),
              quickCard(
                l.note,
                const CareIcon(CareKind.note, size: 32),
                'quick-note',
                'notes',
                (e) =>
                    e.resource == 'notes' ||
                    (e.resource == null && e.kind == CareKind.note),
                () => edit(CareKind.note),
              ),
            ];
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final card in shortcuts)
                  SizedBox(width: width, child: card),
              ],
            );
          },
        ),
      ],
    ),
    heading(
      l.recentCare,
      more: () {
        summarySection = 2;
        journalIncidents = false;
        navigate(4);
      },
    ),
    if (store.entries.isEmpty)
      emptyHistory()
    else
      ...store.entries.take(3).map(entryCard),
  ];
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final age = childAgeLabel(
      store.childBirthDate(store.childId),
      store.clock(),
      l,
    );
    final wide = MediaQuery.sizeOf(context).width >= expandedNavigationWidth;
    final destinations = [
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
        key: const Key('milestones-tab'),
        icon: const Icon(Icons.flag_outlined),
        selectedIcon: const Icon(Icons.flag),
        label: l.milestonesTab,
      ),
      NavigationDestination(
        key: const Key('activities-tab'),
        icon: const Icon(Icons.extension_outlined),
        selectedIcon: const Icon(Icons.extension),
        label: l.activitiesTab,
      ),
      NavigationDestination(
        icon: const Icon(Icons.insights_outlined),
        selectedIcon: const Icon(Icons.insights),
        label: l.summaryTitle,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: true,
        leadingWidth: 104,
        leading: Row(
          children: [
            SizedBox(
              width: 56,
              child: Builder(
                builder: (context) => IconButton(
                  key: const Key('open-more-menu'),
                  tooltip: l.moreMenu,
                  icon: const Icon(Icons.add),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ),
            if (store is ApiCareStore &&
                (store as ApiCareStore).api.offline != null)
              OfflineStatus(
                client: (store as ApiCareStore).api.offline!,
                onSync: syncOffline,
                onEdit: (operation) async {
                  final path = operation['path'] as String;
                  final parts = path.split('/');
                  final values = operationValues(operation);
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => JournalRecordEditor(
                        api: (store as ApiCareStore).api,
                        resource: parts[2],
                        id: int.tryParse(parts[3]),
                        child: '${values['child'] ?? store.childId}',
                        title: offlineOperationTitle(path, l),
                        offlineOperationId: operation['id'] as int,
                      ),
                    ),
                  );
                  if (mounted) await run(store.reload);
                },
              ),
          ],
        ),
        title: const Text(
          'babybuddy.',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.6),
        ),
        actions: [
          IconButton(
            key: const Key('open-calendar'),
            tooltip: l.calendarTitle,
            onPressed: store is ApiCareStore && store.childId.isNotEmpty
                ? openEvents
                : null,
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          NotificationBell(
            scope: store is ApiCareStore
                ? (store as ApiCareStore).reminders.gaps.scope
                : null,
          ),
          IconButton(
            onPressed: settings,
            icon: const Icon(Icons.settings_outlined),
            tooltip: l.settings,
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              ListTile(
                title: Text(
                  l.moreMenu,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                subtitle: Text(store.childNames[store.childId] ?? l.noChildren),
                trailing: Builder(
                  builder: (context) => IconButton(
                    tooltip: l.cancel,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
              const Divider(),
              if (store case final ApiCareStore care) ...[
                ListTile(
                  key: const Key('more-child-profile'),
                  enabled: care.childId.isNotEmpty,
                  leading: const Icon(Icons.child_care),
                  title: Text(l.childProfile),
                  onTap: () => openMorePage(
                    ChildProfileScreen(api: care.api, childId: care.childId),
                  ),
                ),
                ListTile(
                  key: const Key('more-diaper-stock'),
                  enabled: care.childId.isNotEmpty,
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(l.diaperStock),
                  onTap: () => openMorePage(
                    DiaperInventoryScreen(api: care.api, childId: care.childId),
                  ),
                ),
                ListTile(
                  key: const Key('more-pdf-reports'),
                  enabled: care.childId.isNotEmpty,
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(l.pdfReports),
                  onTap: () => openMorePage(
                    PdfReportsScreen(api: care.api, childId: care.childId),
                  ),
                ),
              ],
              ListTile(
                key: const Key('more-metrics'),
                leading: const Icon(Icons.monitor_weight_outlined),
                title: Text(l.healthMetrics),
                onTap: () {
                  Navigator.pop(context);
                  summarySection = 3;
                  navigate(4);
                },
              ),
              ListTile(
                key: const Key('more-incidents'),
                enabled: store is ApiCareStore && store.childId.isNotEmpty,
                leading: const Icon(Icons.assignment_outlined),
                title: Text(l.healthIncidents),
                onTap: () {
                  Navigator.pop(context);
                  openIncident();
                },
              ),
            ],
          ),
        ),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            Container(
              width: 112,
              color: cs.surface,
              child: SingleChildScrollView(
                child: SizedBox(
                  height: (MediaQuery.sizeOf(context).height - 112).clamp(
                    520 * MediaQuery.textScalerOf(context).scale(16) / 16,
                    double.infinity,
                  ),
                  child: NavigationRail(
                    minWidth: 112,
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: selected,
                    onDestinationSelected: navigate,
                    destinations: [
                      for (final destination in destinations)
                        NavigationRailDestination(
                          icon: KeyedSubtree(
                            key: destination.key,
                            child: destination.icon,
                          ),
                          selectedIcon: destination.selectedIcon,
                          label: SizedBox(
                            width: 88,
                            child: Text(
                              destination.label,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            key: const ValueKey('care-content'),
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1120 : 800),
                  child: ListView(
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              DateFormat.MMMMEEEEd(
                                locale,
                              ).format(store.clock()),
                              style: Theme.of(context).textTheme.labelLarge,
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
                          subtitle: age != null ? Text(age) : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (HomeWidgets.supported &&
                                  store is ApiCareStore &&
                                  store.childNames.isNotEmpty)
                                IconButton(
                                  tooltip: l.homeWidgets,
                                  onPressed: store.busy
                                      ? null
                                      : () => run(homeWidgets),
                                  icon: const Icon(Icons.widgets_outlined),
                                ),
                              const Icon(Icons.unfold_more_rounded),
                            ],
                          ),
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            builder: (sheetContext) => SafeArea(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l.selectChild,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  for (final child in store.childNames.entries)
                                    ListTile(
                                      leading: ChildAvatar(
                                        name: child.value,
                                        photo: store.childPhoto(child.key),
                                      ),
                                      title: Text(child.value),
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
                      if (selected == 0 && store.childNames.isNotEmpty)
                        ...home(),
                      if (selected == 2 && store.childNames.isNotEmpty)
                        if (store case final ApiCareStore care)
                          MilestoneScreen(
                            key: ValueKey('milestone-tab:${care.childId}'),
                            store: MilestoneStore(
                              care.api,
                              care.childId,
                              clock: () => care.serverNow,
                            ),
                            childName: care.childNames[care.childId] ?? '',
                            embedded: true,
                          )
                        else
                          Text(l.milestonesConnect),
                      if (selected == 1) ...[
                        Text(
                          l.medications,
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(l.medicationHint),
                        if (store case final ApiCareStore care)
                          OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TreatmentScreen(
                                  store: TreatmentStore(care),
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.medication_outlined),
                            label: Text(l.treatments),
                          ),
                        const SizedBox(height: 20),
                        Wrap(
                          runSpacing: 8,
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text(l.next30Hours),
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
                        if ((days == 1
                                ? store.medicationForecast()
                                : store.dosesForDays(days))
                            .isEmpty)
                          Text(l.noneScheduled),
                        AdaptiveCards(
                          children: [
                            for (final dose
                                in (days == 1
                                    ? store.medicationForecast()
                                    : store.dosesForDays(days)))
                              DoseCard(
                                key: ValueKey(dose.id),
                                dose: dose,
                                store: store,
                              ),
                          ],
                        ),
                      ],
                      if (selected == 3 && store.childNames.isNotEmpty)
                        if (store case final ApiCareStore care)
                          ActivityScreen(
                            key: ValueKey('activities-${care.childId}'),
                            store: ActivityStore(
                              care.api,
                              care.childId,
                              storage: care.storage,
                              clock: care.clock,
                            ),
                            childName: care.childNames[care.childId] ?? '',
                            embedded: true,
                          )
                        else
                          Text(l.featureUnavailable),
                      if (selected == 4)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SegmentedButton<int>(
                                key: const Key('summary-sections'),
                                showSelectedIcon: false,
                                style: SegmentedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                ),
                                segments: [
                                  ButtonSegment(
                                    value: 0,
                                    label: Text(l.healthCare),
                                  ),
                                  ButtonSegment(
                                    value: 1,
                                    label: Text(l.summaryTitle),
                                  ),
                                  ButtonSegment(
                                    value: 2,
                                    label: Text(l.history),
                                  ),
                                  ButtonSegment(
                                    value: 3,
                                    label: Text(l.healthMetrics),
                                  ),
                                ],
                                selected: {summarySection},
                                onSelectionChanged: (values) {
                                  setState(
                                    () => summarySection = values.single,
                                  );
                                  if (scroll.hasClients) scroll.jumpTo(0);
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (summarySection == 3 &&
                                store.childNames.isNotEmpty)
                              if (store case final ApiCareStore care)
                                MetricsPanel(
                                  key: ValueKey('metrics:${care.childId}'),
                                  care: care,
                                )
                              else
                                Text(l.featureUnavailable),
                            if (summarySection < 2 &&
                                store.childNames.isNotEmpty)
                              SummaryPanel(
                                key: ValueKey(
                                  'summary:${store.childId}:$summarySection',
                                ),
                                care: store,
                                showInsights: summarySection == 1,
                                insightsOnly: summarySection == 1,
                              ),

                            if (summarySection == 2) ...[
                              const SizedBox(height: 8),
                              Text(
                                l.history,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(l.journalHint),
                              if (store.serverAddress.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  key: const Key('open-platform'),
                                  onPressed: openPlatform,
                                  icon: const Icon(Icons.open_in_new),
                                  label: Text(l.openPlatform),
                                ),
                              ],
                              const SizedBox(height: 20),
                              if (store is ApiCareStore) ...[
                                Wrap(
                                  runSpacing: 8,
                                  spacing: 8,
                                  children: [
                                    ChoiceChip(
                                      label: Text(l.healthAll),
                                      selected: !journalIncidents,
                                      onSelected: (_) => setState(
                                        () => journalIncidents = false,
                                      ),
                                    ),
                                    ChoiceChip(
                                      key: const Key('journal-incidents'),
                                      label: Text(l.healthIncidents),
                                      selected: journalIncidents,
                                      onSelected: (_) => setState(
                                        () => journalIncidents = true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (journalIncidents && store is ApiCareStore)
                                HealthHistoryPanel(
                                  childName: store.childNames[store.childId],
                                  onChanged: () => run(store.reload),
                                  key: ValueKey(
                                    'incident-history:${store.childId}',
                                  ),
                                  store: HealthHistoryStore(
                                    (store as ApiCareStore).api,
                                    store.childId,
                                    HealthKind.incident,
                                    storage: (store as ApiCareStore).storage,
                                  ),
                                )
                              else if (store case final ApiCareStore care)
                                JournalCountdowns(
                                  key: ValueKey(care.childId),
                                  care: care,
                                  entryCard: (e) => entryCard(e, journal: true),
                                  empty: emptyHistory,
                                )
                              else if (store.entries.isEmpty)
                                emptyHistory()
                              else
                                ...store.entries.map(entryCard),
                              if (!journalIncidents &&
                                  store is ApiCareStore &&
                                  (store as ApiCareStore).hasMore)
                                TextButton(
                                  onPressed: store.busy
                                      ? null
                                      : () => run(
                                          (store as ApiCareStore).loadMore,
                                        ),
                                  child: Text(l.loadMore),
                                ),
                            ],
                          ],
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: selected,
              onDestinationSelected: navigate,
              destinations: destinations,
            ),
    );
  }
}
