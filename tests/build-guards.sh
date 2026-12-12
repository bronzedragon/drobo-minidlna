#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
for f in build.sh app.sh crosscompile.sh uncrosscompile.sh scripts/*.sh tests/*.sh; do bash -n "$f"; done
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/renamed-checkout"
cp -a build.sh app.sh crosscompile.sh sources.sha256 scripts src "$tmp/renamed-checkout/"
cd "$tmp/renamed-checkout"
if BUILD_TOOLCHAIN="$tmp/no-toolchain" ./build.sh check; then echo "Missing compiler accepted" >&2; exit 1; fi
if ./build.sh package; then echo "Empty package accepted" >&2; exit 1; fi
mkdir "$tmp/protected" target
touch "$tmp/protected/sentinel"
ln -s "$tmp/protected" target/stage
if ./build.sh clean; then echo "Symlink accepted" >&2; exit 1; fi
test -f "$tmp/protected/sentinel"
rm target/stage
mkdir -p target/stage/minidlna
touch target/stage/minidlna/test
./build.sh clean
test ! -e target
test -f "$tmp/protected/sentinel"
echo "Build guard tests passed."
