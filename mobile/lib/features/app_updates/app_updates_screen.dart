import 'dart:io';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import 'app_updates.dart';

class AppUpdatesScreen extends StatefulWidget {
  const AppUpdatesScreen({super.key, required this.service});
  final AppUpdateService service;
  @override
  State<AppUpdatesScreen> createState() => _AppUpdatesScreenState();
}

class _AppUpdatesScreenState extends State<AppUpdatesScreen> {
  Map<String, dynamic>? release;
  File? file;
  bool busy = false, failed = false, needsPermission = false, checked = false;
  double? progress;
  @override
  void initState() {
    super.initState();
    check();
  }

  Future<void> check() async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final next = await widget.service.check();
      if (mounted) {
        setState(() {
          release = next;
          checked = true;
          file = null;
          needsPermission = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> update() async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      if (!await widget.service.permission()) {
        if (mounted) setState(() => needsPermission = true);
        await widget.service.settings();
        return;
      }
      final selected = release!;
      file ??= await widget.service.download(selected, (bytes) {
        if (mounted) {
          setState(() => progress = bytes / (selected['size'] as int));
        }
      });
      if (!mounted) return;
      await widget.service.install(file!, selected);
      if (mounted) setState(() => needsPermission = false);
    } catch (_) {
      file = null;
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          progress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.appUpdates)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(widget.service.api.base.toString()),
          if (widget.service.installed != null)
            Text(
              '${l.installedVersion}: ${widget.service.installed!['version_name']}',
            ),
          const SizedBox(height: 20),
          if (busy) LinearProgressIndicator(value: progress),
          if (failed)
            Text(
              l.updateFailed,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (checked && release == null) Text(l.noAppUpdate),
          if (release != null) ...[
            Text(
              '${l.updateAvailable}: ${release!['version_name']}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(release!['notes'] as String),
            const SizedBox(height: 12),
            Text('${((release!['size'] as int) / 1024 / 1024).ceil()} MiB'),
            if (needsPermission) Text(l.updatePermissionHint),
            FilledButton.icon(
              onPressed: busy ? null : update,
              icon: const Icon(Icons.system_update),
              label: Text(l.downloadInstall),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: busy ? null : check,
            child: Text(l.checkUpdates),
          ),
        ],
      ),
    );
  }
}
