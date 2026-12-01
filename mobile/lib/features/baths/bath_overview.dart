import 'dart:async';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../summary/summary_panel.dart';
import 'bath_store.dart';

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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          key: const Key('open-bath'),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
          onPressed: () async {
            await widget.open();
            if (mounted) await store.initialize();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bathtub_outlined),
                  const SizedBox(width: 8),
                  Flexible(child: Text(l.bath)),
                ],
              ),
              if (store.canView) ...[
                const SizedBox(height: 8),
                Text(
                  store.latestAt == null
                      ? l.bathEmpty
                      : '${l.bathSince}: ${summaryDuration(store.now.difference(store.latestAt!), l)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
