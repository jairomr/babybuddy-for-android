import 'dart:async';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../summary/summary_panel.dart';
import 'bath_store.dart';
import '../care/quick_care_card.dart';

class BathOverview extends StatefulWidget {
  const BathOverview({super.key, required this.store, required this.open});
  final BathStore store;
  final Future<void> Function() open;
  @override
  State<BathOverview> createState() => _BathOverviewState();
}

class _BathOverviewState extends State<BathOverview> {
  Timer? ticker;
  late final BathStore store = widget.store;
  @override
  void initState() {
    super.initState();
    store.addListener(changed);
    store.initialize();
    ticker = Timer.periodic(
      const Duration(minutes: 1),
      (_) => store.history(1),
    );
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ticker?.cancel();
    store.removeListener(changed);
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return QuickCareCard(
      key: const Key('open-bath'),
      icon: const Icon(Icons.bathtub_outlined, size: 32),
      title: l.bath,
      caption: l.bathSince,
      value: Text(
        !store.canView || store.latestAt == null
            ? '—'
            : summaryDuration(store.now.difference(store.latestAt!), l),
        textAlign: TextAlign.center,
      ),
      action: l.save,
      onPressed: () async {
        await widget.open();
        if (mounted) await store.initialize();
      },
    );
  }
}
