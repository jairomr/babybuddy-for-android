import 'package:flutter/material.dart';
import 'app_localizations.dart';

/// Matches the platform's language choices, using Flutter's canonical tags.
final platformLanguages = <Locale, String>{
  const Locale('pt', 'BR'): 'Português (Brasil)',
  const Locale('ca'): 'Català',
  const Locale('hr'): 'Hrvatski',
  const Locale('cs'): 'Čeština',
  const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'): '简体中文',
  const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'): '繁體中文',
  const Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hant',
    countryCode: 'TW',
  ): '繁體中文（台灣）',
  const Locale('da'): 'Dansk',
  const Locale('nl'): 'Nederlands',
  const Locale('en', 'US'): 'English (US)',
  const Locale('en', 'GB'): 'English (UK)',
  const Locale('fr'): 'Français',
  const Locale('fi'): 'Suomi',
  const Locale('de'): 'Deutsch',
  const Locale('he'): 'עברית',
  const Locale('hu'): 'Magyar',
  const Locale('it'): 'Italiano',
  const Locale('ko'): '한국어',
  const Locale('ja'): '日本語',
  const Locale('nb'): 'Norsk bokmål',
  const Locale('pl'): 'Polski',
  const Locale('pt', 'PT'): 'Português (Portugal)',
  const Locale('ru'): 'Русский',
  const Locale('sr'): 'Српски',
  const Locale('es'): 'Español',
  const Locale('sv'): 'Svenska',
  const Locale('tr'): 'Türkçe',
  const Locale('uk'): 'Українська',
};

Locale platformLocale(Locale locale) {
  if (platformLanguages.containsKey(locale)) return locale;
  if (locale.languageCode == 'zh') {
    return locale.countryCode == 'TW'
        ? const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'TW',
          )
        : locale.scriptCode == 'Hant' || locale.countryCode == 'HK'
        ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
        : const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
  }
  return platformLanguages.keys.firstWhere(
    (candidate) => candidate.languageCode == locale.languageCode,
    orElse: () => const Locale('en', 'US'),
  );
}

String platformLanguageTag(Locale locale) {
  final selected = platformLocale(locale);
  if (selected.countryCode == 'TW') return 'zh-tw';
  if (selected == const Locale('pt', 'PT')) return 'pt';
  return selected.toLanguageTag();
}

Locale? localeForPlatformTag(String? tag) {
  if (tag == null) return null;
  final normalized = tag.toLowerCase().replaceAll('_', '-');
  for (final locale in platformLanguages.keys) {
    if (platformLanguageTag(locale).toLowerCase() == normalized) return locale;
  }
  return normalized == 'en' ? const Locale('en', 'US') : null;
}

class LanguageSelect extends StatelessWidget {
  const LanguageSelect({super.key, required this.onChanged});
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<Locale>(
    key: ValueKey('language-select-${Localizations.localeOf(context)}'),
    initialValue: platformLocale(Localizations.localeOf(context)),
    isExpanded: true,
    menuMaxHeight: 320,
    decoration: InputDecoration(
      labelText: AppLocalizations.of(context)!.language,
      prefixIcon: const Icon(Icons.language),
      border: const OutlineInputBorder(),
    ),
    items: [
      for (final entry in platformLanguages.entries)
        DropdownMenuItem(
          value: entry.key,
          child: Text(
            entry.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  );
}
