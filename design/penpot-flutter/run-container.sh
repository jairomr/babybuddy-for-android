#!/usr/bin/env bash
set -euo pipefail
# A dedicated UID avoids the host root user's exhausted inotify instance quota.
# Ownership changes are restricted to the disposable container and this run.
export VALIDATION_MODE=${1:-all}
export HOME=/tmp/penpot-home PUB_CACHE=/work/pub-cache
mkdir -p "$HOME" "$PUB_CACHE" /work/evidence
chown -R 42420:42420 /sdks/flutter /work/gallery /work/evidence "$HOME" "$PUB_CACHE"
trap 'chown -R 1000:1000 /work/gallery /work/evidence' EXIT
setpriv --reuid=42420 --regid=42420 --clear-groups bash -lc '
  set -euo pipefail
  flutter pub get
  dart format lib test
  if [[ "$VALIDATION_MODE" == all ]]; then flutter analyze; fi
  flutter test --reporter expanded
  if [[ "$VALIDATION_MODE" == all ]]; then flutter build web --release; fi
'
