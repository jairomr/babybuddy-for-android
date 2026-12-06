#!/usr/bin/env bash
set -euo pipefail
test -f /.dockerenv
cd /workspace
python3 tools/releases/fetch-icons.py
cd mobile
flutter pub get --enforce-lockfile
flutter gen-l10n
dart format lib/features/care/api_care_store.dart lib/features/reminders/reminder_service.dart test/care_gap_test.dart test/reminders_test.dart test/live_feeding_reminders_test.dart
dart format --output=none --set-exit-if-changed lib test
bash ../tools/app-updates/analyze-isolated-user.sh
flutter test --coverage --reporter expanded
cd android
./gradlew :app:testDebugUnitTest --no-daemon --max-workers=2
cd ..
flutter build apk --release --target-platform android-arm64
/opt/android-sdk-linux/build-tools/36.0.0/apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
sha256sum build/app/outputs/flutter-apk/app-release.apk
