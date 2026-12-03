"""Install a reviewed Penpot to Flutter bundle without executing bundle content."""
import base64
import json
import logging
import sys
from pathlib import Path
logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')
bundle = json.loads(Path(sys.argv[1]).read_text())
root = Path(__file__).parent / 'gallery'
assert bundle['formatVersion'] == 1
for entry in bundle['files']:
    path = entry['path']
    assert path.startswith('lib/generated/penpot/') and '..' not in Path(path).parts
    target = root / path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(entry['source'])
for entry in bundle['assets']:
    path = entry['filename']
    assert path.startswith('assets/penpot/') and '..' not in Path(path).parts
    target = root / path
    target.parent.mkdir(parents=True, exist_ok=True)
    content = entry['content']
    target.write_bytes(base64.b64decode(content) if entry['encoding'] == 'base64' else content.encode())
logging.info('installed files=%d assets=%d',len(bundle['files']),len(bundle['assets']))
logging.info('integration=%s',bundle.get('integration'))
