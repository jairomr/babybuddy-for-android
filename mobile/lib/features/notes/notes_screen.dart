import '../care/record_date_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/care_icon.dart';
import '../../core/network/api_error_message.dart';
import '../../l10n/app_localizations.dart';
import '../care/care_store.dart';
import 'notes_store.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.store, required this.childName});
  final NotesStore store;
  final String childName;
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> with WidgetsBindingObserver {
  final text = TextEditingController(), tag = TextEditingController();
  final form = GlobalKey<FormState>();
  NotesStore get store => widget.store;
  bool opening = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.addListener(refresh);
    load();
  }

  Future<void> load() async {
    await store.load();
    if (mounted) {
      text.text = store.text;
      setState(() {});
    }
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive &&
        !store.loading &&
        store.canChange &&
        !store.saving) {
      store.persist();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(refresh);
    text.dispose();
    tag.dispose();
    store.dispose();
    super.dispose();
  }

  Future<void> action(Future<void> Function() callback) async {
    setState(() => opening = true);
    try {
      await callback();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is PlatformException
                  ? AppLocalizations.of(context)!.noteFileError
                  : apiErrorMessage(e, AppLocalizations.of(context)!),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    if (await store.save() && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final editable = store.canChange && !store.saving && !opening;
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final item in store.suggestions) {
      final category = item['category'] as String? ?? '';
      (groups[category] ??= []).add(item);
    }
    Color? tagColor(String? value) {
      if (value == null || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(value)) {
        return null;
      }
      return Color(int.parse('ff${value.substring(1)}', radix: 16));
    }

    return PopScope(
      canPop: !store.saving,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const CareIcon(CareKind.note),
              const SizedBox(width: 12),
              Text(l.note),
            ],
          ),
        ),
        bottomNavigationBar: !store.loading && store.canChange
            ? SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    8,
                    20,
                    12 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: FilledButton.icon(
                    key: const Key('note-save'),
                    onPressed: editable && !store.uncertain ? save : null,
                    icon: const Icon(Icons.check),
                    label: Text(store.saving ? l.noteUploading : l.save),
                  ),
                ),
              )
            : null,
        body: store.loading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: form,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.childName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      if (store.error != null) ...[
                        Text(
                          apiErrorMessage(store.error!, l),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        if (store.values.isEmpty)
                          TextButton(onPressed: load, child: Text(l.refresh)),
                      ],
                      if (store.id != null && store.values.containsKey('time'))
                        AbsorbPointer(
                          absorbing: !editable,
                          child: RecordDateField(
                            label: l.healthDate,
                            value: '${store.values['time']}',
                            hasTime: true,
                            update: store.updateTime,
                          ),
                        ),
                      TextFormField(
                        key: const Key('note-text'),
                        controller: text,
                        readOnly: !editable,
                        minLines: 3,
                        maxLines: 10,
                        decoration: InputDecoration(labelText: l.note),
                        onChanged: store.updateText,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? l.noteRequired
                            : null,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l.noteTags,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final name in store.tags)
                            InputChip(
                              label: Text(name),
                              onDeleted: editable && store.tagsEnabled
                                  ? () => store.toggleTag(name)
                                  : null,
                            ),
                        ],
                      ),
                      if (store.tagsEnabled && store.canChange) ...[
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: const Key('note-tag-name'),
                                controller: tag,
                                enabled: editable,
                                decoration: InputDecoration(
                                  labelText: l.noteTagName,
                                ),
                                onSubmitted: (value) {
                                  store.addTag(value);
                                  tag.clear();
                                },
                              ),
                            ),
                            IconButton(
                              tooltip: l.noteAddTag,
                              onPressed: editable
                                  ? () {
                                      store.addTag(tag.text);
                                      tag.clear();
                                    }
                                  : null,
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                        for (final group in groups.entries) ...[
                          const SizedBox(height: 8),
                          Text(
                            group.key.isEmpty ? l.noteGeneralTags : group.key,
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              for (final item in group.value)
                                FilterChip(
                                  label: Text(item['name'] as String),
                                  selected: store.tags.contains(item['name']),
                                  avatar: Icon(
                                    Icons.circle,
                                    size: 14,
                                    color: tagColor(item['color'] as String?),
                                  ),
                                  onSelected: editable
                                      ? (_) => store.toggleTag(
                                          item['name'] as String,
                                        )
                                      : null,
                                ),
                            ],
                          ),
                        ],
                      ],
                      const SizedBox(height: 20),
                      Text(
                        l.noteAttachments,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (store.canChange && store.uploadsEnabled)
                        OutlinedButton.icon(
                          onPressed: editable ? () => action(store.pick) : null,
                          icon: const Icon(Icons.attach_file),
                          label: Text(l.noteAddFiles),
                        ),
                      if (!store.uploadsEnabled && store.canChange)
                        Text(l.noteUploadsDisabled),
                      Text(
                        l.noteFileLimits,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      for (final attachment in store.attachments)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            attachment['is_image'] == true
                                ? Icons.image_outlined
                                : Icons.description_outlined,
                          ),
                          title: Text(
                            attachment['name'] as String,
                            style: store.removed.contains(attachment['id'])
                                ? const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                  )
                                : null,
                          ),
                          subtitle: Text(
                            store.removed.contains(attachment['id'])
                                ? l.noteRemoveOnSave
                                : '${((attachment['size'] as int) / 1024).ceil()} KB',
                          ),
                          onTap: opening || store.saving
                              ? null
                              : () => action(
                                  () => store.files.open(store.api, attachment),
                                ),
                          trailing: store.canChange
                              ? IconButton(
                                  tooltip:
                                      store.removed.contains(attachment['id'])
                                      ? l.noteUndoRemove
                                      : l.noteRemoveFile,
                                  icon: Icon(
                                    store.removed.contains(attachment['id'])
                                        ? Icons.undo
                                        : Icons.close,
                                  ),
                                  onPressed: editable
                                      ? () => store.toggleRemoval(
                                          attachment['id'] as int,
                                        )
                                      : null,
                                )
                              : null,
                        ),
                      if (store.legacyImage != null)
                        TextButton.icon(
                          onPressed: opening
                              ? null
                              : () => action(
                                  () => store.files.open(store.api, {
                                    'name': Uri.parse(
                                      store.legacyImage!,
                                    ).pathSegments.last,
                                    'url': store.legacyImage,
                                  }),
                                ),
                          icon: const Icon(Icons.image_outlined),
                          label: Text(l.noteLegacyImage),
                        ),
                      for (final file in store.pending)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.attach_file),
                          title: Text(file.name),
                          subtitle: Text(
                            '${(file.size / 1024).ceil()} KB · ${l.notePendingFile}',
                          ),
                          trailing: IconButton(
                            tooltip: l.noteRemoveFile,
                            icon: const Icon(Icons.close),
                            onPressed: editable
                                ? () => action(() => store.removePending(file))
                                : null,
                          ),
                        ),
                      if (opening) const LinearProgressIndicator(),
                      const SizedBox(height: 16),
                      if (store.uncertain) ...[
                        Text(l.noteUncertain),
                        TextButton(
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                actionsOverflowButtonSpacing: 8,
                                title: Text(l.noteRetryTitle),
                                content: Text(l.noteUncertain),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(l.close),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text(l.noteRetryConfirmed),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              store.uncertain = false;
                              await store.persist();
                              store.changed();
                            }
                          },
                          child: Text(l.noteRetryTitle),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
