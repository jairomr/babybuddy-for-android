import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/network/babybuddy_api.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../care/record_date_field.dart';
import '../notes/note_files.dart';
import 'more_store.dart';
import 'diaper_brand_fields.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({
    super.key,
    required this.api,
    required this.childId,
  });
  final BabyBuddyApi api;
  final String childId;
  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  late final MoreStore store;
  final changes = <String, dynamic>{};
  final files = NoteFiles();
  ApiUpload? picture;
  String? photoUrl;
  Future<Uint8List?>? photo;
  final form = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    store = MoreStore(
      widget.api,
      widget.childId,
      'workspace/resources/children/${widget.childId}/',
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
    if (picture != null) files.remove(picture!);
    super.dispose();
  }

  Future<void> pick() async {
    try {
      final selected = await files.pick();
      if (selected.isEmpty) return;
      if (!mounted) {
        for (final f in selected) {
          await files.remove(f);
        }
        return;
      }
      if (selected.length != 1 ||
          !RegExp(
            r'\.(png|jpe?g|webp)$',
            caseSensitive: false,
          ).hasMatch(selected.single.name)) {
        for (final f in selected) {
          await files.remove(f);
        }
        throw const ApiException(422);
      }
      if (picture != null) await files.remove(picture!);
      setState(() => picture = selected.single);
    } catch (e) {
      if (mounted) setState(() => store.error = e);
    }
  }

  Widget field(Map f) {
    final name = f['name'] as String;
    final value = changes[name] ?? f['value'] ?? '';
    final label = f['label'] as String;
    final mode =
        changes['diaper_interval_mode'] ??
        (store.data!['fields'] as List)
            .where((x) => x['name'] == 'diaper_interval_mode')
            .firstOrNull?['value'];
    if ((name == 'diaper_interval_minutes' && mode != 'interval') ||
        (name == 'diaper_daily_target' && mode != 'target')) {
      return const SizedBox.shrink();
    }
    void update(dynamic v) => setState(() => changes[name] = v);
    if (f['type'] == 'file') {
      if (photoUrl != f['file_url']) {
        photoUrl = f['file_url'] as String?;
        photo = photoUrl == null ? null : widget.api.picture(photoUrl!);
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (photo != null)
            FutureBuilder<Uint8List?>(
              future: photo,
              builder: (context, snapshot) => snapshot.data == null
                  ? const SizedBox.shrink()
                  : Image.memory(
                      snapshot.data!,
                      height: 120,
                      fit: BoxFit.contain,
                    ),
            ),
          if (picture != null) Text(picture!.name),
          OutlinedButton.icon(
            onPressed: pick,
            icon: const Icon(Icons.photo_outlined),
            label: Text(label),
          ),
        ],
      );
    }
    if (f['type'] == 'date') {
      return RecordDateField(
        label: label,
        value: '$value',
        hasTime: false,
        update: update,
      );
    }
    if (f['type'] == 'time') {
      return ListTile(
        title: Text(label),
        subtitle: Text('$value'),
        trailing: const Icon(Icons.schedule),
        onTap: () async {
          final parts = '$value'.split(':');
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay(
              hour: int.tryParse(parts.first) ?? 0,
              minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
            ),
          );
          if (time != null) {
            update(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
            );
          }
        },
      );
    }
    final options = f['options'] as List? ?? [];
    if (options.isNotEmpty) {
      return DropdownButtonFormField<String>(
        initialValue: options.any((o) => '${o['value']}' == '$value')
            ? '$value'
            : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final o in options)
            DropdownMenuItem(
              value: '${o['value']}',
              child: Text('${o['label']}'),
            ),
        ],
        onChanged: update,
      );
    }
    return TextFormField(
      initialValue: '$value',
      decoration: InputDecoration(
        labelText: label,
        helperText: f['help'] == '' ? null : f['help'],
        helperMaxLines: 4,
      ),
      keyboardType: f['type'] == 'number'
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      validator: (v) => f['required'] == true && (v ?? '').trim().isEmpty
          ? AppLocalizations.of(context)!.requiredField
          : null,
      onChanged: update,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.childProfile)),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (store.busy) const LinearProgressIndicator(),
            if (store.error != null) Text(apiErrorMessage(store.error!, l)),
            if (store.data == null || store.uncertain)
              TextButton(
                onPressed: store.busy
                    ? null
                    : () async {
                        await store.load();
                        if (mounted && store.error == null) {
                          setState(() {
                            changes.clear();
                          });
                        }
                      },
                child: Text(l.refresh),
              ),
            if (store.data != null) ...[
              if (store.data!['can_change'] != true) Text(l.permissionError),
              AbsorbPointer(
                absorbing:
                    store.busy ||
                    store.uncertain ||
                    store.data!['can_change'] != true,
                child: Column(
                  children: [
                    for (final f in store.data!['fields'] as List)
                      if (f['disabled'] != true &&
                          f['type'] != 'hidden' &&
                          !isDiaperBrandField('${f['name']}'))
                        Padding(
                          key: ValueKey('${f['name']}:${f['value']}'),
                          padding: const EdgeInsets.only(bottom: 16),
                          child: field(f),
                        ),
                    DiaperBrandFields(
                      fields: store.data!['fields'] as List,
                      changes: changes,
                      render: field,
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed:
                    store.busy ||
                        store.uncertain ||
                        store.data!['can_change'] != true
                    ? null
                    : () async {
                        if (!form.currentState!.validate()) return;
                        if (await store.saveProfile(
                              changes,
                              picture: picture,
                            ) &&
                            context.mounted) {
                          Navigator.pop(context, true);
                        }
                      },
                child: Text(l.save),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
