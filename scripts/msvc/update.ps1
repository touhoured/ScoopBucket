#Requires -Version 7.4

$architectures = [ordered]@{ '64bit' = 'x64'; '32bit' = 'x86'; arm64 = 'arm64' }
$bucket = "$PSScriptRoot/../../bucket/msvc"

function Get-SdkPaths($cpu) {
    $include = '%WindowsSdkDir%Include\%WindowsSDKVersion%'
    $lib = '%WindowsSdkDir%Lib\%WindowsSDKVersion%'
    [ordered]@{
        'env!:PATH'    = "%WindowsSdkDir%bin\%WindowsSDKVersion%$cpu;%PATH%"
        'env!:INCLUDE' = "${include}ucrt;${include}shared;${include}um;${include}winrt;${include}cppwinrt"
        'env!:LIB'     = "${lib}ucrt\$cpu;${lib}um\$cpu"
    }
}

function Get-MsvcManifest {
    $items = (Invoke-RestMethod https://aka.ms/vs/stable/channel).channelItems
    $product = $items | Where-Object id -eq Microsoft.VisualStudio.Product.BuildTools
    $license = $product.localizedResources | Where-Object language -eq en-US
    $source = $items | Where-Object id -eq Microsoft.VisualStudio.Manifests.VisualStudio
    $catalog = Invoke-RestMethod $source.payloads[0].url
    $packages = @{}
    foreach ($package in $catalog.packages) {
        if ($package.type -eq 'Vsix' -and $package.language -in $null, 'en-US') {
            $packages[$package.id] = $package
        }
    }

    function Get-VcPackage($part) {
        $key = $packages["Microsoft.VisualCpp.$part"].dependencies.PSObject.Properties.Name
        $packages[$key]
    }

    $headers = (Get-VcPackage 'CRT.Headers').payloads[0]
    $archive = [IO.Compression.ZipArchive]::new((Invoke-WebRequest $headers.url).RawContentStream)
    $entry = $archive.Entries.Where({ $_.FullName -like 'Contents/VC/Tools/MSVC/*' }, 'First')
    $tools = 'VC\Tools\MSVC\' + $entry[0].FullName.Split('/')[4]
    $archive.Dispose()

    $builds = [ordered]@{}
    foreach ($arch in $architectures.Keys) {
        $cpu = $architectures[$arch]
        $compiler = Get-VcPackage "Tools.Host$cpu.Target$cpu"
        $resource = $compiler.dependencies.PSObject.Properties.Name -like '*.Res.base'
        $files = [ordered]@{
            tools     = $compiler.payloads[0]
            resources = $packages[$resource].payloads[0]
            headers   = $headers
            desktop   = (Get-VcPackage "CRT.$cpu.Desktop").payloads[0]
            store     = (Get-VcPackage "CRT.$cpu.Store").payloads[0]
        }
        $bin = "$tools\bin\Host$cpu\$cpu"
        $sdk = Get-SdkPaths $cpu
        $builds[$arch] = [ordered]@{
            url         = @($files.Keys.ForEach({ "$($files[$_].url)#/$_.zip" }))
            hash        = $files.Values.sha256
            extract_dir = @('Contents') * $files.Count
            env_set     = [ordered]@{
                'env!:PATH'    = "`$dir\$bin;$($sdk.'env!:PATH')"
                'env!:INCLUDE' = "`$dir\$tools\include;$($sdk.'env!:INCLUDE')"
                'env!:LIB'     = "`$dir\$tools\lib\$cpu;$($sdk.'env!:LIB')"
            }
            bin         = @('cl', 'link', 'lib', 'nmake', 'dumpbin', 'editbin' | ForEach-Object { "$bin\$_.exe" })
        }
    }
    [ordered]@{
        version      = $packages['Microsoft.VisualCpp.Tools.HostX64.TargetX64'].version
        description  = 'Microsoft Visual C++ compiler, linker, headers and libraries'
        homepage     = 'https://learn.microsoft.com/cpp/'
        license      = [ordered]@{ identifier = 'Proprietary'; url = $license.license }
        notes        = 'Install windows-sdk for Windows headers and libraries. Open Developer PowerShell for MSVC or run . "$(scoop prefix msvc)\vcvars.ps1".'
        architecture = $builds
        pre_install  = @(
            '$root = if ($bucket) { Find-BucketDirectory $bucket -Root } else { (Get-Item $url).Directory.Parent.Parent }'
            'Copy-Item "$root\scripts\msvc\vcvars.ps1" $dir'
            '''@pwsh -NoExit -WorkingDirectory ~ -File "%~dp0vcvars.ps1"'' | Set-Content "$dir\vcvars.cmd"'
        )
        shortcuts    = ,@('vcvars.cmd', 'Developer PowerShell for MSVC')
    }
}

function Get-SdkManifest {
    $nuget = 'https://api.nuget.org/v3'
    $package = 'microsoft.windows.sdk.cpp'
    $names = @($package) + @($architectures.Values | ForEach-Object { "$package.$_" })
    $versions = foreach ($name in $names) {
        (Invoke-RestMethod "$nuget-flatcontainer/$name/index.json").versions -notlike '*-*'
    }
    $version = ($versions | Group-Object | Where-Object Count -eq $names.Count |
        Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1).Name
    $files = @{}
    foreach ($name in $names) {
        $entry = Invoke-RestMethod "$nuget/registration5-semver1/$name/$version.json"
        $metadata = Invoke-RestMethod $entry.catalogEntry
        $algorithm = $metadata.packageHashAlgorithm.ToLowerInvariant()
        $hash = [Convert]::ToHexString([Convert]::FromBase64String($metadata.packageHash)).ToLowerInvariant()
        $files[$name] = @{ url = "$($entry.packageContent)#/$name.zip"; hash = "${algorithm}:$hash" }
    }
    $kit = $version -replace '\.\d+$', '.0'
    $builds = [ordered]@{}
    foreach ($arch in $architectures.Keys) {
        $cpu = $architectures[$arch]
        $parts = $files[$package, "$package.$cpu"]
        $builds[$arch] = [ordered]@{
            url         = $parts.url
            hash        = $parts.hash
            extract_dir = @('c', 'c')
            env_set     = [ordered]@{ WindowsSdkDir = '$dir\'; WindowsSDKVersion = "$kit\" } + (Get-SdkPaths $cpu)
            bin         = @('rc', 'mt', 'midl', 'signtool', 'makeappx' | ForEach-Object { "bin\$kit\$cpu\$_.exe" })
        }
    }
    [ordered]@{
        version      = $version
        description  = 'Windows SDK for C++ with headers, libraries, Universal CRT and build tools'
        homepage     = 'https://developer.microsoft.com/windows/downloads/windows-sdk/'
        license      = [ordered]@{ identifier = 'Proprietary'; url = 'https://aka.ms/WinSDKLicenseURL' }
        architecture = $builds
        extract_to   = @('.', "Lib\$kit")
    }
}

function Write-Manifest($app, $manifest) {
    $path = "$bucket/$app.json"
    $json = ConvertTo-Json $manifest -Depth 8
    if (Test-Path $path) {
        $current = Get-Content $path -Raw | ConvertFrom-Json -AsHashtable
        if ([version]$current.version -gt [version]$manifest.version) { return }
        if ((ConvertTo-Json $current -Depth 8) -ceq $json) { return }
    }
    Set-Content $path ($json -replace '(?m)^( +)', '$1$1')
    "${app}: $($manifest.version)"
}

[IO.Directory]::CreateDirectory($bucket) | Out-Null
Write-Manifest msvc (Get-MsvcManifest)
Write-Manifest windows-sdk (Get-SdkManifest)
