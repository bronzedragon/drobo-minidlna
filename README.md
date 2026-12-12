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

The original scripts are retained on main for now. They require a compatible DroboFS cross-toolchain, not a generic modern ARM hard-float compiler. Some legacy URLs and dependencies need repair. The legacy build derives the application name from the checkout directory: until fixed, clone into a directory named `minidlna` rather than `drobo-minidlna`. Run builds only in an isolated Linux VM/container, never against a mounted live DroboApps directory.

See [ROADMAP.md](ROADMAP.md) for acceptance gates and planned work.

## License

GPL-2.0; original license and attribution retained. Third-party libraries retain their respective licenses. This is an independent community project, not an official Drobo release.
