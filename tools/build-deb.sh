#!/bin/bash
# Builds both packages. Usage: tools/build-deb.sh <output directory>
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
out=$(mkdir -p "$1" && cd "$1" && pwd)
# The build container of https://github.com/kintsugios/apt has neither
missing=()
for program in git python3; do command -v "${program}" >/dev/null || missing+=("${program}"); done
if [ "${#missing[@]}" -gt 0 ]; then apt-get install -y -q --no-install-recommends "${missing[@]}" >/dev/null; fi

work=$(mktemp -d); trap 'rm -rf "${work}"' EXIT
cp -r "${root}/touchbar" "${work}/touchbar"
(cd "${work}/touchbar" && dpkg-buildpackage -us -uc -b)
cp "${work}"/*.deb "${out}/"
"${root}/dsp/build.sh" "${out}"
