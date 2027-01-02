---
name: scoop
description: Create, update, or debug Scoop manifests and PowerShell scripts in this bucket.
---

See the [field order template](app-name.json.template). The local schema is `$env:SCOOP_HOME/schema.json`, or `Join-Path (scoop prefix scoop) schema.json` if `SCOOP_HOME` is unset.

Prefer manifest fields when they cover the behavior. For hooks, use Scoop helpers and [native PowerShell 7](pwsh7.md).

## Manifest patterns

- **Paths:** With `no_junction: true`, `$dir` or `scoop prefix <app>` works without `apps/<app>/current`. For DLL registration, `$original_dir` in `post_install` points to the specific version even with `current` enabled (`weasel-np`).
- **Environment:** In `env_set`, `env!:NAME` overrides a shim variable, `env?:NAME` supplies a default, and plain names expose variables outside the shim.
- **Launchers:** In executable shims, `%NAME%` in `env!:` reads another package’s variable at launch; `$env:NAME` resolves at install. Placing non-executable launchers in `shortcuts` leaves `bin` for shims that support these variables (`bucket/msvc/`).

## GitHub releases

- **Stable:** `"checkver": "github"` works when the homepage is the repository. Otherwise, specify `"checkver": { "github": "owner/repo" }`.
- **Prereleases only:** `"checkver": { "github": "owner/repo", "prerelease": true }`.
- **Mixed channels or nonstandard tags:** Custom selectors can distinguish releases. When tag and asset versions differ, match `$.assets[*].browser_download_url` on `/releases/latest` to capture the tag as `version` and the filename version separately (see `$matchBase` in `piliplus-portable`).
- GitHub asset digests make `autoupdate.hash` optional.

## Manifest checks

After manifest edits, set `$app` to the filename without `.json`:

```powershell
./bin/checkver.ps1 -App $app
./bin/checkurls.ps1 -App $app
./bin/checkhashes.ps1 -App $app
./bin/reorder.ps1 -App $app
./bin/formatjson.ps1 -App $app
./bin/test.ps1
```

For changed update rules, add `-ForceUpdate` to `checkver.ps1` and review the version, URLs and hashes. To fill hashes, add `-Update` to `checkhashes.ps1`.
