& {
    $tools = Get-Item "$PSScriptRoot\VC\Tools\MSVC\*"
    $bin = (Get-Item "$tools\bin\Host*\*\cl.exe").Directory
    $cpu = $bin.Name
    $env:VCINSTALLDIR = "$PSScriptRoot\VC\"
    $env:VCToolsInstallDir = "$tools\"
    $env:VCToolsVersion = $tools.Name
    $env:VSCMD_ARG_HOST_ARCH = $bin.Parent.Name.Substring(4)
    $env:VSCMD_ARG_TGT_ARCH = $cpu
    $env:INCLUDE = "$tools\include"
    $env:LIB = "$tools\lib\$cpu"
    $path = @($bin.FullName)

    $sdk = scoop prefix windows-sdk
    if ($sdk -and (Test-Path "$sdk\Lib\*\um\$cpu")) {
        $kit = (Get-Item "$sdk\Lib\*").Name
        $include = "$sdk\Include\$kit"
        $lib = "$sdk\Lib\$kit"
        $env:WindowsSdkDir = "$sdk\"
        $env:WindowsSDKVersion = "$kit\"
        $env:UniversalCRTSdkDir = "$sdk\"
        $env:UCRTVersion = $kit
        $env:INCLUDE += ";$include\ucrt;$include\shared;$include\um;$include\winrt;$include\cppwinrt"
        $env:LIB += ";$lib\ucrt\$cpu;$lib\um\$cpu"
        $env:DISTUTILS_USE_SDK = '1'
        $path += "$sdk\bin\$kit\$env:VSCMD_ARG_HOST_ARCH"
    }

    $env:PATH = ($path + ($env:PATH -split ';' | Where-Object { $_ -notin $path })) -join ';'
}
