#!/usr/bin/env bash
set -euo pipefail
test -f /.dockerenv || { echo 'Run in Docker on Jatoba.' >&2; exit 1; }
cd /workspace
bash -n tools/flutter/remote.sh tools/flutter/container.sh tools/flutter/fetch-icons.sh
bash tools/flutter/fetch-icons.sh
cd mobile
flutter pub get
flutter gen-l10n
case "${1:-check}" in
  check)
    dart format --output=none --set-exit-if-changed lib test
    flutter analyze
    flutter test --coverage
    (cd android && ./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2)
    flutter build apk --debug --target-platform android-arm64
    ;;
  format) dart format lib test; dart fix --apply --code=curly_braces_in_flow_control_structures; dart format lib test ;;
  api|notes-api)
    for attempt in {1..30}; do
      if curl --max-time 2 -fsS http://babybuddy-mobile-api-test:8000/api/v2/session/ >/dev/null; then break; fi
      sleep 1
    done
    curl --max-time 2 -fsS http://babybuddy-mobile-api-test:8000/api/v2/session/ >/dev/null
    if [[ "$1" == notes-api ]]; then
      flutter test --dart-define=API_TEST_URL=http://babybuddy-mobile-api-test:8000 test/notes_api_integration_test.dart
    else
      flutter test --concurrency=1 --dart-define=API_TEST_URL=http://babybuddy-mobile-api-test:8000 test/api_integration_test.dart test/countdown_api_integration_test.dart test/events_api_integration_test.dart test/notes_api_integration_test.dart
    fi ;;
  preview) flutter test --dart-define=PREVIEW=true --update-goldens test/preview_test.dart test/summary_preview_test.dart test/notes_preview_test.dart ;;
  *) echo 'Expected check, format, preview, api or notes-api.' >&2; exit 2 ;;
esac
