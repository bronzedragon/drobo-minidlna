#!/usr/bin/env bash

### bash best practices ###
# exit on error code
set -o errexit
# exit on unset variable
set -o nounset
# return error of last failed command in pipe
set -o pipefail
# expand aliases
shopt -s expand_aliases
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
ROOT="$(pwd -P)"
[[ "$ROOT" != /mnt/DroboFS && "$ROOT" != /mnt/DroboFS/* ]] || { echo "Refusing live Drobo path" >&2; exit 1; }
for path in target target/stage target/stage/minidlna target/install download; do
  [[ ! -L "$path" ]] || { echo "Refusing symlink: $path" >&2; exit 1; }
done
# print trace
set -o xtrace

### logfile ###
timestamp="$(date +%Y-%m-%d_%H-%M-%S)"
logfile="logfile_${timestamp}.txt"
echo "${0} ${@}" > "${logfile}"
# save stdout to logfile
exec 1> >(tee -a "${logfile}")
# redirect errors to stdout
exec 2> >(tee -a "${logfile}" >&2)

### environment setup ###
export NAME=minidlna
export RUNTIME_DIR=/mnt/DroboFS/Shares/DroboApps/minidlna
export DEST="${ROOT}/target/stage/${NAME}"
source crosscompile.sh
export DEPS="${PWD}/target/install"
export CFLAGS="${CFLAGS:-} -Os -fPIC"
export CXXFLAGS="${CXXFLAGS:-} ${CFLAGS}"
export CPPFLAGS="-I${DEPS}/include"
export LDFLAGS="-Wl,-rpath,${RUNTIME_DIR}/lib -Wl,-rpath-link,${DEST}/lib -L${DEST}/lib"
export PKG_CONFIG_PATH=
export PKG_CONFIG_LIBDIR="${DEST}/lib/pkgconfig:${DEPS}/lib/pkgconfig:${DEPS}/share/pkgconfig"
JOBS="${JOBS:-4}"
[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || exit 1
alias make='make -j"$JOBS" V=1 VERBOSE=1'

# Source verification: fail closed unless explicitly exploratory.
_download() {
  local file="$1" url="$2" folder="$3" digest tmp
  [[ "$file" =~ ^[A-Za-z0-9._+-]+$ && "$folder" =~ ^[A-Za-z0-9._+-]+$ ]] || return 1
  [[ "$file" != . && "$file" != .. && "$folder" != . && "$folder" != .. ]] || return 1
  digest="$(awk -v f="$file" '$2==f {print $1}' sources.sha256)"
  if [[ ! "$digest" =~ ^[0-9a-fA-F]{64}$ ]]; then
    [[ "${ALLOW_UNVERIFIED_SOURCES:-0}" == 1 ]] || { echo "Missing trusted SHA256: $file" >&2; return 1; }
    echo "WARNING: unverified source: $file" >&2
    digest=""
  fi
  mkdir -p download target
  [[ ! -L "download/$file" ]] || return 1
  if [[ ! -f "download/$file" ]]; then
    tmp="$(mktemp download/.partial.XXXXXX)"
    if ! curl --fail --location --proto '=https' --proto-redir '=https' --retry 2 --output "$tmp" "$url"; then
      rm -f -- "$tmp"; return 1
    fi
    if [[ -n "$digest" ]] && ! printf '%s  %s\n' "$digest" "$tmp" | sha256sum -c -; then
      rm -f -- "$tmp"; return 1
    fi
    mv -- "$tmp" "download/$file"
  fi
  if [[ -n "$digest" ]]; then printf '%s  %s\n' "$digest" "download/$file" | sha256sum -c -; fi
  rm -rf -- "target/$folder"
  tar -xf "download/$file" -C target --no-same-owner --no-same-permissions
  [[ -d "target/$folder" && ! -L "target/$folder" ]]
}
_download_tgz() { _download "$@"; }
_download_xz() { _download "$@"; }

# Create the DroboApp tgz file.
_create_tgz() {
  local FILE="${PWD}/${NAME}.tgz"

  if [[ -f "${FILE}" ]]; then
    rm -v "${FILE}"
  fi

  pushd "${DEST}"
  tar --sort=name --mtime="@${SOURCE_DATE_EPOCH:-0}" --numeric-owner --owner=0 --group=0 -cf - . | gzip -n > "${FILE}.tmp"
  mv "${FILE}.tmp" "${FILE}"
  (cd "$ROOT" && sha256sum minidlna.tgz > minidlna.tgz.sha256)
  popd
}

# Package the DroboApp
_package() {
  [[ -f "$DEST/sbin/minidlnad" && ! -L "$DEST/sbin/minidlnad" ]] || { echo "No staged executable" >&2; return 1; }
  cp -a src/dest/. "$DEST/"
  # Normalize libtool build-time RPATH in all dynamic ELF files.
  while IFS= read -r -d '' file; do
    if readelf -h "$file" >/dev/null 2>&1 && readelf -d "$file" 2>/dev/null | grep -E 'NEEDED|RPATH|RUNPATH' >/dev/null; then
      patchelf --force-rpath --set-rpath "$RUNTIME_DIR/lib" "$file"
    fi
  done < <(find "$DEST" -type f -print0)
  bash scripts/verify-binary.sh "$DEST/sbin/minidlnad"
  find "${DEST}" -name "._*" -print -delete
  _create_tgz
}

# Remove all compiled files.
_clean() {
  rm -rf -- target
  rm -f -- minidlna.tgz minidlna.tgz.sha256
}

# Removes all files created during the build.
_dist_clean() {
  _clean
  rm -rf -- download
}

### application-specific functions ###
source app.sh

case "${1:-}" in
  clean)     _clean ;;
  distclean) _dist_clean ;;
  package)   _package ;;
  check)     bash scripts/check-toolchain.sh ;;
  ""|all)    bash scripts/check-toolchain.sh; mkdir -p "$DEST/lib" "$DEPS"; _build ;;
  zlib|libuuid|sqlite|libexif|libjpeg|libid3tag|libogg|libvorbis|flac|ffmpeg|minidlna) bash scripts/check-toolchain.sh; mkdir -p "$DEST/lib" "$DEPS"; "_build_$1" ;;
  *) echo "Unknown command" >&2; exit 1 ;;
esac
