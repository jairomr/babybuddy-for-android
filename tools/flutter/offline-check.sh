#!/usr/bin/env bash
set -euo pipefail
test -f /.dockerenv
cd /workspace/mobile
flutter pub get
flutter gen-l10n
git config --global --add safe.directory /sdks/flutter
useradd --uid 23579 --create-home analyzer
chmod o+x /root
chown -R analyzer:analyzer /sdks/flutter
chmod -R a+rwX lib test .dart_tool
runuser -u analyzer -- git config --global --add safe.directory /sdks/flutter
dart format lib test/offline_care_test.dart test/offline_api_integration_test.dart
runuser -u analyzer -- dart fix --apply --code=curly_braces_in_flow_control_structures,use_null_aware_elements,prefer_interpolation_to_compose_strings lib
dart format lib
runuser -u analyzer -- dart fix --apply --code=curly_braces_in_flow_control_structures,unnecessary_brace_in_string_interps .
dart format lib test/offline_care_test.dart test/offline_api_integration_test.dart
runuser -u analyzer -- flutter analyze --no-pub
flutter test --reporter expanded
if [[ -n "${API_TEST_URL:-}" ]]; then
  flutter test --reporter expanded --dart-define="API_TEST_URL=$API_TEST_URL" test/offline_api_integration_test.dart
fi
