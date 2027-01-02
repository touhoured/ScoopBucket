# PowerShell 7

Develop and test with PowerShell 7.7, keeping scripts compatible with 7.4+.

- Positional arguments work well when their meaning is clear, as in `Get-Content $file` or `Copy-Item $src $dest`.
- Prefer direct invocation for ordinary commands. `Start-Process` is useful when you need process control.
- Start with PowerShell defaults. Add `-Encoding`, `-ErrorAction` or `-Force` when the task calls for different behavior. Use output suppression or `try`/`catch` when the script needs to filter output or handle a specific failure.
