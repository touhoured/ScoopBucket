---
name: scoop
description: Create, update, or debug Scoop manifests.
---

This bucket assumes `no_junction: true`, so `current` does not exist.

Example: `bucket/meka.json` · [Schema](schema.json) · [Field order](app-name.json.template)

After edits (app name without `.json`), `formatjson.ps1` fixes line endings when it runs:

```powershell
# Check
./bin/checkver.ps1 -App <app>
./bin/checkurls.ps1 -App <app>
./bin/checkhashes.ps1 -App <app>

# Format
./bin/reorder.ps1 -App <app>
./bin/formatjson.ps1 -App <app>

# Test
./bin/test.ps1
```
