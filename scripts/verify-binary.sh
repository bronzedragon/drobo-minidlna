#!/usr/bin/env bash
set -euo pipefail
f="${1:?ELF file required}"
h="$(LC_ALL=C readelf -h "$f")"
a="$(LC_ALL=C readelf -A "$f")"
grep -q 'Class:.*ELF32' <<< "$h"
grep -q 'Data:.*little endian' <<< "$h"
grep -q 'Machine:.*ARM' <<< "$h"
grep -q 'Version5 EABI' <<< "$h"
grep -Eq 'Tag_CPU_arch: v5TE(J)?$' <<< "$a"
if grep -Eq 'hard-float ABI|Tag_ABI_VFP_args: VFP registers|Tag_FP_arch:|Tag_Advanced_SIMD_arch:' <<< "$h"$'\n'"$a"; then
  echo "Unexpected hardware float/SIMD" >&2; exit 1
fi
echo "ARMv5TE EABI attributes verified: $f"
LC_ALL=C readelf -l "$f" | grep 'Requesting program interpreter' || true
LC_ALL=C readelf -d "$f" | grep -E 'NEEDED|RPATH|RUNPATH' || true
