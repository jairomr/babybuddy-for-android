import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/services.dart';
import '../features/session/session_storage.dart';
import '../l10n/language_select.dart';
import 'package:flutter/material.dart';
import '../features/care/care_store.dart';
import '../features/care/care_screen.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';
import '../features/session/session_gate.dart';

class BabyBuddyApp extends StatefulWidget {
  const BabyBuddyApp({
    super.key,
    this.store,
    this.initialLocale,
    this.initialTheme = ThemeMode.system,
  });
  final CareStore? store;
  final Locale? initialLocale;
  final ThemeMode initialTheme;
  @override
  State<BabyBuddyApp> createState() => _BabyBuddyAppState();
}

class _BabyBuddyAppState extends State<BabyBuddyApp> {
  CareStore? get store => widget.store;
  late ThemeMode theme = widget.initialTheme;
  late Locale? locale = widget.initialLocale;
  static const languageChannel = MethodChannel(
    'org.babybuddy.preview/reminders',
  );
  int localeRevision = 0;

  @override
  void initState() {
    super.initState();
    if (widget.store == null && widget.initialLocale == null) {
      unawaited(restoreLanguage());
    }
  }

  Future<void> restoreLanguage() async {
    final revision = localeRevision;
    try {
      final saved = await const SessionStorage().read('app-language');
      if (!mounted || revision != localeRevision || saved == null) return;
      final tag = saved['tag'];
      final matches = platformLanguages.keys.where(
        (value) => value.toLanguageTag() == tag,
      );
      if (matches.isNotEmpty) setState(() => locale = matches.first);
    } catch (error) {
      developer.log('language_restore_failed', name: 'app.localization');
    }
  }

  void changeLanguage(Locale? value) {
    localeRevision++;
    setState(() => locale = value);
    if (value != null) unawaited(saveLanguage(value));
  }

  Future<void> saveLanguage(Locale value) async {
    try {
      await const SessionStorage().write('app-language', {
        'tag': value.toLanguageTag(),
      });
      await languageChannel.invokeMethod<void>(
        'language',
        value.toLanguageTag(),
      );
    } catch (error) {
      developer.log('language_persist_failed', name: 'app.localization');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
    theme: careTheme(Brightness.light),
    darkTheme: careTheme(Brightness.dark),
    themeMode: theme,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    localeListResolutionCallback: (preferred, supported) =>
        platformLocale(preferred?.firstOrNull ?? const Locale('en', 'US')),
    home: store == null
        ? SessionGate(
            theme: theme,
            onTheme: (value) => setState(() => theme = value),
            onLocale: changeLanguage,
          )
        : CareScreen(
            store: store!,
            theme: theme,
            onTheme: (value) => setState(() => theme = value),
            onLocale: changeLanguage,
          ),
  );
}
