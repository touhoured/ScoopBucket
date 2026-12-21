$spaceName = 'yongim'
$spaceUrl = "https://$spaceName.ysepan.com"
$windowsDirectoryId = 448795

$page = Invoke-WebRequest $spaceUrl -UseBasicParsing -UserAgent 'curl' -SessionVariable session
$verificationToken = [regex]::Match($page.Content, 'data-verification-token="([^"]+)"').Groups[1].Value

$directoryQuery = @{
    mlbh = $windowsDirectoryId
    kqmm = ''
    wjbh = 0
    ip1  = ''
}
$request = @{
    Uri        = "$spaceUrl/legacy-api/records"
    Method     = 'Post'
    WebSession = $session
    Headers    = @{ RequestVerificationToken = $verificationToken }
    Body       = @{
        dlmc    = $spaceName
        payload = $directoryQuery | ConvertTo-Json -Compress
    }
}
$directory = Invoke-RestMethod @request

$latestArchive = $directory.lb |
    Where-Object wjm -Like 'yong-win-*.7z' |
    Sort-Object sj -Descending |
    Select-Object -First 1

$server = $latestArchive.fwq.ToLower()
$ticket = $directory.ml.xzpz.Split(',')[0]
"https://ys-$server.ysepan.com/v0/$spaceName/$ticket/$($latestArchive.pz)/$($latestArchive.wjm)"
