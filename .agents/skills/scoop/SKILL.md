---
name: scoop
description: Create, update, or debug Scoop manifests.
---

Example: `bucket/meka.json` · [Schema](https://raw.githubusercontent.com/ScoopInstaller/Scoop/master/schema.json) · [Field order](https://github.com/ScoopInstaller/.github/blob/main/.github/CONTRIBUTING.md#for-scoop-buckets)

Check: `./bin/checkver.ps1 -App <app>`. `-Update` applies newer versions; `-ForceUpdate` also rewrites unchanged versions.

After edits (app name without `.json`):

```powershell
./bin/reorder.ps1 -App <app>
./bin/formatjson.ps1 -App <app>
```
