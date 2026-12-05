#!/usr/bin/env bash
# Builds/tests only in an isolated Docker workspace on Jatoba.
set -euo pipefail
project_root=$(cd "$(dirname "$0")/../.." && pwd)
backend_root=${1:-"$project_root/../babybuddy"}
test -f "$backend_root/manage.py"
remote_dir=$(ssh -o BatchMode=yes jatoba 'mktemp -d /home/jairomr/builds/babybuddy-for-android/offline-care.XXXXXX')
[[ "$remote_dir" =~ ^/home/jairomr/builds/babybuddy-for-android/offline-care\.[a-zA-Z0-9]+$ ]]
mkdir -p "$project_root/artifacts/offline-care"
ssh jatoba "mkdir -p '$remote_dir/android' '$remote_dir/backend'"
excludes=(--exclude=.git --exclude=.venv --exclude=.dart_tool --exclude=.gradle --exclude=build --exclude=coverage --exclude=artifacts --exclude=node_modules --exclude=__pycache__ --exclude=.codex-attachments --exclude='*.sqlite*' --exclude='.env*' --exclude='*.keystore' --exclude='*.jks' --exclude=local.properties --exclude=data --exclude=media)
rsync -az --no-group "${excludes[@]}" --exclude=legacy_icons --exclude='app_localizations*.dart' --exclude=/app --exclude=/3rdparty "$project_root/" "jatoba:$remote_dir/android/"
rsync -az --no-group "${excludes[@]}" "$backend_root/" "jatoba:$remote_dir/backend/"
ssh jatoba bash -s -- "$remote_dir" <<'REMOTE' 2>&1 | tee "$project_root/artifacts/offline-care/check.log"
set -euo pipefail
run_dir=$1
run_id=${run_dir##*.}
network="bb-offline-$run_id"
backend="bb-offline-api-$run_id"
image="babybuddy-offline-flutter:$run_id"
docker image inspect babybuddy-pumping-test:20261205 --format '{{.Id}}'
docker volume inspect babybuddy-pumping-venv --format '{{.Name}}'
test -f /home/jairomr/builds/babybuddy-for-android/signing/debug.keystore
cd "$run_dir/android"
DOCKER_BUILDKIT=0 docker build --cpu-quota=400000 --memory=8g -t "$image" -f tools/flutter/Dockerfile .
docker image inspect "$image" --format '{{.Id}}'
docker network create "$network"
cleanup() { docker logs "$backend" > "$run_dir/api.log" 2>&1 || true; docker rm -f "$backend" >/dev/null 2>&1 || true; docker network rm "$network" >/dev/null 2>&1 || true; }
trap cleanup EXIT
docker run -d --name "$backend" --network "$network" --network-alias bb-offline-api --cpus=2 --memory=4g -e DJANGO_SETTINGS_MODULE=offline_settings -e PYTHONPATH=/fixtures:/workspace --mount "type=bind,src=$run_dir/backend,dst=/workspace,readonly" --mount "type=bind,src=$run_dir/android/tools/flutter/api-test,dst=/fixtures,readonly" --mount type=volume,src=babybuddy-pumping-venv,dst=/opt/venv,readonly babybuddy-pumping-test:20261205 uv run --no-sync python /fixtures/notes_start.py
docker run --rm --network "$network" --cpus=4 --memory=8g -e API_TEST_URL=http://bb-offline-api:8000 --mount "type=bind,src=$run_dir/android,dst=/workspace" --mount type=volume,src=babybuddy-flutter-pub,dst=/root/.pub-cache --mount type=volume,src=babybuddy-flutter-gradle,dst=/root/.gradle --mount type=volume,src=babybuddy-flutter-maven,dst=/root/.m2 --mount type=volume,src=babybuddy-flutter-sdk,dst=/opt/android-sdk-linux --mount type=bind,src=/home/jairomr/builds/babybuddy-for-android/signing,dst=/root/.android "$image" bash -c 'bash tools/flutter/fetch-icons.sh && bash tools/flutter/offline-check.sh && cd mobile/android && ./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2 && cd .. && flutter build apk --release --target-platform android-arm64'
REMOTE
rsync -az "jatoba:$remote_dir/android/mobile/build/app/outputs/flutter-apk/app-release.apk" "$project_root/artifacts/offline-care/Maria-Morgana-offline.apk"
# This script does not publish an APK or deploy the API.
