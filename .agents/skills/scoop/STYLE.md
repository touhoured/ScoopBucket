# Scoop style

- Prefer manifest fields over hooks. Use native PowerShell and Scoop helpers in hooks.
- Prefer positional arguments where clear, e.g. `Get-Content $file` or `Copy-Item $src $dest`.
- Invoke commands directly unless process control requires `Start-Process`.
- Rely on PowerShell defaults. Omit redundant `-Encoding`, `-ErrorAction`, `-Force`, output suppression, and defensive `try`/`catch`.

## GitHub releases

- Stable: use `"checkver": "github"` for a repository homepage, otherwise `"checkver": { "github": "owner/repo" }`.
- Prerelease only: use `"checkver": { "github": "owner/repo", "prerelease": true }`.
- Keep custom selectors for mixed channels or nonstandard tags.
