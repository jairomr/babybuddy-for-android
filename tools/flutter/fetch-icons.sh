#!/usr/bin/env bash
set -euo pipefail
[[ -f /.dockerenv || "${GITHUB_ACTIONS:-}" == true ]] || { echo 'Run in Docker on Jatoba or GitHub Actions.' >&2; exit 1; }
cd "$(dirname "$0")/../.."
mkdir -p mobile/assets/legacy_icons
# Same artwork IDs used by resources.makefile; keep attribution in the app.
while read -r name folder identifier; do
  target="mobile/assets/legacy_icons/$name.png"
  if [[ ! -s "$target" ]]; then
    curl --fail --location --retry 3 --output "$target.tmp" \
      "https://cdn-icons-png.flaticon.com/512/$folder/$identifier.png"
    mv "$target.tmp" "$target"
  fi
done <<'ICONS'
crawl 6056 6056851
diaper 768 768140
sleep 865 865779
bottle 5834 5834939
solid_food 2128 2128614
poop 4063 4063767
wet 3313 3313952
notes 1001 1001371
pumping 1848 1848187
ICONS
if [[ -f tools/flutter/icons.sha256 ]]; then
  if command -v sha256sum >/dev/null; then
    sha256sum --check tools/flutter/icons.sha256
  else
    shasum -a 256 --check tools/flutter/icons.sha256
  fi
fi
