"""Resize existing Android artwork for the native runners; run in Docker."""
import json
import logging
from pathlib import Path
from PIL import Image

logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')
root = Path(__file__).resolve().parents[2]
source = root / 'mobile/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png'
image = Image.open(source).convert('RGB')
catalog = root / 'mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset'
for item in json.loads((catalog / 'Contents.json').read_text())['images']:
    if 'filename' not in item:
        continue
    size = round(float(item['size'].split('x')[0]) * float(item['scale'].rstrip('x')))
    image.resize((size, size), Image.Resampling.LANCZOS).save(catalog / item['filename'])
image.resize((256, 256), Image.Resampling.LANCZOS).save(
    root / 'mobile/windows/runner/resources/app_icon.ico', sizes=[(16,16),(32,32),(48,48),(256,256)])
logging.info('Prepared iOS and Windows icons from existing Android artwork')
