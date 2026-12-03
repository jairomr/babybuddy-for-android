#!/usr/bin/env bash
set -euo pipefail
repo_root=$(cd "$(dirname "$0")/../.." && pwd)
remote_root=/home/jairomr/builds/babybuddy-for-android/penpot-handoff-20261202
image=babybuddy-flutter:3.38.3
validation_mode=${1:-all}
ssh jatoba "test -d '$remote_root' && test -w '$remote_root' && docker image inspect '$image' --format '{{.Id}}'"
rsync -rlt --exclude=.dart_tool --exclude=build --exclude=.git "$repo_root/design/penpot-flutter/gallery/" "jatoba:$remote_root/gallery/"
rsync -rlt "$repo_root/design/penpot-flutter/run-container.sh" "jatoba:$remote_root/run-container.sh"
ssh jatoba "docker run --rm --cpus=4 --memory=8g --ulimit nofile=65536:65536 -v '$remote_root:/work' -w /work/gallery '$image' bash /work/run-container.sh '$validation_mode'" 2>&1 | tee "$repo_root/design/penpot-flutter/evidence/flutter-$validation_mode.log"
rsync -rlt "jatoba:$remote_root/gallery/lib/" "$repo_root/design/penpot-flutter/gallery/lib/"
rsync -rlt "jatoba:$remote_root/gallery/test/" "$repo_root/design/penpot-flutter/gallery/test/"
rsync -rlt "jatoba:$remote_root/gallery/pubspec.lock" "$repo_root/design/penpot-flutter/gallery/"
