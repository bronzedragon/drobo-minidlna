# MiniDLNA for DroboFS

Community-maintained continuation of the original DroboPorts MiniDLNA DroboApp. The target is ReadyMedia (MiniDLNA) 1.3.3 on legacy DroboFS, with configurable DLNA server icons.

**Status:** development; the imported source still builds MiniDLNA 1.1.4. No new installable release or hardware compatibility claim is made yet.

## Target

- DroboFS, ARMv5TE / ARM926EJ-S, software floating point.
- Legacy Linux 2.6.22.18 and the original firmware userspace ABI (verify on hardware).
- Compiler prefix: `arm-none-linux-gnueabi`.
- Installation directory: `/mnt/DroboFS/Shares/DroboApps/minidlna`.
- Keep existing media configuration and custom artwork across upgrades; no automatic destructive database operations.

## Source provenance

Original repository: [droboports/minidlna](https://github.com/droboports/minidlna), branch `drobofs`, commit [c5dfae1](https://github.com/droboports/minidlna/commit/c5dfae122307b83e8e3b2fcd599c5fc06d8d7b31). The `upstream/drobofs` branch in this repository records a verified snapshot, not the original commit history. Its Git tree SHA is `7293b0ab63527d009eab3eeebb2e3ef9a9287bf0`. See [original README](https://github.com/bronzedragon/drobo-minidlna/blob/upstream/drobofs/README.md).

## Build status

The build now stages under `target/stage/minidlna` and always names the package `minidlna.tgz`. Build on a local filesystem in an isolated Linux VM/container, never on a mounted NAS.

Supply the original DroboFS SDK/toolchain (not the 5N or modern hard-float SDK) and validate it:

```sh
BUILD_TOOLCHAIN=/path/to/fs ./build.sh check
```

Optional amd64 host container (requires Docker and a separately acquired legacy compiler):

```sh
docker build --platform linux/amd64 -t drobo-minidlna-builder -f docker/Dockerfile .
docker run --rm --platform linux/amd64 --user "$(id -u):$(id -g)" \
  -v "$PWD:/workspace" -v /path/to/fs:/opt/drobo-toolchain:ro \
  drobo-minidlna-builder check
```

Source downloads use HTTPS and fail closed until trusted SHA-256 values are entered in `sources.sha256`. For isolated historical research only, `ALLOW_UNVERIFIED_SOURCES=1` permits unpinned sources; do not distribute or deploy that output. Once checksums and toolchain are verified, run `./build.sh all` (or container command `all`).

No legacy toolchain is bundled and no actual cross-build has yet been validated. The host container is a proposed build environment, not a verified firmware SDK. ELF checks only test architecture attributes; compare interpreter, library versions and kernel requirements to the real NAS before installation.

See [ROADMAP.md](ROADMAP.md) for acceptance gates and planned work.

## License

GPL-2.0; original license and attribution retained. Third-party libraries retain their respective licenses. This is an independent community project, not an official Drobo release.
