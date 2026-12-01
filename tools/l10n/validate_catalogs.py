"""Validate all shipped catalogs in Docker without network access."""
import json
import logging
import pathlib
import re
import xml.etree.ElementTree as ET

logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')
root = pathlib.Path('/workspace/mobile')
source = json.loads((root / 'lib/l10n/app_en.arb').read_text())
keys = {key for key in source if not key.startswith('@')}
pattern = re.compile(r'\{\w+\}')
paths = sorted((root / 'lib/l10n').glob('app_*.arb'))
for path in paths:
    data = json.loads(path.read_text())
    assert {key for key in data if not key.startswith('@')} == keys, path
    for key in keys:
        assert isinstance(data[key], str) and data[key].strip(), (path, key)
        assert sorted(pattern.findall(source[key])) == sorted(pattern.findall(data[key])), (path, key)
    logging.info('catalog=%s messages=%d status=valid', path.name, len(keys))
for path in (root / 'android/app/src/main/res').glob('values*/reminders.xml'):
    elements = ET.parse(path).getroot()
    assert len(elements) == 6, path
logging.info('catalogs=%d native_resources=valid', len(paths))
