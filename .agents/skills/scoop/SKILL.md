---
name: scoop
description: Create, update, or debug Scoop manifests and PowerShell scripts in this bucket.
---

- With `no_junction: true`, use `$dir` or `scoop prefix <app>`, never `apps/<app>/current`.
- In `env_set`, use `env!:NAME` for a shim override or `env?:NAME` for a default. Keep plain names for variables needed outside the shim.
- For executable shims, use `%NAME%` in `env!:` values to read a peer package’s published variable at launch, not `$env:NAME` (resolved at install). Keep non-executable launchers in `shortcuts`, not `bin`, so every shim can carry the environment. See `bucket/msvc/`.
- Follow [style](STYLE.md) and [field order](app-name.json.template).
- Use the local manifest schema at `$env:SCOOP_HOME/schema.json`. If `SCOOP_HOME` is unset, use `Join-Path (scoop prefix scoop) schema.json`.

Set `$app` to the manifest name without `.json`.

- `./bin/checkhashes.ps1 -App $app -Update` can fill in hashes automatically.
- Omit `autoupdate.hash` when GitHub provides asset digests.
- When GitHub tags differ from asset versions, match `$.assets[*].browser_download_url` on `/releases/latest`. Capture the tag as `version` and the filename version separately (e.g. `$matchBase` in `piliplus-portable`).
- Test changed update rules with `./bin/checkver.ps1 -App $app -ForceUpdate`. Review the version, URLs, and hashes.

After manifest edits:

```powershell
./bin/checkver.ps1 -App $app
./bin/checkurls.ps1 -App $app
./bin/checkhashes.ps1 -App $app
./bin/reorder.ps1 -App $app
./bin/formatjson.ps1 -App $app
./bin/test.ps1
```
