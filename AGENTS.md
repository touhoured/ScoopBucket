# AGENTS.md

`.gitattributes` handles line endings. `bin/formatjson.ps1` formats JSON.

## Scoop manifests

For a manifest you are editing, run `.\bin\reorder.ps1 -App app-name` to
apply the [Scoop bucket field order](https://github.com/ScoopInstaller/.github/blob/main/.github/CONTRIBUTING.md#for-scoop-buckets).
Then run `.\bin\formatjson.ps1 -App app-name` for JSON formatting. Both commands
accept wildcards and an optional `-Dir`. Without an app filter they process
`bucket` and `deprecated` recursively. Reordering requires PowerShell 7.5 or later.

Use the [Scoop schema](https://raw.githubusercontent.com/ScoopInstaller/Scoop/refs/heads/master/schema.json)
as a reference for field types and structure. Follow the bucket guide and existing
official manifests for field order.

Use full PowerShell cmdlet names and named path parameters in manifest hooks.
Use `-LiteralPath` for literal file paths where supported and `-Path` for
wildcards. Use explicit executable names for native commands.
