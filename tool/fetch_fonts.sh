#!/usr/bin/env bash
# Downloads the pinned Instrument Sans and Instrument Serif fonts into
# assets/fonts. The fonts are not committed. Run once locally, and CI runs it
# before every build.
set -euo pipefail

cd "$(dirname "$0")/.."
dir="assets/fonts"
commit="99c71a05dd6b9e1224bd42d3ecef52ad91f72f65"
base="https://raw.githubusercontent.com/google/fonts/${commit}/ofl"

checksums="b24f1812584816958afcf22e22d08e44318c5e51651e25d2438efdde389b33b1  InstrumentSans.ttf
498efd461f6ddfcb7a111bf9a565709d2085d48201d501ead960d93e84ffbb88  InstrumentSerif-Regular.ttf"

if [ -d "$dir" ] && (cd "$dir" && echo "$checksums" | sha256sum --check --status 2>/dev/null); then
  echo "Fonts already present."
  exit 0
fi

mkdir -p "$dir"
curl -fsSL -o "$dir/InstrumentSans.ttf" "${base}/instrumentsans/InstrumentSans%5Bwdth%2Cwght%5D.ttf"
curl -fsSL -o "$dir/InstrumentSerif-Regular.ttf" "${base}/instrumentserif/InstrumentSerif-Regular.ttf"
(cd "$dir" && echo "$checksums" | sha256sum --check --status)
echo "Fonts installed."
