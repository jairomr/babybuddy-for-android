"""Bootstrap ARB translations in Docker; reuse platform gettext catalogs first.

Only public UI source strings are sent to the translation service. Never pass
user content, server settings or credentials to this script. Existing ARBs are
preserved; this is an explicit maintenance tool, never part of the app/build.
"""
import concurrent.futures
import gettext
import json
import logging
import pathlib
import re
import time
import urllib.parse
import urllib.request

logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')
ROOT = pathlib.Path('/workspace/mobile/lib/l10n')
SOURCE = json.loads((ROOT / 'app_en.arb').read_text())
LANGUAGES = {
    'ca': 'ca', 'hr': 'hr', 'cs': 'cs', 'zh_Hans': 'zh-CN',
    'zh_Hant': 'zh-TW', 'zh_Hant_TW': 'zh-TW', 'da': 'da', 'nl': 'nl',
    'fr': 'fr', 'fi': 'fi', 'de': 'de', 'he': 'iw', 'hu': 'hu', 'it': 'it',
    'ko': 'ko', 'ja': 'ja', 'nb': 'no', 'pl': 'pl', 'pt_PT': 'pt-PT',
    'ru': 'ru', 'sr': 'sr', 'es': 'es', 'sv': 'sv', 'tr': 'tr', 'uk': 'uk',
}
PLACEHOLDER = re.compile(r'\{\w+\}')


def translate(strings, language):
    protected = []
    maps = []
    for value in strings:
        mapping = {match: str(987650000 + i) for i, match in enumerate(dict.fromkeys(PLACEHOLDER.findall(value)))}
        for name, token in mapping.items():
            value = value.replace(name, token)
        protected.append(value)
        maps.append(mapping)
    query = urllib.parse.urlencode({'client': 'gtx', 'sl': 'en', 'tl': language, 'dt': 't', 'q': '\n'.join(protected)})
    for attempt in range(6):
        try:
            with urllib.request.urlopen('https://translate.googleapis.com/translate_a/single?' + query, timeout=45) as response:
                data = json.load(response)
            result = ''.join(part[0] or '' for part in data[0]).split('\n')
            if len(result) != len(strings):
                if len(strings) > 1:
                    return [translate([value], language)[0] for value in strings]
                raise ValueError('Unexpected translation line count')
            for index, mapping in enumerate(maps):
                for name, token in mapping.items():
                    flexible = r'[\s,.' + '\u00a0' + r']*'.join(token)
                    result[index] = re.sub(flexible, token, result[index])
                    if token not in result[index]:
                        if len(strings) > 1:
                            return [translate([value], language)[0] for value in strings]
                        pieces = re.split(r'(\{\w+\})', strings[index])
                        translated = []
                        for piece in pieces:
                            if not piece or PLACEHOLDER.fullmatch(piece) or not piece.strip():
                                translated.append(piece)
                            else:
                                value = translate([piece.strip()], language)[0]
                                translated.append((' ' if piece[0].isspace() else '') + value + (' ' if piece[-1].isspace() else ''))
                        logging.warning('language=%s placeholder_fragment_fallback=%s', language, strings[index])
                        return [''.join(translated)]
                    result[index] = result[index].replace(token, name)
                if sorted(PLACEHOLDER.findall(result[index])) != sorted(PLACEHOLDER.findall(strings[index])):
                    raise ValueError('Placeholder mismatch')
            return [value.strip() for value in result]
        except Exception:
            if attempt == 5:
                raise
            time.sleep(2 ** attempt)


def generate(locale, language):
    path = ROOT / f'app_{locale}.arb'
    if path.exists():
        logging.info('locale=%s status=existing', locale)
        return
    platform_locale = {'pt_PT': 'pt', 'zh_Hant_TW': 'zh_TW'}.get(locale, locale)
    mo = pathlib.Path('/platform-locale') / platform_locale / 'LC_MESSAGES/django.mo'
    catalog = gettext.GNUTranslations(mo.open('rb')) if mo.exists() else gettext.NullTranslations()
    output = {'@@locale': locale}
    pending = []
    reused = 0
    for key, value in SOURCE.items():
        if key.startswith('@'):
            continue
        translated = catalog.gettext(value)
        if key in ('appTitle', 'english', 'portuguese'):
            output[key] = value
        elif translated != value and sorted(PLACEHOLDER.findall(translated)) == sorted(PLACEHOLDER.findall(value)):
            output[key] = translated
            reused += 1
        else:
            pending.append(key)
    batches = []
    current = []
    length = 0
    for key in pending:
        if length + len(SOURCE[key]) > 1800 and current:
            batches.append(current)
            current, length = [], 0
        current.append(key)
        length += len(SOURCE[key]) + 1
    if current:
        batches.append(current)
    for batch in batches:
        values = translate([SOURCE[key] for key in batch], language)
        output.update(zip(batch, values))
    ordered = {key: (locale if key == '@@locale' else value if key.startswith('@') else output[key]) for key, value in SOURCE.items()}
    path.write_text(json.dumps(ordered, ensure_ascii=False, indent=2) + '\n')
    logging.info('locale=%s status=complete platform_strings=%d translated_strings=%d', locale, reused, len(pending))


if __name__ == '__main__':
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        list(pool.map(lambda pair: generate(*pair), LANGUAGES.items()))

    # Native reminders also need resources when the app is closed.
    import xml.etree.ElementTree as ET
    resources = pathlib.Path('/workspace/mobile/android/app/src/main/res')
    native_source = ET.parse(resources / 'values/reminders.xml').getroot()
    def native(pair):
        locale, language = pair
        qualifier = 'b+' + locale.replace('_', '+') if '_' in locale else ('iw' if locale == 'he' else locale)
        destination = resources / f'values-{qualifier}' / 'reminders.xml'
        if destination.exists():
            return
        values = translate([element.text for element in native_source], language)
        root = ET.Element('resources')
        for element, value in zip(native_source, values):
            ET.SubElement(root, 'string', element.attrib).text = value.replace("'", "\\'")
        destination.parent.mkdir(parents=True, exist_ok=True)
        ET.indent(root)
        ET.ElementTree(root).write(destination, encoding='unicode')
        logging.info('locale=%s native=complete', locale)
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        list(pool.map(native, LANGUAGES.items()))
