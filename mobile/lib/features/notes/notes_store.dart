import 'dart:convert';
import '../../core/offline/offline_database.dart';
import 'package:flutter/foundation.dart';
import '../../core/network/babybuddy_api.dart';
import '../session/session_storage.dart';
import 'note_files.dart';

List<String> noteTagNames(String value) => RegExp(r'"[^"]*"|[^,\s][^,]*')
    .allMatches(value)
    .map((m) => m.group(0)!.trim().replaceAll(RegExp(r'^"|"$'), ''))
    .where((name) => name.isNotEmpty)
    .toSet()
    .toList();
String noteTagValue(List<String> names) => names
    .map((name) => RegExp(r'[ ,]').hasMatch(name) ? '"$name"' : name)
    .join(', ');

class NotesStore extends ChangeNotifier {
  NotesStore(
    this.api,
    this.childId, {
    this.id,
    this.initialText = '',
    DateTime Function()? clock,
    this.storage = const SessionStorage(),
    NoteFiles? files,
  }) : files = files ?? NoteFiles(),
       clock = clock ?? DateTime.now;
  final BabyBuddyApi api;
  final DateTime Function() clock;
  String? legacyImage;
  final String childId, initialText;
  final String? id;
  final SessionStorage storage;
  final NoteFiles files;
  String get draftKey =>
      'note:${api.base}|${api.username}|$childId|${id ?? 'new'}';
  Map<String, dynamic> values = {};
  List<Map<String, dynamic>> suggestions = [], attachments = [];
  List<String> tags = [];
  List<ApiUpload> pending = [];
  Set<int> removed = {};
  String text = '';
  String? intentKey;
  bool loading = true,
      saving = false,
      canChange = false,
      uploadsEnabled = false,
      tagsEnabled = true,
      uncertain = false;
  Object? error;
  bool _alive = true;
  Future<void> _writes = Future.value();
  void changed() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    changed();
    try {
      final data = await api.request(
        id == null
            ? 'workspace/forms/notes/?child_id=$childId'
            : 'workspace/resources/notes/$id/',
      );
      final fields = (data['fields'] as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
      values = {
        for (final field in fields.where(
          (f) => f['disabled'] != true && f['type'] != 'file',
        ))
          field['name'] as String: field['value'],
      };
      legacyImage =
          fields.where((f) => f['name'] == 'image').firstOrNull?['file_url']
              as String?;
      final tagField = fields.where((f) => f['name'] == 'tags').firstOrNull;
      suggestions = (tagField?['suggestions'] as List? ?? [])
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList();
      tagsEnabled = tagField != null && tagField['disabled'] != true;
      canChange = data['can_change'] == true;
      uploadsEnabled = data['uploads_enabled'] == true;
      attachments = (data['attachments'] as List? ?? [])
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList();
      text =
          fields.where((f) => f['name'] == 'note').firstOrNull?['value']
              as String? ??
          initialText;
      if (id == null && text.isEmpty) text = initialText;
      tags = noteTagNames(tagField?['value'] as String? ?? '');
      final draft = await storage.read(draftKey);
      if (draft != null && canChange) {
        intentKey = draft['operation_key'] as String?;
        if (id != null &&
            values.containsKey('time') &&
            draft['editedTime'] is String) {
          editedTime = draft['editedTime'] as String;
          values['time'] = editedTime;
        }
        text = draft['text'] as String? ?? text;
        tags = (draft['tags'] as List? ?? tags).cast<String>();
        pending = (draft['files'] as List? ?? [])
            .map((f) => ApiUpload.fromJson(Map<String, dynamic>.from(f as Map)))
            .toList();
        removed = (draft['removed'] as List? ?? [])
            .cast<int>()
            .where((id) => attachments.any((a) => a['id'] == id))
            .toSet();
        uncertain = draft['uncertain'] == true;
      }
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      changed();
    }
  }

  Future<void> persist() {
    final snapshot = {
      'operation_key': intentKey,
      if (editedTime != null) 'editedTime': editedTime,
      'text': text,
      'tags': List<String>.from(tags),
      'files': pending.map((f) => f.toJson()).toList(),
      'removed': removed.toList(),
      'uncertain': uncertain,
    };
    final write = _writes.then((_) => storage.write(draftKey, snapshot));
    _writes = write.catchError((Object e) {
      error = e;
      changed();
    });
    return write;
  }

  String? editedTime;
  void updateTime(String value) {
    if (id == null || !canChange || saving || uncertain) return;
    editedTime = value;
    values['time'] = value;
    persist();
    changed();
  }

  void updateText(String value) {
    text = value;
    persist();
  }

  void addTag(String name) {
    final clean = name.trim();
    if (!tags.contains(clean)) toggleTag(clean);
  }

  void toggleTag(String name) {
    if (!tagsEnabled || !canChange) return;
    final clean = name.trim();
    if (clean.isEmpty) return;
    if (tags.contains(clean)) {
      tags.remove(clean);
    } else {
      tags.add(clean);
    }
    persist();
    changed();
  }

  Future<void> pick() async {
    if (!canChange || !uploadsEnabled || saving) return;
    final selected = await files.pick();
    if (pending.length + selected.length > 20 ||
        [
              ...pending,
              ...selected,
            ].fold<int>(0, (total, file) => total + file.size) >
            90000000 ||
        selected.any((file) => file.size <= 0 || file.size > 10000000)) {
      for (final file in selected) {
        await files.remove(file);
      }
      throw const ApiException(422);
    }
    pending.addAll(selected);
    await persist();
    changed();
  }

  Future<void> removePending(ApiUpload file) async {
    pending.remove(file);
    await persist();
    await files.remove(file);
    changed();
  }

  void toggleRemoval(int id) {
    if (removed.contains(id)) {
      removed.remove(id);
    } else {
      removed.add(id);
    }
    persist();
    changed();
  }

  Future<bool> save() async {
    if (saving || !canChange || uncertain) return false;
    saving = true;
    error = null;
    changed();
    try {
      if (api.offline != null) intentKey ??= operationKey();
      await persist();
      final payload = {...values, 'note': text};
      if (tagsEnabled) payload['tags'] = noteTagValue(tags);
      if (id == null) {
        payload['child'] = int.parse(childId);
        payload['time'] = clock().toUtc().toIso8601String();
      }
      await api.saveMultipartOperation(
        'workspace/resources/notes/${id == null ? '' : '$id/'}',
        intentKey,
        fields: {
          'values': [jsonEncode(payload)],
          if (removed.isNotEmpty)
            'remove_attachments': removed.map((id) => '$id').toList(),
        },
        files: pending,
      );
      // Server committed. Cleanup must never turn success into a retry invitation.
      try {
        await _writes;
        await storage.delete(draftKey);
      } catch (_) {}
      for (final file in pending) {
        try {
          await files.remove(file);
        } catch (_) {}
      }
      return true;
    } catch (e) {
      error = e;
      if (e is ApiException && e.uncertain) {
        uncertain = true;
        try {
          await persist();
        } catch (_) {
          /* Keep the uncertain state in memory. */
        }
      }
      return false;
    } finally {
      saving = false;
      changed();
    }
  }
}
