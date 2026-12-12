#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
source crosscompile.sh
for executable in "$CC" "$CXX" "$AR" "$AS" "$RANLIB" "$STRIP"; do
  [[ -x "$executable" ]] || { echo "Missing toolchain executable: $executable" >&2; exit 1; }
done
case "$("$CC" -dumpmachine)" in arm*-linux-gnueabi) ;; *) echo "Wrong compiler target" >&2; exit 1;; esac
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
printf 'int main(void) { return 0; }\n' > "$tmp/probe.c"
"$CC" -march=armv5te -mtune=arm926ej-s -mfloat-abi=soft "$tmp/probe.c" -o "$tmp/probe"
bash scripts/verify-binary.sh "$tmp/probe"
echo "ABI still requires comparison to real DroboFS firmware."
