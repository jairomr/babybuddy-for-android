import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import 'milestone_store.dart';

class MilestoneOverview extends StatefulWidget {
  const MilestoneOverview({super.key, required this.store, required this.open});
  final MilestoneStore store;
  final Future<void> Function() open;
  @override
  State<MilestoneOverview> createState() => _MilestoneOverviewState();
}

class _MilestoneOverviewState extends State<MilestoneOverview>
    with WidgetsBindingObserver {
  late final MilestoneStore store = widget.store;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.addListener(update);
    store.refresh();
    timer = Timer.periodic(const Duration(minutes: 1), (_) => store.refresh());
  }

  void update() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) store.refresh();
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(update);
    store.dispose();
    super.dispose();
  }

  Future<void> open() async {
    await widget.open();
    if (mounted) await store.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.developmentalMilestones,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (store.loading) const LinearProgressIndicator(),
            if (store.error != null) Text(apiErrorMessage(store.error!, l)),
            if (!store.loading && store.error == null && store.items.isEmpty)
              Text(l.noCurrentMilestones),
            for (final item in store.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(item.text),
              ),
            TextButton.icon(
              onPressed: open,
              icon: const Icon(Icons.flag_outlined),
              label: Text(l.viewMilestones),
            ),
          ],
        ),
      ),
    );
  }
}
