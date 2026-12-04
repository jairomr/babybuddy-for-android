#!/usr/bin/env bash
set -euo pipefail
# A separate UID avoids sharing root's exhausted host inotify instance quota.
# Only this disposable container's SDK and home permissions are changed.
useradd --uid 23579 --create-home analyzer
chmod o+x /root
chown -R analyzer:analyzer /sdks/flutter
git config --global --add safe.directory /sdks/flutter
runuser -u analyzer -- git config --global --add safe.directory /sdks/flutter
cd /workspace/mobile
runuser -u analyzer -- flutter analyze --no-pub
