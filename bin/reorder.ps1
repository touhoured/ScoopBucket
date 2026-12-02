#Requires -Version 7.5
param(
    [string] $App = '*',
    [string[]] $Dir = @("$PSScriptRoot/../bucket", "$PSScriptRoot/../deprecated")
)

$ErrorActionPreference = 'Stop'
$FieldOrder = @(
    '$schema', '_comment', '##', 'version', 'description', 'homepage', 'license',
    'notes', 'depends', 'suggest', 'url', 'hash', 'architecture', 'innosetup',
    'extract_dir', 'extract_to', 'pre_install', 'installer', 'post_install',
    'env_add_path', 'env_set', 'bin', 'shortcuts', 'persist', 'pre_uninstall',
    'uninstaller', 'post_uninstall', 'psmodule', 'checkver', 'autoupdate', 'cookie'
)

Get-ChildItem -LiteralPath $Dir -Filter "$App.json" -File -Recurse |
    ForEach-Object {
        $Manifest = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json -AsHashtable -DateKind String
        if ($Manifest -isnot [hashtable]) { return }

        $Sorted = [System.Management.Automation.OrderedHashtable]::new()
        foreach ($Key in $FieldOrder) {
            if ($Manifest.ContainsKey($Key)) {
                $Sorted[$Key] = $Manifest[$Key]
            }
        }
        foreach ($Key in $Manifest.psbase.Keys) {
            if (!$Sorted.ContainsKey($Key)) {
                $Sorted[$Key] = $Manifest[$Key]
            }
        }

        $OriginalJson = ConvertTo-Json -InputObject $Manifest -Depth 100
        $SortedJson = ConvertTo-Json -InputObject $Sorted -Depth 100
        if ($SortedJson -cne $OriginalJson) {
            Set-Content -LiteralPath $_.FullName -Value $SortedJson -Encoding utf8
        }
    }
