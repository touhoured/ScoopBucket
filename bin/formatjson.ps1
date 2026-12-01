param(
    [string] $App = '*',
    [string[]] $Dir = @("$PSScriptRoot/../bucket", "$PSScriptRoot/../deprecated")
)

$ScoopHome = $env:SCOOP_HOME
if (!$ScoopHome) { $ScoopHome = scoop prefix scoop }

foreach ($Path in $Dir) {
    & "$ScoopHome/bin/formatjson.ps1" -App $App -Dir $Path
}
