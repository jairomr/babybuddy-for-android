#!/usr/bin/env bash
set -euo pipefail
test -f /.dockerenv
cd /workspace
bash tools/flutter/fetch-icons.sh
cd mobile
flutter pub get
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test
bash ../tools/app-updates/analyze-isolated-user.sh
flutter test --coverage --reporter expanded
(cd android && ./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2)
flutter build apk --release --target-platform android-arm64
