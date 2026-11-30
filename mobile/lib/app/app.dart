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
    home: store == null
        ? SessionGate(
            theme: theme,
            onTheme: (value) => setState(() => theme = value),
            onLocale: (value) => setState(() => locale = value),
          )
        : CareScreen(
            store: store!,
            theme: theme,
            onTheme: (value) => setState(() => theme = value),
            onLocale: (value) => setState(() => locale = value),
          ),
  );
}
