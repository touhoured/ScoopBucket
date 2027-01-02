---
name: scoop
description: Create, update, or debug Scoop manifests and PowerShell scripts in this bucket.
---

## Read the bucket first

Before editing, read two or three relevant manifests in `bucket/`. Start with `freehands.json` for a small GitHub package, then choose examples that match the task:

- `pnpm.json` — aliases, persistent paths, shared vs. shim-only variables, and release channels.
- `piliplus-portable.json` — a fork whose release tag and asset filename carry different versions.
- `msvc/msvc.json` and `msvc/windows-sdk.json` — architecture-specific tools sharing SDK paths at launch.
- `weasel-np.json` — version-specific DLL registration and different cleanup on update vs. uninstall.

Compare how the manifests handle architecture, persistence and updates. Prefer manifest fields where they fit; for hooks, use Scoop helpers and [PowerShell 7](pwsh7.md).

## Check Scoop behavior

The bucket scripts use `$env:SCOOP_HOME` or `scoop prefix scoop` when unset. Check `schema.json` there for field shapes. For behavior that may have changed, compare the relevant source and tests with [Scoop develop](https://github.com/ScoopInstaller/Scoop/tree/develop). Distinguish local support from upstream changes.

- **Paths:** `$dir` and `scoop prefix <app>` work with `no_junction` enabled. In `post_install`, `$original_dir` identifies the real version directory even when `$dir` points to `current`.
- **Renames:** A bucket-root `.scoop-migrations.json` can redirect a missing manifest from `old` to `new` or `bucket/new`. Check data migration separately.

### Environment and launchers

- Plain `env_set` names publish user or system variables. `env!:NAME` requests a shim override; `env?:NAME` supplies a default. Scoop rejects references to an `env?:` default from another entry.
- For shim scope, use `.exe` or `.com` targets throughout `bin`. Mixed targets or unsupported shim features can cause values to be saved outside the shim. Check `Get-ShimEnvSplit` in `lib/shim.ps1` when scope matters.
- `$env:NAME` expands at install; `%NAME%` in native shims reads the launch environment. Direct shortcuts bypass shim settings. For shared PATH additions, `env_add_path` accepts `$dir` and `$persist_dir`.

### GitHub releases

- **Stable:** `"checkver": "github"` uses the repository homepage. For a different source, use `"checkver": { "github": "owner/repo" }`.
- **Prerelease:** `"checkver": { "github": "owner/repo", "prerelease": true }` selects the newest release marked prerelease (`windows-terminal-preview.json`). For rolling tags like `nightly`, Scoop derives a dated version from the release and commit.
- **Custom selection:** For mixed channels or unusual tags, inspect the release data. `piliplus-portable.json` matches `$.assets[*].browser_download_url` on `/releases/latest`, capturing the tag as `version` and filename parts as `$matchBase` and `$matchBuild`.
- **Hashes:** For GitHub release downloads, Scoop looks up the matching asset digest when no hash URL is specified.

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
