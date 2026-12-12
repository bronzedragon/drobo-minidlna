# Development roadmap

## v1.3.3-drobo.1-alpha — Reproduce the original build
- [x] Verify repository access and pin upstream DroboFS source.
- [x] Import all original files and modes; verify exact upstream tree.
- [x] Preserve a baseline branch and original GPL license.
- [ ] Locate and validate ARMv5TE cross-toolchain and legacy kernel/userspace ABI.
- [x] Separate package identity (`minidlna`) from checkout directory and isolate build staging.
- [ ] Pin dependency URLs and SHA-256 digests; restore historical source downloads.
- [x] Add shell syntax/isolation checks and host-container CI definitions.
- [ ] Validate actual cross-build and reproducibility in CI.
- [ ] Produce and inspect original 1.1.4 TGZ; smoke-test on DroboFS.

## v1.3.3-drobo.2-alpha — MiniDLNA upgrade
- [ ] Pin official MiniDLNA 1.3.3 source.
- [ ] Resolve compiler and dependency compatibility; test older FFmpeg API compatibility before choosing a newer version.
- [ ] Verify ARMv5TE, soft-float, ELF interpreter, shared-library dependencies and symbol versions against firmware.
- [ ] Verify SSDP discovery, media indexing and playback on hardware.

## v1.3.3-drobo.3-beta — Configurable server icons
- [ ] Add proposed `server_icon=default|drobo|custom` and `server_icon_dir` settings.
- [ ] Retain embedded default artwork and optionally bundle original DroboPorts artwork subject to licensing review.
- [ ] Serve 48x48 and 120x120 PNG/JPEG variants from a fixed allowlist; bounded reads, format/dimension validation and safe fallback.
- [ ] Provide desktop image converter and on-device `set-server-icon` helper.
- [ ] Preserve custom icons and configuration across updates; restart without forcing a media rescan.
- [ ] Test HTTP GET/HEAD, MIME types, invalid/missing files, path traversal, and client rediscovery.

## v1.3.3-drobo.4-rc1 — Release candidate
- [ ] Review dependency vulnerabilities and compatibility; patch or update where feasible.
- [ ] Test fresh install, upgrade, restart, uninstall behavior and rollback on physical hardware.
- [ ] Back up existing database before migration; do not assume old database is backward-compatible.
- [ ] Publish TGZ, SHA-256 checksum, corresponding source and license notices.

## v1.3.3-drobo.4 — Production release
- [ ] All acceptance gates pass and documented limitations are published.

Drobo 5N / other models are out of initial scope. Until validation, do not expose the service to untrusted networks or install development packages on a production NAS.
