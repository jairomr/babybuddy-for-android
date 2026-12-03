import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'widget_records.dart';
import 'package:flutter/services.dart';
import '../care/api_care_store.dart';
import '../care/care_store.dart';
import '../care/diaper_colors.dart';
import '../../l10n/app_localizations.dart';

class HomeWidgets {
  static const channel = MethodChannel('org.babybuddy.preview/home-widgets');
  static bool get supported => defaultTargetPlatform == TargetPlatform.android;
  static String scope(ApiCareStore store) =>
      '${store.serverAddress}|${store.api.username}';

  static Future<void> sync(
    ApiCareStore store,
    AppLocalizations l, {
    ThemeMode themeMode = ThemeMode.system,
    bool includeHistory = false,
  }) async {
    if (!supported) return;
    try {
      await channel.invokeMethod<void>('sync', {
        'scope': scope(store),
        'supportsCareEvents': store.api.supportsCareEvents,
        'themeMode': themeMode.name,
        'lightPalette': palette(Brightness.light),
        'darkPalette': palette(Brightness.dark),
        'children': [
          for (final child in store.childNames.entries)
            {'id': child.key, 'name': child.value},
        ],
        'feedingLabel': l.feeding,
        'diaperLabel': l.diaper,
        'foodLabel': l.solidFood,
        'colorLabel': l.diaperColor,
        'wetLabel': l.wet,
        'solidLabel': l.solid,
        'saveLabel': l.save,
        'startLabel': l.start,
        'stopLabel': l.finish,
        'creamLabel': l.rashCream,
        'yesLabel': l.activityYes,
        'noLabel': l.activityNo,
        'sinceFeedingLabel': l.summarySinceFeeding,
        'sinceDiaperLabel': l.summarySinceLast,
        'elapsedLabel': l.elapsed,
        'language': l.localeName.replaceAll('_', '-'),
        'selectedChild': store.childId,
        'stoppedAt':
            store.startedAt(CareKind.feeding) != null &&
                store
                        .draft(CareKind.feeding)
                        .stoppedTimerStart
                        ?.isAtSameMomentAs(
                          store.startedAt(CareKind.feeding)!,
                        ) ==
                    true
            ? store.draft(CareKind.feeding).stoppedAt?.toUtc().toIso8601String()
            : null,
        'startedAt': store
            .startedAt(CareKind.feeding)
            ?.toUtc()
            .toIso8601String(),
        'colors': {
          for (final color in ['', ...diaperColors.keys])
            color: diaperColorLabel(l, color),
        },
      });
      final selectedScope = scope(store);
      final revision = store.dataRevision;
      final children =
          (await channel.invokeListMethod<String>('widgetChildren') ?? [])
              .toSet();
      if (includeHistory) children.add(store.childId);
      final profiles = await store.reminders.gaps.read();
      for (final child in children) {
        if (!store.childNames.containsKey(child)) continue;
        final data = await widgetRecords(
          store.api,
          child,
          store.serverNow,
          profiles[child] as Map? ?? {},
        );
        if (selectedScope != scope(store) ||
            revision != store.dataRevision ||
            !store.childNames.containsKey(child)) {
          continue;
        }
        await channel.invokeMethod<void>('records', {
          'scope': selectedScope,
          'child': child,
          'records': data,
        });
      }
    } on MissingPluginException {
      /* Widget bridge is Android only. */
    }
  }

  static Map<String, int> palette(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final cs = careTheme(brightness).colorScheme;
    return {
      'surface': cs.surface.toARGB32(),
      'text': cs.onSurface.toARGB32(),
      'outline': cs.outlineVariant.toARGB32(),
      'primary': cs.primary.toARGB32(),
      'onPrimary': cs.onPrimary.toARGB32(),
      'selected': cs.secondaryContainer.toARGB32(),
      'onSelected': cs.onSecondaryContainer.toARGB32(),
      'feeding': dark ? 0xff513c34 : 0xfff8e3d5,
      'warning': dark ? 0xffffd54f : 0xff8a6500,
      'overdue': dark ? 0xffff8a80 : 0xffb3261e,
    };
  }

  static Future<void> clear() async {
    if (!supported) return;
    try {
      await channel.invokeMethod<void>('clear');
    } on MissingPluginException {
      /* No native host in widget tests. */
    }
  }

  static bool accepts(ApiCareStore store, Map<Object?, Object?> target) =>
      target['scope'] == scope(store) &&
      store.childNames.containsKey(target['child']) &&
      const ['child', 'feeding', 'diaper', 'food'].contains(target['action']);

  static Future<bool> pin(ApiCareStore store, String action) async =>
      await channel.invokeMethod<bool>('pin', {
        'scope': scope(store),
        'child': store.childId,
        'name': store.childNames[store.childId],
        'action': action,
      }) ??
      false;
}
