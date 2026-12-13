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

$JsonOptions = @{}
if ((Get-Command ConvertFrom-Json).Parameters.ContainsKey('DateKind')) {
    $JsonOptions.DateKind = 'String'
}

Get-ChildItem -LiteralPath $Dir -Filter "$App.json" -File -Recurse |
    ForEach-Object {
        $Manifest = [IO.File]::ReadAllText($_.FullName) | ConvertFrom-Json @JsonOptions
        if ($Manifest -isnot [System.Management.Automation.PSCustomObject]) { return }

        $Keys = $Manifest.PSObject.Properties.Name
        $Sorted = [ordered]@{}
        foreach ($Key in $FieldOrder) {
            if ($Key -cin $Keys) {
                $Sorted[$Key] = $Manifest.$Key
            }
        }
        foreach ($Key in $Keys) {
            if (!$Sorted.Contains($Key)) {
                $Sorted[$Key] = $Manifest.$Key
            }
        }

        $OriginalJson = ConvertTo-Json -InputObject $Manifest -Depth 100
        $SortedJson = ConvertTo-Json -InputObject $Sorted -Depth 100
        if ($SortedJson -cne $OriginalJson) {
            [IO.File]::WriteAllLines($_.FullName, [string[]]$SortedJson)
        }
    }
