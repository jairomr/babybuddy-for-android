"""Complete only feature 036 messages in existing catalogs, in Docker on Jatoba."""
import concurrent.futures
import json
import logging
from translate_catalogs import ROOT, SOURCE, LANGUAGES, translate

logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')


def complete(pair):
    locale, language = pair
    path = ROOT / f'app_{locale}.arb'
    catalog = json.loads(path.read_text())
    keys = [key for key in SOURCE if key.startswith('health') and key not in catalog]
    if keys:
        catalog.update(zip(keys, translate([SOURCE[key] for key in keys], language)))
    catalog['@healthProfileUnit'] = SOURCE['@healthProfileUnit']
    path.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + '\n')
    logging.info('locale=%s added=%d', locale, len(keys))


with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
    list(pool.map(complete, LANGUAGES.items()))
path = ROOT / 'app_zh.arb'
catalog = json.loads(path.read_text())
source = json.loads((ROOT / 'app_zh_Hans.arb').read_text())
for key, value in source.items():
    if key.startswith('health') or key == '@healthProfileUnit':
        catalog[key] = value
path.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + '\n')
