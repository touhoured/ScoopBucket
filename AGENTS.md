# AGENTS.md

- On Linux, skip line-ending conversions (`.gitattributes` handles it).

## Scoop manifests

- After editing a manifest, run `bin/reorder.ps1 -App <app>` then `bin/formatjson.ps1 -App <app>` (pwsh 7.5+).
- Field order: see the [bucket guide](https://github.com/ScoopInstaller/.github/blob/main/.github/CONTRIBUTING.md#for-scoop-buckets). Types and structure: see the [schema](https://raw.githubusercontent.com/ScoopInstaller/Scoop/refs/heads/master/schema.json).
