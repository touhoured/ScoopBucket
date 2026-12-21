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

$archivePattern = '^yong-win-\d+\.\d+\.\d+-\d+\.7z$'
$latestArchive = $directory.lb |
    Where-Object wjm -Match $archivePattern |
    Sort-Object sj -Descending |
    Select-Object -First 1

$fileName = $latestArchive.wjm
$server = $latestArchive.fwq.ToLower()
$downloadTicket = $directory.ml.xzpz.Split(',')[0]
$filePath = $latestArchive.pz
"$fileName $server $downloadTicket $filePath"
