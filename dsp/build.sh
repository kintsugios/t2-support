#!/bin/bash
# Builds kintsugios-t2-dsp, the audio profiles of KAIT2EN, for the t2linux kernel.
# Usage: dsp/build.sh <output directory>
set -euo pipefail
COMMIT=fbe569a5b8b92467114ed172363be9ef3d7bc50e
here=$(cd "$(dirname "$0")" && pwd)
out=$(mkdir -p "$1" && cd "$1" && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
git -C "$work" init -q src
git -C "$work/src" fetch -q --depth 1 https://github.com/kaiT2en/KaiT2en-Fedora "$COMMIT"
git -C "$work/src" checkout -q FETCH_HEAD
git -C "$work/src" apply "$here"/*.patch
(cd "$work/src" && bash dsp/packaging/source-archive.sh "$work/kintsugios-t2-dsp_0.1.0.orig.tar.gz")
tar -C "$work" -xf "$work/kintsugios-t2-dsp_0.1.0.orig.tar.gz"
cd "$work/t2-dsp-0.1.0"
cp -r dsp/packaging/debian debian
dpkg-buildpackage -us -uc -b
cp "$work"/*.deb "$out/"
