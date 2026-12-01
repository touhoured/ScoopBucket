#Requires -Version 7.5
param(
    [string] $App = '*',
    [string[]] $Dir = @("$PSScriptRoot/../bucket", "$PSScriptRoot/../deprecated")
)

$ErrorActionPreference = 'Stop'
$FieldOrder = @{
    manifest = @(
        '$schema', '_comment', '##', 'version', 'description', 'homepage', 'license',
        'notes', 'depends', 'suggest', 'url', 'hash', 'architecture', 'innosetup',
        'extract_dir', 'extract_to', 'pre_install', 'installer', 'post_install',
        'env_add_path', 'env_set', 'bin', 'shortcuts', 'psmodule', 'persist',
        'pre_uninstall', 'uninstaller', 'post_uninstall', 'checkver', 'autoupdate'
    )
    architecture = @('64bit', '32bit', 'arm64')
    architectureEntry = @(
        'url', 'hash', 'innosetup', 'extract_dir', 'extract_to', 'pre_install',
        'installer', 'post_install', 'env_add_path', 'env_set', 'bin', 'shortcuts',
        'persist', 'pre_uninstall', 'uninstaller', 'post_uninstall', 'checkver'
    )
    autoupdate = @(
        'url', 'architecture', 'hash', 'extract_dir', 'extract_to', 'installer',
        'env_add_path', 'env_set', 'bin', 'shortcuts', 'psmodule', 'persist'
    )
    checkver = @(
        'url', 'github', 'sourceforge', 'useragent', 'script',
        'jp', 'jsonpath', 'xpath', 're', 'regex', 'reverse', 'replace'
    )
    hash = @('mode', 'url', 'type', 'jp', 'jsonpath', 'xpath', 'find', 'regex')
    installer = @('_comment', 'file', 'args', 'script', 'keep')
    license = @('identifier', 'url')
    sourceforge = @('project', 'path')
    uninstaller = @('file', 'args', 'script')
}

function Sort-ManifestValue($Value, $Section) {
    if ($Section -eq 'hash' -and $Value -is [array]) {
        $Items = $Value.Clone()
        for ($Index = 0; $Index -lt $Items.Length; $Index++) {
            $Items[$Index] = Sort-ManifestValue $Items[$Index] 'hash'
        }
        return ,$Items
    }

    if ($Value -isnot [System.Collections.IDictionary] -or !$FieldOrder.ContainsKey($Section)) {
        return ,$Value
    }

    $Sorted = [System.Management.Automation.OrderedHashtable]::new()
    foreach ($Key in $FieldOrder[$Section]) {
        if ($Value.ContainsKey($Key)) {
            $ChildSection = if ($Section -eq 'architecture') { 'architectureEntry' } else { $Key }
            $Sorted[$Key] = Sort-ManifestValue $Value[$Key] $ChildSection
        }
    }
    foreach ($Key in $Value.get_Keys()) {
        if (!$Sorted.ContainsKey($Key)) {
            $Sorted[$Key] = $Value[$Key]
        }
    }
    return $Sorted
}

Get-ChildItem -LiteralPath $Dir -Filter "$App.json" -File -Recurse |
    Where-Object Name -ne '.scoop-migrations.json' |
    ForEach-Object {
        $Manifest = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json -AsHashtable -DateKind String
        $Sorted = Sort-ManifestValue $Manifest 'manifest'
        $OriginalJson = ConvertTo-Json -InputObject $Manifest -Depth 100
        $SortedJson = ConvertTo-Json -InputObject $Sorted -Depth 100
        if ($SortedJson -cne $OriginalJson) {
            Set-Content -LiteralPath $_.FullName -Value $SortedJson -Encoding utf8
        }
    }
