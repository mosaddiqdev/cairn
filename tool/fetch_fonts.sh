#!/usr/bin/env bash
# Downloads the pinned Inter fonts into assets/fonts. The fonts are not committed.
# Run once locally, and CI runs it before every build.
set -euo pipefail

cd "$(dirname "$0")/.."
dir="assets/fonts"
version="4.0"

checksums="64f8be6e55c37e32ef03da99714bf3aa58b8f2099bfe4f759a7578e3b8291123  Inter-Regular.ttf
1bda81124d6ae26ed16a7201e2bd93766af5a3b14faf79eea14d191ebbd41146  Inter-Medium.ttf
0dc98e8aa59585394880f25ab89e6d915ad5134522e961b046ca51fad3a18255  Inter-SemiBold.ttf"

if [ -d "$dir" ] && (cd "$dir" && echo "$checksums" | sha256sum --check --status 2>/dev/null); then
  echo "Inter fonts already present."
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$dir"
curl -fsSL -o "$tmp/inter.zip" "https://github.com/rsms/inter/releases/download/v${version}/Inter-${version}.zip"
unzip -q -j -o "$tmp/inter.zip" \
  extras/ttf/Inter-Regular.ttf \
  extras/ttf/Inter-Medium.ttf \
  extras/ttf/Inter-SemiBold.ttf \
  -d "$dir"
(cd "$dir" && echo "$checksums" | sha256sum --check --status)
echo "Inter fonts installed."
