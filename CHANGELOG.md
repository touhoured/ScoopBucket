# Changelog

## 2026-12-31

- Deprecated `hydra-download-manager`. Version 1.2.0 is archived in `deprecated/` and no longer checked for updates.
- Added `ntmount` (Windows 11 24H2+, admin). In PowerShell use `mount.exe`.
- Added `msvc` + `windows-sdk`. Reinstall both from this bucket; use `vcvars.ps1` instead of the old wrappers.
- `msvc` and `windows-sdk` now use Scoop `checkver` and `autoupdate` through Excavator. The separate daily workflow was removed.
- **Scoop:** Native shims expand SDK `%VAR%` references at launch; tool paths stay process-local.
- Replaced `ladybird-nightly` with `ladybird` (Windows x64 alpha). Install separately; migrate profiles manually. Use the shim or shortcut for `persist\ladybird`.

## 2026-12-28

- `freehand` switched to `touhoured/FreeHand` (ChatGPT sign-in). Reinstall if version unchanged.
- **Scoop:** GitHub `owner/repo` shorthand, `prerelease: true` (`windows-terminal-preview`), asset digests (`freehands`).
- **Scoop:** `env!:` scopes `MUSICFOX_ROOT` and pnpm paths to shims. `PNPM_HOME` stays user-wide.
- `netch-fork`: standalone WinUI, run `Netch.App.exe` as admin. Back up 1.x rules. Only Mihomo bundled.

## 2026-12-27

- Deprecated `sarasagothic-superttc`, `pingfang-sf-sc-vf`, `harmonyos-sans-sc-vf`, `misans-vf` and 10 Maple Mono variants.
- Maple Mono: keep `maple-mono-nf-cn-vf` or `maple-mono-nl-nf-cn-vf` (no ligatures). Drop `-normal` for default glyphs.
- Reinstall Maple Mono and Noto variable fonts to register by Shell title.

## 2026-12-25

- `piliplus` → `piliplus-portable`. Install separately; persists `hive`.
- Fixed `opensteamtool` ↔ `steam-opensteamtool` lookup without `current` junctions.
