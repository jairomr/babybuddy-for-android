#!/usr/bin/env bash
set -euo pipefail
version=$(sed -n 's/^version: \([0-9][0-9.]*\)+.*/\1/p' mobile/pubspec.yaml)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
if [[ "${GITHUB_REF_TYPE:-}" == tag && "${GITHUB_REF_NAME:-}" != "v$version" ]]; then
  echo 'Tag must match mobile/pubspec.yaml version.' >&2
  exit 1
fi
printf 'version=%s\n' "$version" >> "${GITHUB_OUTPUT:-/dev/stdout}"
