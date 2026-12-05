import '../../core/adaptive_layout.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_error_message.dart';
import '../../core/platform_browser.dart';
import '../../l10n/app_localizations.dart';
import '../countdowns/countdown_store.dart';
import 'activity_store.dart';
import 'finish_activity_screen.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.store,
    required this.childName,
    this.embedded = false,
  });
  final ActivityStore store;
  final String childName;
  final bool embedded;
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen>
    with WidgetsBindingObserver {
  late final ActivityStore store = widget.store;
  AppLocalizations get l => AppLocalizations.of(context)!;
  int tab = 0;
  String search = '';
  Timer? ticker;
  bool visible = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.addListener(changed);
    store.load();
    ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && visible) {
        setState(() {});
        if (timer.tick % 30 == 0) store.load();
      }
    });
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    visible = state == AppLifecycleState.resumed;
    if (visible) store.load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ticker?.cancel();
    store.removeListener(changed);
    store.dispose();
    super.dispose();
  }

  Future<void> action(Future<void> Function() callback) async {
    try {
      await callback();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(apiErrorMessage(e, l))));
      }
    }
  }

  Future<void> finish(Map<String, dynamic> row) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FinishActivityScreen(store: store, row: row),
      ),
    );
    if (mounted) await store.load();
  }

  Future<void> classification(String kind) async {
    var name = '';
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        actionsOverflowButtonSpacing: 8,
        title: Text(kind == 'categories' ? l.newCategory : l.newArea),
        content: TextField(
          onChanged: (value) => name = value,
          autofocus: true,
          maxLength: 120,
          decoration: InputDecoration(labelText: l.activityName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (name.trim().isNotEmpty) {
                Navigator.pop(context, name.trim());
              }
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (value != null) {
      await action(
        () => store.create('custom-activities/catalog/$kind/', {'name': value}),
      );
    }
  }

  Future<void> definition() async {
    var name = '';
    int? category;
    final areas = <int>{};
    final form = GlobalKey<FormState>();
    final payload = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, set) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.newActivity,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextFormField(
                    onChanged: (value) => name = value,
                    maxLength: 120,
                    decoration: InputDecoration(labelText: l.activityName),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? l.requiredField : null,
                  ),
                  Text(l.activityCategory),
                  Wrap(
                    runSpacing: 8,
                    spacing: 8,
                    children: [
                      for (final row in activityRows(
                        store.catalog['categories'],
                      ).where((r) => r['archived'] != true))
                        ChoiceChip(
                          label: Text(row['name'] as String),
                          selected: category == row['id'],
                          onSelected: (_) =>
                              set(() => category = row['id'] as int),
                        ),
                    ],
                  ),
                  Text(l.activityAreas),
                  Wrap(
                    runSpacing: 8,
                    spacing: 8,
                    children: [
                      for (final row in activityRows(
                        store.catalog['areas'],
                      ).where((r) => r['archived'] != true))
                        FilterChip(
                          label: Text(row['name'] as String),
                          selected: areas.contains(row['id']),
                          onSelected: (v) => set(
                            () => v
                                ? areas.add(row['id'] as int)
                                : areas.remove(row['id']),
                          ),
                        ),
                    ],
                  ),
                  FilledButton(
                    onPressed: category == null
                        ? null
                        : () {
                            if (form.currentState!.validate()) {
                              Navigator.pop(context, {
                                'name': name.trim(),
                                'category_id': category,
                                'area_ids': areas.toList(),
                              });
                            }
                          },
                    child: Text(l.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (payload != null) {
      await action(
        () => store.create('custom-activities/definitions/', payload),
      );
    }
  }

  Widget record(Map<String, dynamic> row) {
    final started = DateTime.parse(row['started_at'] as String);
    final ended = row['ended_at'] == null
        ? null
        : DateTime.parse(row['ended_at'] as String);
    final seconds = (ended ?? store.now)
        .difference(started)
        .inSeconds
        .clamp(0, 99999999);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              row['name'] as String,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(row['category_name'] as String? ?? ''),
            Text(DateFormat.yMd(locale).add_Hm().format(started.toLocal())),
            Text(
              countdownClock(seconds),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if ('${row['notes'] ?? ''}'.isNotEmpty)
              Text(row['notes'] as String),
            for (final field in activityRows(row['fields']))
              if ((row['answers'] as Map?)?[field['id']] != null)
                Text(
                  '${field['label']}: ${answerLabel(field, (row['answers'] as Map)[field['id']], l)}',
                ),
            const SizedBox(height: 12),
            if (ended == null && store.can('entries', 'change'))
              FilledButton.icon(
                onPressed: store.busy ? null : () => action(() => finish(row)),
                icon: const Icon(Icons.stop_circle_outlined),
                label: Text(l.finish),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = ListView(
      shrinkWrap: widget.embedded,
      physics: widget.embedded ? const NeverScrollableScrollPhysics() : null,
      primary: !widget.embedded,
      padding: widget.embedded ? EdgeInsets.zero : const EdgeInsets.all(16),
      children: contentWidgets(),
    );
    if (widget.embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.activitiesTab,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              IconButton(
                tooltip: l.refresh,
                onPressed: store.loading || store.busy ? null : store.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          content,
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l.customActivities),
        actions: [
          IconButton(
            tooltip: l.refresh,
            onPressed: store.loading || store.busy ? null : store.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ReadingWidth(
        maxWidth: 840,
        child: RefreshIndicator(onRefresh: store.load, child: content),
      ),
    );
  }

  List<Widget> definitionCards() => [
    for (final row in store.definitions.where(
      (r) => '${r['name']}'.toLowerCase().contains(search),
    ))
      Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                row['name'] as String,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(row['category_name'] as String),
              Text(
                activityRows(row['areas']).map((r) => r['name']).join(' · '),
              ),
              if ((row['guidance'] as Map? ?? {}).values.any(
                (v) => v is String && v.isNotEmpty,
              ))
                ExpansionTile(
                  title: Text(l.activityDetails),
                  children: [
                    for (final key in [
                      'description',
                      'materials',
                      'instructions',
                      'precautions',
                    ])
                      if ('${row['guidance']?[key] ?? ''}'.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(row['guidance'][key] as String),
                        ),
                  ],
                ),
              const SizedBox(height: 12),
              if (!widget.embedded && store.can('entries', 'add'))
                FilledButton.icon(
                  onPressed: store.busy
                      ? null
                      : () => action(() async {
                          await store.start(row);
                          if (mounted) setState(() => tab = 1);
                        }),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l.start),
                ),
            ],
          ),
        ),
      ),
  ];

  List<Widget> contentWidgets() => [
    if (!widget.embedded)
      Text(widget.childName, style: Theme.of(context).textTheme.titleMedium),
    Wrap(
      runSpacing: 8,
      spacing: 8,
      children: [
        for (final item in [
          (0, l.activityCatalog),
          (1, l.running),
          (2, l.activityHistory),
        ])
          ChoiceChip(
            label: Text(item.$2),
            selected: tab == item.$1,
            onSelected: (_) => setState(() => tab = item.$1),
          ),
      ],
    ),
    if (store.loading || store.busy) const LinearProgressIndicator(),
    if (!store.supported) Text(l.featureUnavailable),
    if (store.error != null)
      Text(
        apiErrorMessage(store.error!, l),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    if (tab == 0 && store.supported) ...[
      TextField(
        decoration: InputDecoration(
          labelText: l.activitySearch,
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (v) => setState(() => search = v.toLowerCase()),
      ),
      Wrap(
        runSpacing: 8,
        spacing: 8,
        children: [
          if (store.can('definitions', 'add'))
            TextButton.icon(
              onPressed: store.busy ? null : definition,
              icon: const Icon(Icons.add),
              label: Text(l.newActivity),
            ),
          if (store.can('categories', 'add'))
            TextButton(
              onPressed: store.busy ? null : () => classification('categories'),
              child: Text(l.newCategory),
            ),
          if (store.can('areas', 'add'))
            TextButton(
              onPressed: store.busy ? null : () => classification('areas'),
              child: Text(l.newArea),
            ),
        ],
      ),
      if (store.definitions.isEmpty && !store.loading) Text(l.activityEmpty),
      if (widget.embedded && store.can('entries', 'add'))
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final row in store.definitions.where(
              (r) => '${r['name']}'.toLowerCase().contains(search),
            ))
              FilledButton.icon(
                key: ValueKey('activity-shortcut-${row['id']}'),
                onPressed: store.busy
                    ? null
                    : () => action(() async {
                        await store.start(row);
                        if (mounted) setState(() => tab = 1);
                      }),
                icon: const Icon(Icons.play_arrow),
                label: Text(row['name'] as String),
              ),
          ],
        ),
      if (widget.embedded && store.definitions.isNotEmpty)
        ExpansionTile(
          title: Text(l.activityDetails),
          children: definitionCards(),
        )
      else if (!widget.embedded)
        ...definitionCards(),
      TextButton.icon(
        onPressed: () => action(
          () => PlatformBrowser.openSection(
            store.api.base.toString(),
            'custom-activities',
          ),
        ),
        icon: const Icon(Icons.open_in_new),
        label: Text(l.manageActivities),
      ),
    ],
    if (tab == 1) ...[
      if (store.running.isEmpty && !store.loading) Text(l.activityEmpty),
      ...store.running.map(record),
    ],
    if (tab == 2) ...[
      if (store.history.isEmpty && !store.loading) Text(l.activityEmpty),
      ...store.history.map(record),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: store.page <= 1 || store.loading
                ? null
                : () => store.load(targetPage: store.page - 1),
            child: Text(l.carePrevious),
          ),
          Text(
            NumberFormat.decimalPattern(
              Localizations.localeOf(context).toLanguageTag(),
            ).format(store.page),
          ),
          TextButton(
            onPressed: store.page * 30 >= store.total || store.loading
                ? null
                : () => store.load(targetPage: store.page + 1),
            child: Text(l.careNext),
          ),
        ],
      ),
    ],
  ];
}
