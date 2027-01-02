# Changelog

## 2027-01-02

- `weasel-np` now registers DLLs directly from Scoop (Windows x64, admin required). Existing users need to back up Rime data and reinstall.

## 2026-12-31

- Deprecated `hydra-download-manager`.
- Added `ntmount` (Windows 11 24H2+, admin required).
- Added `msvc` and `windows-sdk`. Reinstall both to switch to `vcvars.ps1`.
- **Scoop:** MSVC and SDK now use Excavator updates and process-local tool paths via native shims.
- `ladybird` replaces `ladybird-nightly` (Windows x64 alpha). Profiles require manual migration.

## 2026-12-28

- `freehand` switched to `touhoured/FreeHand` with ChatGPT sign-in. Reinstall if the version is unchanged.
- **Scoop:** Adopted GitHub repository shorthand, prerelease filtering and asset digests.
- **Scoop:** Musicfox and pnpm now use shim-scoped environment variables. `PNPM_HOME` remains user-wide.
- `netch-fork` switched to standalone WinUI (admin required) and bundles only Mihomo. Back up 1.x rules before upgrading.

## 2026-12-27

- Deprecated `sarasagothic-superttc`, `pingfang-sf-sc-vf`, `harmonyos-sans-sc-vf`, `misans-vf` and 10 Maple Mono variants.
- Maple Mono replacements: `maple-mono-nf-cn-vf` or `maple-mono-nl-nf-cn-vf` (no ligatures).
- Maple Mono and Noto variable fonts need reinstallation for updated registration.

## 2026-12-25

- `piliplus-portable` replaces `piliplus` and requires a separate install.
- Fixed `opensteamtool` and `steam-opensteamtool` lookup without `current` junctions.
