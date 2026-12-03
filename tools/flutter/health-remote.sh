#!/usr/bin/env bash
set -euo pipefail
project_root=$(cd "$(dirname "$0")/../.." && pwd)
remote_dir=builds/babybuddy-for-android/incidents-metrics-20261202/source
ssh -o BatchMode=yes jatoba "test -d '$remote_dir' && test -w '$remote_dir'"
rsync -az --exclude=.git --exclude=.gradle --exclude=.dart_tool \
  --exclude=build --exclude=coverage --exclude=local.properties \
  --exclude='*.jks' --exclude='*.keystore' --exclude='.env*' \
  --exclude=artifacts --exclude=legacy_icons --exclude=/app --exclude=/3rdparty \
  "$project_root/" "jatoba:$remote_dir/"
ssh -o BatchMode=yes jatoba "cd '$remote_dir' && docker run --rm --cpus=4 --memory=8g --mount type=bind,src=\"\$(pwd)\",dst=/workspace --mount type=volume,src=babybuddy-flutter-pub,dst=/root/.pub-cache --mount type=volume,src=babybuddy-flutter-gradle,dst=/root/.gradle --mount type=volume,src=babybuddy-flutter-maven,dst=/root/.m2 --mount type=volume,src=babybuddy-flutter-sdk,dst=/opt/android-sdk-linux --mount type=bind,src=/home/jairomr/builds/babybuddy-for-android/signing,dst=/root/.android babybuddy-flutter:3.38.3 bash tools/flutter/health-container.sh '${1:-check}'"
