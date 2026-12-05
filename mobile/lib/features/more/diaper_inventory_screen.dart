import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import 'more_store.dart';

class DiaperInventoryScreen extends StatefulWidget {
  const DiaperInventoryScreen({
    super.key,
    required this.api,
    required this.childId,
  });
  final BabyBuddyApi api;
  final String childId;
  @override
  State<DiaperInventoryScreen> createState() => _DiaperInventoryScreenState();
}

class _DiaperInventoryScreenState extends State<DiaperInventoryScreen> {
  late final MoreStore store;
  @override
  void initState() {
    super.initState();
    store = MoreStore(
      widget.api,
      widget.childId,
      'children/${widget.childId}/diaper-inventory/',
    )..addListener(changed);
    store.load();
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(changed);
    store.dispose();
    super.dispose();
  }

  Future<void> edit({required bool profile}) async {
    final l = AppLocalizations.of(context)!;
    final data = store.data!;
    final sizes = data['sizes'] as List;
    if (sizes.isEmpty) return;
    var size = data['current_size'] as String? ?? sizes.first['id'] as String;
    var operation = 'add';
    final quantity = TextEditingController(
      text: profile ? '${data['alert_days']}' : '',
    );
    final note = TextEditingController();
    final form = GlobalKey<FormState>();
    final values = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          actionsOverflowButtonSpacing: 8,
          title: Text(profile ? l.inventorySettings : l.adjustStock),
          content: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: size,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.diaperSize),
                    items: [
                      for (final s in sizes)
                        DropdownMenuItem(
                          value: s['id'] as String,
                          child: Text(s['label'] as String),
                        ),
                    ],
                    onChanged: (v) => size = v!,
                  ),
                  if (!profile)
                    DropdownButtonFormField<String>(
                      initialValue: operation,
                      isExpanded: true,
                      items: [
                        DropdownMenuItem(value: 'add', child: Text(l.addStock)),
                        DropdownMenuItem(value: 'set', child: Text(l.setStock)),
                      ],
                      onChanged: (v) => setDialog(() => operation = v!),
                    ),
                  TextFormField(
                    controller: quantity,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: profile ? l.stockAlertDays : l.stockQuantity,
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return n == null || n < 0 || n > (profile ? 365 : 1000000)
                          ? l.invalidRecord
                          : null;
                    },
                  ),
                  if (!profile)
                    TextFormField(
                      controller: note,
                      maxLength: 255,
                      decoration: InputDecoration(labelText: l.notes),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(
                    context,
                    profile
                        ? {'size': size, 'alert_days': int.parse(quantity.text)}
                        : {
                            'size': size,
                            'quantity': int.parse(quantity.text),
                            'operation': operation,
                            'note': note.text,
                          },
                  );
                }
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
    // Controllers outlive the route's closing animation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      quantity.dispose();
      note.dispose();
    });
    if (values != null && mounted) {
      await store.write(
        '${store.path}${profile ? 'profile' : 'stock'}/',
        values,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final d = store.data;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    String n(dynamic v) => v is num ? number.format(v) : '—';
    return Scaffold(
      appBar: AppBar(
        title: Text(l.diaperStock),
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
          if (store.busy) const LinearProgressIndicator(),
          if (store.error != null) Text(apiErrorMessage(store.error!, l)),
          if (d != null) ...[
            Text(
              '${l.currentStock}: ${n(d['available'])}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if ((d['alert_message'] ?? '') != '')
              Text(d['alert_message'] as String),
            const SizedBox(height: 16),
            Text('${l.dailyConsumption}: ${n(d['daily_average'])}'),
            Text('${l.stockDaysRemaining}: ${n(d['days_remaining'])}'),
            if (d['estimated_end'] != null)
              Text(
                '${l.stockEstimatedEnd}: ${DateFormat.yMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.parse(d['estimated_end']))}',
              ),
            if (d['sufficient_data'] != true) Text(l.stockInsufficientData),
            const SizedBox(height: 16),
            for (final size in d['sizes'] as List)
              ListTile(
                title: Text(size['label']),
                trailing: Text(n(size['balance'])),
                leading: size['id'] == d['current_size']
                    ? const Icon(Icons.check_circle_outline)
                    : null,
              ),
            if (d['can_adjust'] == true)
              FilledButton.icon(
                onPressed: store.busy || store.uncertain
                    ? null
                    : () => edit(profile: false),
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(l.adjustStock),
              ),
            if (d['can_adjust'] == true && d['can_configure'] == true)
              const SizedBox(height: 12),
            if (d['can_configure'] == true)
              OutlinedButton(
                onPressed: store.busy || store.uncertain
                    ? null
                    : () => edit(profile: true),
                child: Text(l.inventorySettings),
              ),
            if ((d['history'] as List).isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                l.sizeHistory,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final h in d['history'] as List)
                ListTile(
                  title: Text('${h['size']}'),
                  subtitle: Text(
                    DateFormat.yMd(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).add_Hm().format(
                      DateTime.parse(h['changed_at']).toLocal(),
                    ),
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
