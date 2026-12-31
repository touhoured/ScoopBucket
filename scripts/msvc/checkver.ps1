#Requires -Version 7.4
param([string] $Page)

$items = ($Page | ConvertFrom-Json).channelItems
$product = $items | Where-Object id -eq Microsoft.VisualStudio.Product.BuildTools
$license = ($product.localizedResources | Where-Object language -eq en-US).license
$source = $items | Where-Object id -eq Microsoft.VisualStudio.Manifests.VisualStudio
$packages = @{}

foreach ($package in (Invoke-RestMethod $source.payloads[0].url).packages) {
    if ($package.type -eq 'Vsix' -and $package.language -in $null, 'en-US') {
        $packages[$package.id] = $package
    }
}

function Get-VcPackage($part) {
    $key = $packages["Microsoft.VisualCpp.$part"].dependencies.PSObject.Properties.Name
    $packages[$key]
}

$headers = (Get-VcPackage 'CRT.Headers').payloads[0].url
$archive = [IO.Compression.ZipArchive]::new((Invoke-WebRequest $headers).RawContentStream)
$entry = $archive.Entries.Where({ $_.FullName -like 'Contents/VC/Tools/MSVC/*' }, 'First')
$tools = $entry[0].FullName.Split('/')[4]
$archive.Dispose()
$version = $packages['Microsoft.VisualCpp.Tools.HostX64.TargetX64'].version

"$version $tools $license $headers"
foreach ($cpu in 'x64', 'x86', 'arm64') {
    $compiler = Get-VcPackage "Tools.Host$cpu.Target$cpu"
    $resource = $compiler.dependencies.PSObject.Properties.Name -like '*.Res.base'
    $compiler.payloads[0].url
    $packages[$resource].payloads[0].url
    (Get-VcPackage "CRT.$cpu.Desktop").payloads[0].url
    (Get-VcPackage "CRT.$cpu.Store").payloads[0].url
}
