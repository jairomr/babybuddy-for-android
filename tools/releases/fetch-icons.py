"""Fetch the existing licensed artwork identically on all CI operating systems."""
import hashlib
import logging
import os
from pathlib import Path
import shutil
import time
import urllib.request

logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')
if os.environ.get('GITHUB_ACTIONS') != 'true' and not Path('/.dockerenv').exists():
    raise SystemExit('Run in GitHub Actions or Docker on Jatoba')
root = Path(__file__).resolve().parents[2]
artwork = {'crawl': '6056/6056851', 'diaper': '768/768140', 'sleep': '865/865779',
           'bottle': '5834/5834939', 'solid_food': '2128/2128614', 'poop': '4063/4063767',
           'wet': '3313/3313952', 'notes': '1001/1001371', 'pumping': '1848/1848187'}
for name, identifier in artwork.items():
    target = root / 'mobile/assets/legacy_icons' / f'{name}.png'
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.exists() and target.stat().st_size:
        continue
    temporary = target.with_suffix('.tmp')
    for attempt in range(3):
        try:
            request = urllib.request.Request(f'https://cdn-icons-png.flaticon.com/512/{identifier}.png',
                                             headers={'User-Agent': 'curl/8.0'})
            with urllib.request.urlopen(request, timeout=45) as response, temporary.open('wb') as output:
                shutil.copyfileobj(response, output)
            temporary.replace(target)
            break
        except Exception:
            temporary.unlink(missing_ok=True)
            if attempt == 2:
                raise
            time.sleep(2 * (attempt + 1))
for line in (root / 'tools/flutter/icons.sha256').read_text().splitlines():
    expected, filename = line.split(maxsplit=1)
    if hashlib.sha256((root / filename).read_bytes()).hexdigest() != expected:
        raise SystemExit(f'Artwork checksum mismatch: {filename}')
logging.info('Verified all nine existing artwork checksums')
