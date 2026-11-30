#!/usr/bin/env bash
set -euo pipefail
case "${1:-check}" in check|format|preview|api|notes-api) action="${1:-check}" ;; *) exit 2 ;; esac
project_root=$(cd "$(dirname "$0")/../.." && pwd)
remote_dir=builds/babybuddy-for-android/flutter-interface
if [[ "$action" == preview ]]; then
  remote_dir=builds/babybuddy-for-android/flutter-interface-preview
fi
if [[ "$action" == api || "$action" == notes-api ]]; then
  remote_dir=builds/babybuddy-for-android/flutter-interface-api
fi
network_args=""
if [[ "$action" == api || "$action" == notes-api ]]; then network_args="--network babybuddy-mobile-test"; fi
signing_args=""
if [[ "$action" == check ]]; then
  ssh -o BatchMode=yes jatoba 'test -f builds/babybuddy-for-android/signing/debug.keystore' || {
    echo 'Missing persistent debug signing key on Jatoba; restore it before building.' >&2
    exit 1
  }
  signing_args="--mount type=bind,src=/home/jairomr/builds/babybuddy-for-android/signing,dst=/root/.android"
fi
image_name=babybuddy-flutter:3.38.3
mkdir -p "$project_root/artifacts"
ssh -o BatchMode=yes jatoba "mkdir -p '$remote_dir'"
rsync -az --exclude=.git --exclude=.gradle --exclude=.dart_tool \
  --exclude=build --exclude=coverage --exclude=local.properties \
  --exclude='*.jks' --exclude='*.keystore' --exclude='.env*' \
  --exclude=artifacts --exclude=legacy_icons --exclude=/app --exclude=/3rdparty \
  "$project_root/" "jatoba:$remote_dir/"
if ssh -o BatchMode=yes jatoba "cd '$remote_dir' && docker build -t '$image_name' -f tools/flutter/Dockerfile . && docker run --rm $network_args $signing_args --cpus=4 --memory=8g --mount type=bind,src=\"\$(pwd)\",dst=/workspace --mount type=volume,src=babybuddy-flutter-pub,dst=/root/.pub-cache --mount type=volume,src=babybuddy-flutter-gradle,dst=/root/.gradle --mount type=volume,src=babybuddy-flutter-maven,dst=/root/.m2 --mount type=volume,src=babybuddy-flutter-sdk,dst=/opt/android-sdk-linux '$image_name' bash tools/flutter/container.sh '$action'" \
  2>&1 | tee "$project_root/artifacts/$action.log"; then
  result=0
else
  result=$?
fi
if [[ "$result" -eq 0 ]]; then
  case "$action" in
    format)
      rsync -az --exclude='app_localizations*.dart' "jatoba:$remote_dir/mobile/lib/" "$project_root/mobile/lib/"
      rsync -az --exclude=previews "jatoba:$remote_dir/mobile/test/" "$project_root/mobile/test/"
      ;;
    preview)
      mkdir -p "$project_root/artifacts/previews"
      rsync -az "jatoba:$remote_dir/mobile/test/previews/" "$project_root/artifacts/previews/"
      ;;
    check)
      rsync -az "jatoba:$remote_dir/mobile/build/app/outputs/flutter-apk/app-debug.apk" "$project_root/artifacts/babybuddy-preview.apk"
      rsync -az "jatoba:$remote_dir/mobile/coverage/lcov.info" "$project_root/artifacts/lcov.info"
      ;;
  esac
  rsync -az "jatoba:$remote_dir/mobile/pubspec.lock" "$project_root/mobile/pubspec.lock"
fi
exit "$result"
