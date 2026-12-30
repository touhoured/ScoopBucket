# Changelog

## 2026-12-31

- **Added** `windows-sdk` with standalone Windows SDK tools, headers and libraries. Its tool shims use `WindowsSdkDir` and `WindowsSDKVersion` to locate the installed SDK.
- **Added** `ladybird` for official Windows x64 alpha releases. The Scoop shim and shortcut use `persist\ladybird` as the profile directory. Launching the executable directly uses the default profile.
- **Deprecated** `ladybird-nightly`. Install `ladybird` separately. Existing profiles are not migrated automatically.

## 2026-12-28

- **Changed** `freehand` now tracks `touhoured/FreeHand` for Persistent reasoning with ChatGPT sign-in. Reinstall to switch builds at the same version.
- **Scoop features** GitHub checks now use `owner/repo` shorthand. `windows-terminal-preview` uses `prerelease: true` to track only prereleases, and `freehands` uses GitHub asset digests instead of a separate checksum file.
- **Scoop features** `go-musicfox` and `pnpm` use `env!:` to set `MUSICFOX_ROOT` and pnpm's store, cache, and state directories through Scoop shims. Running the executables directly bypasses these settings. `PNPM_HOME` remains user-wide.
- **Changed** `netch-fork` now uses the self-contained WinUI build. Run `Netch.App.exe` as administrator. Scoop keeps `data`, `mode`, and `logging`; back up custom rules before upgrading from 1.x. Only Mihomo is bundled; install Xray or sing-box from Downloads if needed.

## 2026-12-27

- **Deprecated** `sarasagothic-superttc`, `pingfang-sf-sc-vf`, `harmonyos-sans-sc-vf`, `misans-vf`, and ten Maple Mono variants. Their manifests moved to `deprecated/` and no longer receive updates through this bucket. The supported Maple Mono packages are `maple-mono-nf-cn-vf` and `maple-mono-nl-nf-cn-vf`.
- **Changed** Maple Mono and Noto variable fonts to register by Windows Shell title rather than filename. Reinstall existing packages to apply the new registration names.

## 2026-12-25

- **Replaced** `piliplus` with `piliplus-portable`. The new package uses the `touhoured/PiliPlus` fork and persists the `hive` directory. Install it by its new name.
- **Fixed** `opensteamtool` and `steam-opensteamtool` failing to locate each other when Scoop's `current` junctions are disabled.
