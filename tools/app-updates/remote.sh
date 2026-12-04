#!/usr/bin/env bash
set -euo pipefail
project_root=$(cd "$(dirname "$0")/../.." && pwd)
remote_dir=$(ssh -o BatchMode=yes jatoba 'mkdir -p ~/builds/babybuddy-for-android; mktemp -d ~/builds/babybuddy-for-android/app-updates.XXXXXX')
ssh -o BatchMode=yes jatoba "test -d '$remote_dir' && test -w '$remote_dir' && test -f ~/builds/babybuddy-for-android/signing/debug.keystore"
rsync -rz --exclude=.git --exclude=.gradle --exclude=.dart_tool \
  --exclude=build --exclude=coverage --exclude=local.properties \
  --exclude='*.jks' --exclude='*.keystore' --exclude='.env*' \
  --exclude=.codex-attachments --exclude=artifacts --exclude=legacy_icons \
  --exclude=/app --exclude=/3rdparty "$project_root/" "jatoba:$remote_dir/"
mkdir -p "$project_root/artifacts/app-updates"
printf '%s\n' "$remote_dir" > "$project_root/artifacts/app-updates/remote-directory.txt"
ssh -o BatchMode=yes jatoba "cd '$remote_dir' && docker build -t babybuddy-flutter:3.38.3 -f tools/flutter/Dockerfile . && docker image inspect babybuddy-flutter:3.38.3 --format '{{.Id}}' && docker run --rm --ulimit nofile=65536:65536 --cpus=4 --memory=8g --mount type=bind,src='$remote_dir',dst=/workspace --mount type=volume,src=babybuddy-flutter-pub,dst=/root/.pub-cache --mount type=volume,src=babybuddy-flutter-gradle,dst=/root/.gradle --mount type=volume,src=babybuddy-flutter-maven,dst=/root/.m2 --mount type=volume,src=babybuddy-flutter-sdk,dst=/opt/android-sdk-linux --mount type=bind,src=/home/jairomr/builds/babybuddy-for-android/signing,dst=/root/.android babybuddy-flutter:3.38.3 bash tools/app-updates/android-check.sh" 2>&1 | tee "$project_root/artifacts/app-updates/check.log"
rsync -rz "jatoba:$remote_dir/mobile/build/app/outputs/flutter-apk/app-release.apk" "$project_root/artifacts/app-updates/babybuddy.apk"
rsync -rz "jatoba:$remote_dir/mobile/coverage/lcov.info" "$project_root/artifacts/app-updates/"
