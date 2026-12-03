"""Package already validated sources and web build; run inside Jatoba Docker."""
import logging
import zipfile
from pathlib import Path
logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')
work=Path('/work')
for name,root,prefix in [
    ('BabyBuddy-Penpot-Flutter.zip',work/'handoff','BabyBuddy-Penpot-Flutter'),
    ('BabyBuddy-Galeria-Web.zip',work/'gallery/build/web',''),
]:
    target=work/name
    with zipfile.ZipFile(target,'w',zipfile.ZIP_DEFLATED) as archive:
        for path in sorted(root.rglob('*')):
            relative=path.relative_to(root)
            if not path.is_file() or any(p in ['.dart_tool','build','.git','__pycache__'] for p in relative.parts):continue
            archive.write(path, str(Path(prefix)/relative))
    logging.info('packaged name=%s bytes=%d',name,target.stat().st_size)
