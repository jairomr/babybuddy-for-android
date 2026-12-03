#!/usr/bin/env bash
set -euo pipefail
test -f /.dockerenv
cd /workspace
case "${1:-check}" in
  translations) python3 tools/l10n/complete_health_catalogs.py ;;
  format)
    bash tools/flutter/fetch-icons.sh
    cd mobile
    flutter pub get
    flutter gen-l10n
    dart format lib/features/health lib/features/care/care_screen.dart lib/core/care_icon.dart test/health* test/support/health_fakes.dart
    ;;
  check)
    python3 tools/l10n/validate_catalogs.py
    cd mobile
    flutter pub get
    flutter gen-l10n
    dart format --output=none --set-exit-if-changed lib/features/health lib/features/care/care_screen.dart lib/core/care_icon.dart test/health* test/support/health_fakes.dart
    flutter analyze
    flutter test --reporter expanded
    (cd android && ./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2)
    ;;
  preview)
    cd mobile
    flutter test --dart-define=PREVIEW=true --update-goldens test/health_preview_test.dart
    ;;
  apk)
    cd mobile
    flutter build apk --release
    ;;
  *) exit 2 ;;
esac
