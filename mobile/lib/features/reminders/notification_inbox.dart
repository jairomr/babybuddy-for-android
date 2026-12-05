import '../../core/adaptive_layout.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';
import 'reminder_service.dart';

class NotificationInboxStore extends ChangeNotifier {
  NotificationInboxStore(this.scope);
  final String? scope;
  List<Map<String, dynamic>> items = [];
  bool loading = false, failed = false, disposed = false;
  int revision = 0;
  final Set<String> saving = {};
  int get unread => items.where((row) => row['read'] != true).length;
  void changed() {
    if (!disposed) notifyListeners();
  }

  Future<void> load() async {
    if (loading || disposed) return;
    final requestedRevision = revision;
    loading = true;
    changed();
    try {
      final rows = scope == null
          ? <dynamic>[]
          : !ReminderService.supported
          ? <dynamic>[]
          : await ReminderService.channel.invokeListMethod<dynamic>(
                  'notificationHistory',
                  {'scope': scope},
                ) ??
                [];
      if (!disposed && requestedRevision == revision) {
        items = rows
            .map((row) => Map<String, dynamic>.from(row as Map))
            .toList();
        failed = false;
      }
    } catch (_) {
      if (!disposed) failed = true;
    } finally {
      loading = false;
      changed();
    }
  }

  Future<void> markRead(String key) async {
    if (scope == null || disposed || !saving.add(key)) return;
    revision++;
    changed();
    try {
      await ReminderService.channel.invokeMethod<void>('markNotificationRead', {
        'scope': scope,
        'key': key,
      });
      if (!disposed) {
        revision++;
        items = [
          for (final row in items)
            if (row['key'] == key) {...row, 'read': true} else row,
        ];
        failed = false;
      }
    } catch (_) {
      if (!disposed) failed = true;
    } finally {
      saving.remove(key);
      changed();
    }
  }

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key, required this.scope});
  final String? scope;
  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell>
    with WidgetsBindingObserver {
  late NotificationInboxStore store;
  Timer? timer;
  bool active = true;
  void changed() {
    if (mounted) setState(() {});
  }

  void initialize() {
    store = NotificationInboxStore(widget.scope)..addListener(changed);
    store.load();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    initialize();
    timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (active) store.load();
    });
  }

  @override
  void didUpdateWidget(NotificationBell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scope != widget.scope) {
      store.dispose();
      initialize();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (active) store.load();
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (!ReminderService.supported) return const SizedBox.shrink();
    return IconButton(
      key: const Key('notification-bell'),
      tooltip: store.unread == 0
          ? l.notificationInboxTitle
          : l.notificationUnreadCount(store.unread),
      icon: Badge(
        isLabelVisible: store.unread > 0,
        label: Text('${store.unread}'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () async {
        await store.load();
        if (!context.mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => NotificationInboxScreen(store: store),
          ),
        );
        if (mounted) await store.load();
      },
    );
  }
}

class NotificationInboxScreen extends StatelessWidget {
  const NotificationInboxScreen({super.key, required this.store});
  final NotificationInboxStore store;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final locale = Localizations.localeOf(context).toLanguageTag();
      return Scaffold(
        appBar: AppBar(
          title: Text(l.notificationInboxTitle),
          actions: [
            IconButton(
              onPressed: store.loading ? null : store.load,
              tooltip: l.refresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: ReadingWidth(
          maxWidth: 840,
          child: SafeArea(
            child: RefreshIndicator(
              onRefresh: store.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  Text(l.notificationInboxHint),
                  const SizedBox(height: 12),
                  if (store.failed)
                    Text(
                      l.notificationInboxFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  if (store.loading && store.items.isEmpty)
                    const Center(child: CircularProgressIndicator()),
                  if (!store.loading && !store.failed && store.items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l.notificationInboxEmpty),
                    ),
                  for (final row in store.items)
                    Card(
                      key: ValueKey(row['key']),
                      margin: const EdgeInsets.only(bottom: 12),
                      color: row['read'] == true
                          ? null
                          : Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              row['title'] as String,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(row['body'] as String),
                            const SizedBox(height: 8),
                            Text(
                              DateFormat.yMd(locale).add_Hm().format(
                                DateTime.fromMillisecondsSinceEpoch(
                                  (row['at'] as num).toInt(),
                                ),
                              ),
                            ),
                            if (row['read'] == true)
                              Text(l.notificationRead)
                            else
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: store.saving.contains(row['key'])
                                      ? null
                                      : () => store.markRead(
                                          row['key'] as String,
                                        ),
                                  icon: const Icon(Icons.done),
                                  label: Text(l.notificationMarkRead),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
