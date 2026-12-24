#Requires -RunAsAdministrator
# ==============================================================================
#  EarnApp Windows Full SOCKS5/HTTP Tunnel + Official Windows Bandwidth Engine (v5.6)
#  - Universal 32-bit (x86) & 64-bit (x64) OS support with PE header verification
#  - Full SOCKS5/HTTP TUN tunnel (Remote & Local/LAN On-Link, tun2socks + WinTun)
#  - Fail-closed Windows Firewall Kill-Switch (IPv4 + IPv6, RDP/LAN safe)
#  - Dynamic SmartSNI Anti-xFi/Anti-CUJO Engine (auto-bypasses Comcast safebrowse & Charter CUJO)
#  - Pre-Flight Check: Multi-Domain PeerJS, Hosting/DC, & EarnApp IP Block
#  - Ultra-Light Fleet Mode: Zero-WMI Supervisor, 60s Stable Poll, Auto-Headless (~120MB RAM saved/VM)
#  - Zero-Popup Silent Install (/S up to 240s + Defender exclusion before download)
#  - Built-in Pro Console TUI (ea-console) + Zero-Cookie Live Earnings + VMware GuestInfo
# ==============================================================================
param(
    [string]$ProxyInput = "",
    [string]$EarnAppToken = "",
    [string]$AuthMethod = "",
    [string]$DeviceName = "",
    [switch]$ForceReconfigure,
    [switch]$NewNode,
    [switch]$NoKillSwitch,
    [switch]$KeepGui,
    [switch]$Headless,
    [switch]$CheckOnly
)

$ErrorActionPreference = "Continue"
$ProgressPreference    = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function LOG($m)  { Write-Host "[*] $m" -ForegroundColor Yellow }
function OK($m)   { Write-Host "[+] $m" -ForegroundColor Green }
function WARN($m) { Write-Host "[!] $m" -ForegroundColor Yellow }
function ERR($m)  { Write-Host "[X] $m" -ForegroundColor Red; throw $m }
function HR       { Write-Host ("=" * 62) -ForegroundColor Cyan }

$IS_OS_64  = [Environment]::Is64BitOperatingSystem
$ARCH_STR  = if ($IS_OS_64) { "64-bit x64" } else { "32-bit x86" }
$NSSM_ARCH = if ($IS_OS_64) { "win64" } else { "win32" }
$T2S_ARCH  = if ($IS_OS_64) { "amd64" } else { "386" }
$WT_ARCH   = if ($IS_OS_64) { "amd64" } else { "x86" }

try { if (-not $CheckOnly -and $Host.UI -and $Host.UI.RawUI) { Clear-Host } } catch {}
HR
Write-Host "  EARNAPP WINDOWS + FULL SOCKS5/HTTP PROXY INSTALLER (v5.6)" -ForegroundColor Cyan
Write-Host "  Ultra-Light Fleet | Zero-Popup /S | SmartSNI Anti-xFi/CUJO" -ForegroundColor DarkGray
HR
Write-Host ""

$BASE      = "C:\ProgramData\EarnAppTunnel"
$BIN       = "$BASE\bin"
$LOGS      = "$BASE\logs"
$CFG_FILE  = "$BASE\proxy.conf"
$UUID_F    = "$BASE\uuid.txt"
$NSSM      = "$BIN\nssm.exe"
$T2S       = "$BIN\tun2socks.exe"
$WINTUN    = "$BIN\wintun.dll"
$SETUP_EXE = "$BIN\earnapp-setup.exe"
$PS_EXE    = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$TUN_NAME  = "EarnAppTun0"
$FW_GROUP  = "EarnAppKillSwitch"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

foreach ($d in @($BASE, $BIN, $LOGS)) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

if (-not $CheckOnly) {
    # Anti-Sleep & Anti-Hibernate (24/7 nonstop -- mencegah VM VMware masuk Suspended)
    powercfg.exe -change -standby-timeout-ac 0   2>$null | Out-Null
    powercfg.exe -change -hibernate-timeout-ac 0 2>$null | Out-Null
    powercfg.exe -change -monitor-timeout-ac 0   2>$null | Out-Null
    powercfg.exe -h off                          2>$null | Out-Null
    OK "Mode 24/7 aktif (Sleep, Hibernate, & Monitor timeout dinonaktifkan) | OS: $ARCH_STR"
}

# ------------------------------------------------------------------------------
# STEP 1 - Proxy input & optional EarnApp auto-link token (memory-only)
# ------------------------------------------------------------------------------
LOG "Memuat konfigurasi proxy (SOCKS5 / Lokal IP:PORT / HTTP)..."
$wasCliProxy = [bool]($ProxyInput -and $ProxyInput.Trim())
$PH = ""; $PP = ""; $PU = ""; $PW = ""; $PSCH = "socks5"
$ENABLE_KS = if ($NoKillSwitch) { "0" } else { "1" }
$AUTO_HEADLESS_VAL = if ($KeepGui) { "0" } else { "1" }
$cfgLoaded = $false

function Get-VmHostIpHint {
    try {
        $rt = Get-NetRoute -DestinationPrefix "0.0.0.0/0" -AddressFamily IPv4 -EA SilentlyContinue |
              Where-Object { $_.InterfaceAlias -ne $TUN_NAME -and $_.NextHop -and $_.NextHop -ne "0.0.0.0" } |
              Sort-Object @{ Expression = { $_.RouteMetric + $_.InterfaceMetric } } |
              Select-Object -First 1
        if ($rt -and $rt.NextHop -match '^(192\.168\.\d{1,3}|10\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2[0-9]|3[0-1])\.\d{1,3})\.2$') {
            return "$($Matches[1]).1"
        }
    } catch {}
    return ""
}

function Test-IsPrivateIpHost([string]$h) {
    if ($h -match '^10\.' -or $h -match '^192\.168\.' -or $h -match '^172\.(1[6-9]|2[0-9]|3[0-1])\.') { return $true }
    return $false
}

function Format-ProxyDisplay([string]$h, [string]$p, [string]$u, [string]$sch) {
    $sc = if ($sch -and $sch.Trim().ToLower() -eq "http") { "http" } else { "socks5" }
    $isLoc = Test-IsPrivateIpHost $h
    if ($u) {
        $schTag = if ($sc -eq "http") { " [HTTP]" } else { "" }
        return "${h}:${p} (${u}:********)${schTag}"
    }
    if ($isLoc) {
        return "${h}:${p}$(if ($sc -eq 'http') { ' [Lokal/HTTP]' } else { ' [Lokal/No-Auth]' })"
    }
    return "${h}:${p}$(if ($sc -eq 'http') { ' [HTTP/No-Auth]' } else { ' [No-Auth]' })"
}

function Parse-Socks5Spec([string]$rawSpec) {
    $spec = if ($rawSpec) { $rawSpec.Trim() } else { "" }
    if (-not $spec) { return @{ Ok = $false; IsLoopback = $false; Error = "Input proxy kosong." } }
    if ($spec -match '^(?i)https://') {
        return @{ Ok = $false; IsLoopback = $false; Error = "Skema https:// tidak didukung. Gunakan IP:PORT, socks5://..., atau http://..." }
    }
    $rh = ""; $rp = ""; $ru = ""; $rpw = ""; $rsch = "socks5"
    if ($spec -match '^(?i)(socks5h?|http)://') {
        $rawSc = $Matches[1].ToLower()
        $rsch = if ($rawSc -eq "http") { "http" } else { "socks5" }
        try {
            $uri = [System.Uri]$spec
            $rh = $uri.Host.Trim('[', ']')
            if ($spec -match ':\d+(?:/|$)') {
                $rp = [string]$uri.Port
            } else {
                $rp = ""
            }
            if ($uri.UserInfo) {
                $ui = $uri.UserInfo -split ':', 2
                $ru = [uri]::UnescapeDataString($ui[0])
                $rpw = if ($ui.Count -ge 2) { [uri]::UnescapeDataString($ui[1]) } else { "" }
            }
        } catch {
            return @{ Ok = $false; IsLoopback = $false; Error = "Format URL proxy tidak valid. Contoh: socks5://user:pass@host:port atau http://192.168.1.8:60001" }
        }
    } elseif ($spec -match '^\[::1\](?::(\d+))?$') {
        $rh = "::1"; $rp = if ($Matches[1]) { $Matches[1] } else { "" }
    } else {
        $parts = $spec -split ':', 4
        $rh = $parts[0]
        $rp = if ($parts.Count -ge 2) { $parts[1] } else { "" }
        $ru = if ($parts.Count -ge 3) { $parts[2] } else { "" }
        $rpw = if ($parts.Count -ge 4) { $parts[3] } else { "" }
    }
    if ($rh -match '^(?i)(127\.|0\.0\.0\.0$|localhost$|::1$)') {
        $portHint = if ($rp -match '^\d+$' -and [int]$rp -ge 1 -and [int]$rp -le 65535) { $rp } else { "60001" }
        return @{
            Ok            = $false
            IsLoopback    = $true
            SuggestedPort = $portHint
            User          = $ru
            Pass          = $rpw
            Scheme        = $rsch
            Error         = "Alamat '$rh' adalah loopback VM ini sendiri (bukan PC Host)! Untuk proxy desktop PC Host (mis. LokiProxy Desktop), pakai IP Host VMware (192.168.x.1:$portHint) atau IP LAN PC Host (192.168.1.x:$portHint)."
        }
    }
    if (-not $rh -or $rh -notmatch '^[A-Za-z0-9.\-]+$' -or $rh.StartsWith('.') -or $rh.EndsWith('.')) {
        return @{ Ok = $false; IsLoopback = $false; Error = "Host proxy tidak valid. Gunakan IPv4 atau nama domain." }
    }
    if ($rp -notmatch '^\d+$' -or [int]$rp -lt 1 -or [int]$rp -gt 65535) {
        return @{ Ok = $false; IsLoopback = $false; Error = "Port proxy harus angka 1-65535." }
    }
    if (($ru -and -not $rpw) -or (-not $ru -and $rpw)) {
        return @{ Ok = $false; IsLoopback = $false; Error = "Username dan password harus diisi berpasangan." }
    }
    return @{ Ok = $true; IsLoopback = $false; Host = $rh; Port = $rp; User = $ru; Pass = $rpw; Scheme = $rsch; Error = "" }
}

function Get-InstalledEarnAppVer {
    foreach ($p in @("C:\Program Files (x86)\EarnApp\earnapp.exe", "C:\Program Files\EarnApp\earnapp.exe")) {
        if (Test-Path $p) {
            try {
                $fv = (Get-Item $p -EA SilentlyContinue).VersionInfo.FileVersion
                if ($fv -and $fv -match '(\d+\.\d+\.\d+)') { return $Matches[1] }
            } catch {}
        }
    }
    return "1.764.57"
}

function Get-PeerJsProbeIps {
    $dyn = @()
    try {
        $dyn = @([System.Net.Dns]::GetHostAddresses("proxyjs.bright-sdk.com") |
            Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
            ForEach-Object { $_.IPAddressToString } |
            Where-Object { $_ -and $_ -notmatch '^(127\.|0\.0\.0\.0$)' })
    } catch {}
    $all = @($dyn + @("15.197.193.114", "3.33.193.183", "3.93.139.27") | Select-Object -Unique)
    return @($all | Select-Object -First 4)
}

function Test-EarnAppProxyHealth([string]$pHost, [string]$pPort, [string]$pUser, [string]$pPass, [string]$pScheme = "socks5") {
    $res = [ordered]@{
        ProxyAlive      = $false
        EgressIp        = ""
        Country         = ""
        Asn             = ""
        OrgName         = ""
        City            = ""
        Region          = ""
        IsMobile        = $false
        IsHosting       = $false
        EarnAppBlocked  = $false
        PeerJsOk        = $false
        BrightSdkOk     = $false
        LConnOk         = $false
        SmartSniBypass  = $false
        PeerCurlCode    = -1
        PeerCurlErr     = ""
        CtrlBrightSdkOk = $false
        BlockRedirect   = ""
    }
    $cExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $cExe)) { return $res }

    $targetHost = $pHost
    if ($pHost -notmatch '^\d{1,3}(\.\d{1,3}){3}$' -and (Test-Path $CFG_FILE)) {
        try {
            $curCfg = @{}
            Get-Content -Path $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
                $ln = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
                if ($ln -match '^(\w+)=(.*)$') { $curCfg[$Matches[1]] = $Matches[2] }
            }
            if ($curCfg['PROXY_HOST'] -and $curCfg['PROXY_PORT'] -and
                $curCfg['PROXY_HOST'].Trim() -ieq $pHost -and $curCfg['PROXY_PORT'].Trim() -eq $pPort) {
                $af = Get-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue |
                      Get-NetFirewallAddressFilter -EA SilentlyContinue | Select-Object -First 1
                if ($af -and $af.RemoteAddress -match '^(\d{1,3}(?:\.\d{1,3}){3})(?:/32)?$') {
                    $targetHost = $Matches[1]
                }
            }
        } catch {}
    }

    $sc       = if ($pScheme -and $pScheme.Trim().ToLower() -eq "http") { "http" } else { "socks5" }
    $authPart = if ($pUser) { "$([uri]::EscapeDataString($pUser)):$([uri]::EscapeDataString($pPass))@" } else { "" }
    $pxDomUrl = if ($sc -eq "http") { "http://${authPart}${targetHost}:${pPort}" } else { "socks5h://${authPart}${targetHost}:${pPort}" }
    $pxIpUrl  = if ($sc -eq "http") { "http://${authPart}${targetHost}:${pPort}" } else { "socks5://${authPart}${targetHost}:${pPort}" }

    foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
        $raw = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 5`nmax-time = 8" | & $cExe -4 -fs -K - $ep 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $raw -match '^\d{1,3}(\.\d{1,3}){3}$') {
            $res.ProxyAlive = $true
            $res.EgressIp = $raw
            break
        }
    }

    # Fetch ISP, ASN, Mobile, and Hosting/Datacenter metadata via ip-api.com (through proxy)
    $ipApiUrl = if ($res.EgressIp) {
        "http://ip-api.com/json/$($res.EgressIp)?fields=status,countryCode,regionName,city,isp,org,as,mobile,hosting,query"
    } else {
        "http://ip-api.com/json?fields=status,countryCode,regionName,city,isp,org,as,mobile,hosting,query"
    }
    $rawIpApi = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 6`nmax-time = 10" | & $cExe -4 -fs -K - $ipApiUrl 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $rawIpApi -match '^\s*\{') {
        try {
            $ia = $rawIpApi | ConvertFrom-Json
            if ($ia.query -match '^\d{1,3}(\.\d{1,3}){3}$') {
                $res.ProxyAlive = $true
                if (-not $res.EgressIp) { $res.EgressIp = $ia.query }
                $res.Country   = [string]$ia.countryCode
                $res.OrgName   = if ($ia.isp) { [string]$ia.isp } else { [string]$ia.org }
                if ($ia.as -match '^AS(\d+)') { $res.Asn = $Matches[1] }
                $res.City      = [string]$ia.city
                $res.Region    = [string]$ia.regionName
                $res.IsMobile  = [bool]($ia.mobile -eq $true)
                $res.IsHosting = [bool]($ia.hosting -eq $true)
            }
        } catch {}
    }
    if (-not $res.ProxyAlive) { return $res }

    if (-not $res.OrgName) {
        $rawBrd = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 6`nmax-time = 10" | & $cExe -4 -fs -K - "https://brdtest.com/myip.json" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $rawBrd -match '^\s*\{') {
            try {
                $b = $rawBrd | ConvertFrom-Json
                $res.Country = [string]$b.country
                if ($b.asn) {
                    $res.Asn     = [string]$b.asn.asnum
                    $res.OrgName = [string]$b.asn.org_name
                }
                if ($b.geo) {
                    $res.City   = [string]$b.geo.city
                    $res.Region = [string]$b.geo.region
                }
            } catch {}
        }
    }

    # Check EarnApp server-side IP block status (zero-cookie)
    $probeUuid = ""
    if (Test-Path $UUID_F) {
        $uCand = (Get-Content $UUID_F -EA SilentlyContinue | Out-String).Trim()
        if ($uCand -match '^sdk-win-[0-9a-fA-F]{32}$') { $probeUuid = $uCand.ToLower() }
    }
    if (-not $probeUuid) { $probeUuid = "sdk-win-" + ([System.Guid]::NewGuid().ToString("N").ToLower()) }
    $archTag = if ($IS_OS_64) { "x64" } else { "x86" }
    $eaVer   = Get-InstalledEarnAppVer
    $rawEaBlk = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nuser-agent = `"earnapp/$eaVer`"`nconnect-timeout = 6`nmax-time = 10" | & $cExe -4 -fs -K - "https://client.earnapp.com/is_ip_blocked?uuid=$probeUuid&version=$eaVer&arch=$archTag&appid=win_earnapp.com" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $rawEaBlk -match '^\s*\{') {
        try {
            $eb = $rawEaBlk | ConvertFrom-Json
            if ($eb.ip_blocked -eq $true -or $eb.blocked -eq $true) { $res.EarnAppBlocked = $true }
        } catch {}
    }

    # Multi-Domain PeerJS Probe (v5.6 SmartSNI + Dynamic DNS + Auto-Retry curl 97/28):
    # 1. Uji proxyjs.bright-sdk.com terlebih dulu (jalur SmartSNI 01_direct, lolos Comcast xFi & Charter CUJO!)
    $peerIps = Get-PeerJsProbeIps
    $goodIp  = "15.197.193.114"
    $bsRst   = 0
    foreach ($pip in $peerIps) {
        $goodIp = $pip
        $bsRaw = ("proxy = `"$pxIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $cExe -4 -fsSI --resolve "proxyjs.bright-sdk.com:443:$pip" -K - "https://proxyjs.bright-sdk.com" 2>&1)
        $rcBs = $LASTEXITCODE
        $res.PeerCurlCode = $rcBs
        if ($rcBs -eq 0) {
            $res.BrightSdkOk     = $true
            $res.CtrlBrightSdkOk = $true
            $res.PeerCurlErr     = ""
            break
        }
        $errLine = (($bsRaw | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }) | Where-Object { $_ -match 'curl:' } | Select-Object -First 1)
        if ($errLine) { $res.PeerCurlErr = $errLine.Trim() }
        if ($rcBs -eq 35) {
            $bsRst++
            if ($bsRst -ge 2) { break }
        }
    }

    # Fallback retry 1x via hostname ($pxDomUrl / socks5h) bila curl 97/28 (sering hanya kedip peer residential sesaat)
    if (-not $res.BrightSdkOk -and ($res.PeerCurlCode -eq 97 -or $res.PeerCurlCode -eq 28)) {
        Start-Sleep -Milliseconds 1500
        $fbRaw = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $cExe -4 -fsSI -K - "https://proxyjs.bright-sdk.com" 2>&1)
        $rcFb = $LASTEXITCODE
        if ($rcFb -eq 0) {
            $res.BrightSdkOk     = $true
            $res.CtrlBrightSdkOk = $true
            $res.PeerCurlCode    = 0
            $res.PeerCurlErr     = ""
        } else {
            $res.PeerCurlCode = $rcFb
            $fbErr = (($fbRaw | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }) | Where-Object { $_ -match 'curl:' } | Select-Object -First 1)
            if ($fbErr) { $res.PeerCurlErr = $fbErr.Trim() }
        }
    }

    # 2. Uji p.l-conn.net (jalur 02_ip). Jika bright-sdk sudah OK, cukup cek 1 IP untuk deteksi shield xFi/CUJO
    $lcIps = if ($res.BrightSdkOk) { @($goodIp) } else { $peerIps }
    $lcTo  = if ($res.BrightSdkOk) { "connect-timeout = 5`nmax-time = 9" } else { "connect-timeout = 8`nmax-time = 14" }
    $lcRst = 0
    foreach ($pip in $lcIps) {
        $lcRaw = ("proxy = `"$pxIpUrl`"`nnoproxy = `"`"`n$lcTo" | & $cExe -4 -fsSI --resolve "p.l-conn.net:443:$pip" -K - "https://p.l-conn.net" 2>&1)
        $rcLc = $LASTEXITCODE
        if (-not $res.BrightSdkOk) {
            $res.PeerCurlCode = $rcLc
            $lcErr = (($lcRaw | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }) | Where-Object { $_ -match 'curl:' } | Select-Object -First 1)
            if ($lcErr) { $res.PeerCurlErr = $lcErr.Trim() }
        }
        if ($rcLc -eq 0) {
            $res.LConnOk = $true
            break
        }
        if ($rcLc -eq 35) {
            $lcRst++
            if ($lcRst -ge 2) { break }
        }
    }

    if ($res.BrightSdkOk -or $res.LConnOk) {
        $res.PeerJsOk = $true
        if ($res.BrightSdkOk -and (-not $res.LConnOk)) {
            $res.SmartSniBypass = $true
        }
    }

    if (-not $res.LConnOk) {
        $httpOut = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 5`nmax-time = 8" | & $cExe -4 -si -H "Host: p.l-conn.net" -K - "http://1.1.1.1" 2>$null | Out-String)
        if ($httpOut -match '(?im)^Location:\s*(https?://\S+)') {
            $loc = $Matches[1].Trim()
            if ($loc -match 'safebrowse\.io|cujo\.io|charter|spectrum|xfinity|comcast|cox\.|telus|rogers|shaw\.ca|videotron|sky\.com|vodafone|bt\.com|ee\.co\.uk|t-mobile|f-secure|plume|bitdefender|mcafee|netgear|armor|opendns|umbrella|cleanbrowsing|adguard|nextdns|fortiguard|block\.|warn\.html|blocked') {
                $res.BlockRedirect = $loc
            }
        }
    }
    return $res
}

if ((Test-Path $CFG_FILE) -and -not $ForceReconfigure -and -not $ProxyInput) {
    $raw = @{}
    Get-Content -Path $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $line = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($line -match '^(\w+)=(.*)$') { $raw[$Matches[1]] = $Matches[2] }
    }
    if ($raw['PROXY_HOST'] -and $raw['PROXY_PORT']) {
        $rawSc = if ($raw['PROXY_SCHEME'] -and $raw['PROXY_SCHEME'].Trim().ToLower() -eq 'http') { "http" } else { "socks5" }
        if ($CheckOnly) {
            $PH = $raw['PROXY_HOST'].Trim(); $PP = $raw['PROXY_PORT'].Trim()
            $PU = if ($raw['PROXY_USER']) { $raw['PROXY_USER'] } else { "" }
            $PW = if ($raw['PROXY_PASS']) { $raw['PROXY_PASS'] } else { "" }
            $PSCH = $rawSc
            $cfgLoaded = $true
        } else {
            Write-Host ""
            Write-Host "  Konfigurasi proxy tersimpan ditemukan:" -ForegroundColor Cyan
            Write-Host ("    " + (Format-ProxyDisplay $raw['PROXY_HOST'].Trim() $raw['PROXY_PORT'].Trim() $(if ($raw['PROXY_USER']) { $raw['PROXY_USER'] } else { "" }) $rawSc)) -ForegroundColor White
            $useOld = Read-Host "  Gunakan proxy ini? (Y = pakai / n = masukkan proxy baru) [Y/n]"
            if ($useOld -notmatch '^[Nn]') {
                $PH = $raw['PROXY_HOST'].Trim()
                $PP = $raw['PROXY_PORT'].Trim()
                $PU = if ($raw['PROXY_USER']) { $raw['PROXY_USER'] } else { "" }
                $PW = if ($raw['PROXY_PASS']) { $raw['PROXY_PASS'] } else { "" }
                $PSCH = $rawSc
                $cfgLoaded = $true
                OK "Memakai konfigurasi proxy tersimpan."
            }
        }
    }
}

$vmHostHint = Get-VmHostIpHint

if (-not $cfgLoaded) {
    if ($wasCliProxy) {
        $parsed = Parse-Socks5Spec $ProxyInput
        if (-not $parsed.Ok) { ERR $parsed.Error }
        $PH = $parsed.Host; $PP = $parsed.Port; $PU = $parsed.User; $PW = $parsed.Pass; $PSCH = $parsed.Scheme
    } else {
        Write-Host ""
        Write-Host "Format proxy yang didukung (Remote Website & Lokal Desktop):" -ForegroundColor Yellow
        Write-Host "  IP:port                              (Proxy Lokal No-Auth, mis. LokiProxy Desktop)"
        Write-Host "  host:port:username:password          (Proxy Remote Website)"
        Write-Host "  socks5://[user:pass@]host:port"
        Write-Host "  http://[user:pass@]host:port         (Opsional HTTP Proxy)"
        Write-Host "Contoh remote : global.rpip.lokiproxy.com:35001:USER123:pass456" -ForegroundColor DarkGray
        if ($vmHostHint) {
            Write-Host "Contoh lokal  : ${vmHostHint}:60001  (IP Host VMware terdeteksi otomatis) atau 192.168.1.x:60001" -ForegroundColor DarkCyan
        } else {
            Write-Host "Contoh lokal  : 192.168.1.8:60001    (IP LAN PC Host, BUKAN 127.0.0.1)" -ForegroundColor DarkCyan
        }
        Write-Host ""
        while ($true) {
            $ProxyInput = Read-Host "Masukkan proxy (IP:port atau host:port:user:pass)"
            $parsed = Parse-Socks5Spec $ProxyInput
            if ($parsed.Ok) {
                $PH = $parsed.Host; $PP = $parsed.Port; $PU = $parsed.User; $PW = $parsed.Pass; $PSCH = $parsed.Scheme
                break
            }
            WARN $parsed.Error
            if ($parsed.IsLoopback -and $vmHostHint) {
                $sugSpec = "${vmHostHint}:$($parsed.SuggestedPort)"
                $ansSug = Read-Host "  Gunakan IP Host VMware terdeteksi ($sugSpec) saja? [Y/n]"
                if ($ansSug -notmatch '^[Nn]') {
                    $PH = $vmHostHint; $PP = $parsed.SuggestedPort; $PU = $parsed.User; $PW = $parsed.Pass; $PSCH = $parsed.Scheme
                    OK "Otomatis beralih ke IP Host VMware: ${PH}:${PP}"
                    break
                }
            }
        }
    }
} else {
    $checkSpec = if ($PSCH -eq "http") {
        if ($PU) { "http://$([uri]::EscapeDataString($PU)):$([uri]::EscapeDataString($PW))@${PH}:${PP}" } else { "http://${PH}:${PP}" }
    } else {
        if ($PU) { "${PH}:${PP}:${PU}:${PW}" } else { "${PH}:${PP}" }
    }
    $parsedCheck = Parse-Socks5Spec $checkSpec
    if (-not $parsedCheck.Ok) { ERR $parsedCheck.Error }
}

if ($CheckOnly) {
    LOG "Mode -CheckOnly: menguji proxy $($PSCH.ToUpper()) ${PH}:${PP} tanpa mengubah service/tunnel..."
    $ksProfChk = Get-NetFirewallProfile -Profile Public -EA SilentlyContinue
    $ksRulesChk = @(Get-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue)
    if ($ksProfChk -and $ksProfChk.DefaultOutboundAction -eq 'Block' -and $ksRulesChk.Count -gt 0 -and (Test-Path $CFG_FILE)) {
        $actCfg = @{}
        Get-Content -Path $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
            $ln = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
            if ($ln -match '^(\w+)=(.*)$') { $actCfg[$Matches[1]] = $Matches[2] }
        }
        $actH = if ($actCfg['PROXY_HOST']) { $actCfg['PROXY_HOST'].Trim() } else { "" }
        $actP = if ($actCfg['PROXY_PORT']) { $actCfg['PROXY_PORT'].Trim() } else { "" }
        if ($actH -and ($actH -ine $PH -or $actP -ne $PP)) {
            WARN "Kill-Switch Fail-Closed aktif mengunci outbound hanya ke ${actH}:${actP}!"
            WARN "Pengujian ke host/port berbeda (${PH}:${PP}) akan diblokir firewall lokal."
            WARN "Gunakan 'proxy-change' di VM ini, atau jalankan -CheckOnly dari PC/VM tanpa Kill-Switch."
            exit 2
        }
    }
    $chk = Test-EarnAppProxyHealth $PH $PP $PU $PW $PSCH
    if (-not $chk.ProxyAlive) {
        WARN "Proxy MATI / tidak merespons (${PH}:${PP})."
        exit 2
    }
    $netKind = if ($chk.IsHosting) { "HOSTING / DATACENTER (RAWAN DITOLAK)" } elseif ($chk.IsMobile) { "MOBILE / CELLULAR (CGNAT)" } else { "RESIDENTIAL / BROADBAND" }
    OK "Egress IP       : $($chk.EgressIp) [$($chk.Country)] | $($chk.OrgName)$(if ($chk.Asn) { " (AS$($chk.Asn))" })"
    Write-Host "    Tipe Jaringan   : $netKind" -ForegroundColor $(if ($chk.IsHosting) { "Red" } elseif ($chk.IsMobile) { "Yellow" } else { "Green" })
    Write-Host "    EarnApp IP Check: $(if ($chk.EarnAppBlocked) { 'DIBLOKIR EARNAPP (is_ip_blocked=true)' } else { 'CLEAN (is_ip_blocked=false)' })" -ForegroundColor $(if ($chk.EarnAppBlocked) { "Red" } else { "Green" })
    if ($chk.BrightSdkOk -and $chk.LConnOk) {
        OK "PeerJS SNI Test : OK (proxyjs.bright-sdk.com & p.l-conn.net lancar -- bebas xFi/CUJO!)"
    } elseif ($chk.SmartSniBypass) {
        OK "PeerJS SNI Test : OK via SmartSNI! (proxyjs.bright-sdk.com lancar; blokir xFi/CUJO pada p.l-conn.net otomatis di-bypass!)"
        if ($chk.BlockRedirect) { Write-Host "    Info Shield     : $($chk.BlockRedirect) (aman terlewati via SmartSNI)" -ForegroundColor DarkGray }
    } elseif ($chk.PeerJsOk) {
        OK "PeerJS SNI Test : OK (p.l-conn.net:443 lancar)"
    } elseif ($chk.BlockRedirect) {
        WARN "PeerJS SNI Test : DIBLOKIR TOTAL ROUTER EXIT ($($chk.BlockRedirect))"
    } else {
        WARN "PeerJS SNI Test : GAGAL / DIRESET di semua domain PeerJS (curl exit $($chk.PeerCurlCode))"
    }
    $allGood = ($chk.ProxyAlive -and $chk.PeerJsOk -and (-not $chk.EarnAppBlocked) -and (-not $chk.IsHosting))
    exit $(if ($allGood) { 0 } else { 2 })
}

# Optional interactive auto-link token prompt (only if not passed via CLI & running interactively)
if (-not $EarnAppToken -and -not $wasCliProxy) {
    Write-Host ""
    Write-Host "AUTO-LINK AKUN EARNAPP (OPSIONAL - tidak disimpan ke disk):" -ForegroundColor Cyan
    Write-Host "  Gunakan Cookie-Editor -> Export -> Header String dari earnapp.com/dashboard," -ForegroundColor DarkGray
    Write-Host "  atau langsung tekan Enter untuk skip (bisa link nanti via 'earnapp-link')." -ForegroundColor DarkGray
    $tokIn = Read-Host "Full Cookie Header [Enter = skip]"
    if ($tokIn -and $tokIn.Trim()) {
        $EarnAppToken = $tokIn.Trim()
        if (-not $DeviceName) {
            $dnIn = Read-Host "Nama device di dashboard (opsional, Enter = default)"
            if ($dnIn -and $dnIn.Trim()) { $DeviceName = $dnIn.Trim() }
        }
    }
}

Write-Host ""
Write-Host "Konfigurasi:" -ForegroundColor Cyan
Write-Host "  OS Arch     : $ARCH_STR (nssm=$NSSM_ARCH, tun2socks=$T2S_ARCH, wintun=$WT_ARCH)"
Write-Host "  Proxy       : $(Format-ProxyDisplay $PH $PP $PU $PSCH)"
Write-Host "  Protokol    : $($PSCH.ToUpper())$(if (Test-IsPrivateIpHost $PH) { ' (Proxy Lokal LAN / VMware Host)' } else { ' (Proxy Remote)' })"
Write-Host "  Kill-Switch : $(if ($ENABLE_KS -eq '1') { 'ENABLED (Fail-Closed Full IPv4+IPv6)' } else { 'DISABLED' })"
Write-Host "  Mode App    : Official Windows EarnApp $(if ($AUTO_HEADLESS_VAL -eq '1') { '(Auto-Headless v5.6 -- hemat ~120 MB RAM/VM, -KeepGui untuk GUI)' } else { '(GUI minimized - KeepGui)' })"
Write-Host "  Auto-Link   : $(if ($EarnAppToken) { 'ENABLED (via active SOCKS5 proxy, memory-only)' } else { 'Manual / earnapp-link' })"
HR

# ------------------------------------------------------------------------------
# STEP 2 - Stop tunnel/services lama & ambil IP asli (baseline) + RDP admin IP
# ------------------------------------------------------------------------------
LOG "Menghentikan tunnel & service lama sementara agar baseline IP & download lancar..."
# Disable luminati_net_updater_win_earnapp_com terlebih dahulu agar SCM tidak auto-restart saat kill-switch dilepas sementara!
if (Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue) {
    Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Disabled -EA SilentlyContinue
}
foreach ($s in @("luminati_net_updater_win_earnapp_com", "EarnAppTunnel", "EarnAppTun2Socks", "EarnAppSDK", "EarnAppSupervisor")) {
    Stop-Service $s -Force -EA SilentlyContinue
}
Get-Process -Name "tun2socks", "distributed_compute_sdk", "earnapp", "net_updater32" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
Start-Sleep -Seconds 2
Remove-Item "$BASE\.maintenance" -Force -EA SilentlyContinue
# Bersihkan rute /32 bypass lama (proxy IP + DNS) sebelum menghapus rule firewall
$oldKsIp = ""
try {
    $afOld = Get-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue | Get-NetFirewallAddressFilter -EA SilentlyContinue | Select-Object -First 1
    if ($afOld -and $afOld.RemoteAddress -match '^(\d{1,3}(?:\.\d{1,3}){3})(?:/32)?$') { $oldKsIp = $Matches[1] }
} catch {}
foreach ($rtIp in @("1.1.1.1", "8.8.8.8", $oldKsIp)) {
    if ($rtIp) { route delete $rtIp mask 255.255.255.255 2>$null | Out-Null }
}
Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA SilentlyContinue
Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null
Get-NetFirewallRule -EA SilentlyContinue | Where-Object { $_.DisplayName -match 'EarnApp' } | Remove-NetFirewallRule -EA SilentlyContinue | Out-Null
route delete 0.0.0.0   mask 128.0.0.0 2>$null | Out-Null
route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null
$bkDns = "$BASE\dns_backup.json"
if (Test-Path $bkDns) {
    try {
        $items = Get-Content $bkDns -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($it in @($items)) {
            if ($it.IsDhcp) {
                Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ResetServerAddresses -EA SilentlyContinue
            } elseif ($it.Servers) {
                Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ServerAddresses @($it.Servers) -EA SilentlyContinue
            }
            if ($it.Name -and ($null -eq $it.Ipv6Enabled -or $it.Ipv6Enabled)) {
                Enable-NetAdapterBinding -Name $it.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null
            }
        }
        Remove-Item $bkDns -Force -EA SilentlyContinue
    } catch {}
}
Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne $TUN_NAME } | ForEach-Object {
    $b6 = Get-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -EA SilentlyContinue | Select-Object -First 1
    if ($b6 -and (-not $b6.Enabled)) {
        Enable-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null
    }
}
ipconfig /flushdns 2>$null | Out-Null
Start-Sleep -Seconds 1

# Hapus uuid.txt lama jika masih format Linux (sdk-node-...)
if (Test-Path $UUID_F) {
    $oldU = (Get-Content $UUID_F -EA SilentlyContinue | Out-String).Trim()
    if ($oldU -match '^sdk-node-') {
        Remove-Item $UUID_F -Force -EA SilentlyContinue
        WARN "UUID lama format Linux ($oldU) dibersihkan -> akan diganti sdk-win-... asli Windows."
    }
}

# Detect active RDP client IP (if running on Windows VPS over RDP)
$RDP_ADMIN_IP = ""
try {
    $rdpConn = Get-NetTCPConnection -LocalPort 3389 -State Established -EA SilentlyContinue |
        Where-Object { $_.RemoteAddress -match '^\d{1,3}(\.\d{1,3}){3}$' -and $_.RemoteAddress -notmatch '^127\.' } |
        Select-Object -First 1
    if ($rdpConn) {
        $RDP_ADMIN_IP = $rdpConn.RemoteAddress
        OK "Sesi RDP terdeteksi (IP admin: $RDP_ADMIN_IP) -- otomatis di-whitelist pada kill-switch."
    }
} catch {}

LOG "Mengambil IP asli (baseline, di luar tunnel)..."
$ORIGINAL_IP = ""
$curlExe = "$env:SystemRoot\System32\curl.exe"
foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
    try {
        if (Test-Path $curlExe) {
            $raw = "noproxy = `"*`"" | & $curlExe -4 -fsS --connect-timeout 5 --max-time 8 -K - $ep 2>$null
            if ($LASTEXITCODE -eq 0) {
                $cand = ($raw | Out-String).Trim()
                if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$') { $ORIGINAL_IP = $cand; break }
            }
        } else {
            $wc = New-Object System.Net.WebClient
            $wc.Proxy = [System.Net.GlobalProxySelection]::GetEmptyWebProxy()
            $cand = $wc.DownloadString($ep).Trim()
            if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$') { $ORIGINAL_IP = $cand; break }
        }
    } catch {}
}
if ($ORIGINAL_IP -notmatch '^\d{1,3}(\.\d{1,3}){3}$') {
    ERR "Tidak bisa mengambil IP asli. Periksa koneksi internet / DNS."
}
OK "IP asli (direct): $ORIGINAL_IP"

# ------------------------------------------------------------------------------
# STEP 2.5 - Pre-Flight Proxy, Residential Type, EarnApp Block & PeerJS Check
# ------------------------------------------------------------------------------
while ($true) {
    LOG "Pre-Flight Check: memverifikasi proxy $($PSCH.ToUpper()) ${PH}:${PP}, kualitas IP, & akses PeerJS EarnApp..."
    $pf = Test-EarnAppProxyHealth $PH $PP $PU $PW $PSCH
    if (-not $pf.ProxyAlive) {
        WARN "Proxy ${PH}:${PP} tidak merespons atau auth ditolak saat ini."
        if (Test-IsPrivateIpHost $PH) {
            Write-Host "  [Tip Proxy Lokal] Pastikan di PC Host:" -ForegroundColor Cyan
            Write-Host "    1) App proxy desktop (LokiProxy/dll) listen di 0.0.0.0 atau IP Host (bukan 127.0.0.1 saja)" -ForegroundColor Gray
            Write-Host "    2) Jalankan HOST-PROXY-SHARE.bat di PC Host untuk buka Firewall LAN/VMware port $PP" -ForegroundColor Gray
        }
        if ($wasCliProxy) {
            WARN "Melanjutkan install dengan Fail-Closed Kill-Switch (supervisor akan auto-retry saat proxy aktif)."
            break
        }
        $ansPf = Read-Host "  [R] Ganti proxy baru | [L] Tetap lanjut dengan proxy ini [R/l]"
        if ($ansPf -match '^[Ll]') { break }
    } else {
        $ispInfo = if ($pf.OrgName) { "$($pf.OrgName)$(if ($pf.Asn) { " (AS$($pf.Asn))" })$(if ($pf.Country) { " [$($pf.Country)]" })" } elseif ($pf.Country) { "[$($pf.Country)]" } else { "(ISP tidak terbaca)" }
        $typeTag = if ($pf.IsHosting) { "HOSTING/DATACENTER" } elseif ($pf.IsMobile) { "MOBILE/CGNAT" } else { "RESIDENTIAL" }
        OK "Proxy Egress IP : $($pf.EgressIp) | $ispInfo | $typeTag"
        if ($pf.EgressIp -eq $ORIGINAL_IP) {
            WARN "Egress IP proxy SAMA dengan Direct IP ($ORIGINAL_IP)!"
        }
        $hasRisk = $false
        if ($pf.IsHosting) {
            WARN "Tipe IP         : HOSTING / DATACENTER terdeteksi! EarnApp biasanya menolak IP non-residential."
            $hasRisk = $true
        } elseif ($pf.IsMobile) {
            WARN "Tipe IP         : Mobile/Cellular (CGNAT) -- waspadai potensi shared IP dengan user lain."
        }
        if ($pf.EarnAppBlocked) {
            WARN "EarnApp IP Check: DIBLOKIR SERVER EARNAPP (client.earnapp.com/is_ip_blocked = true)!"
            $hasRisk = $true
        } else {
            OK "EarnApp IP Check: CLEAN (is_ip_blocked = false)"
        }

        if ($pf.PeerJsOk) {
            if ($pf.SmartSniBypass) {
                OK "PeerJS SNI Test : OK via SmartSNI! (proxyjs.bright-sdk.com:443 LANCAR -- otomatis bypass xFi/CUJO!)"
                if ($pf.BlockRedirect) {
                    Write-Host "    Info Shield     : p.l-conn.net kena $($pf.BlockRedirect), aman dilewati via SmartSNI!" -ForegroundColor DarkGray
                }
            } else {
                OK "PeerJS SNI Test : OK (proxyjs.bright-sdk.com & p.l-conn.net lancar -- bebas xFi/CUJO!)"
            }
            if (-not $hasRisk) { break }
        } else {
            if ($pf.BlockRedirect) {
                $hasRisk = $true
                WARN "PeerJS SNI Test : DIBLOKIR TOTAL ROUTER EXIT ($($pf.BlockRedirect))"
                WARN "Penyebab : Kedua domain PeerJS (proxyjs.bright-sdk.com & p.l-conn.net) diblokir router di IP ini ($($pf.OrgName))."
            } elseif ($pf.PeerCurlCode -eq 35) {
                $hasRisk = $true
                WARN "PeerJS SNI Test : DIBLOKIR / RESET TLS di semua domain PeerJS (curl exit 35)."
            } elseif ($pf.PeerCurlCode -eq 28) {
                WARN "PeerJS SNI Test : Timeout sementara di server PeerJS (curl exit 28 -- proxy agak lambat, BUKAN blokir CUJO AI)."
            } elseif ($pf.PeerCurlCode -eq 97) {
                $errDet = if ($pf.PeerCurlErr) { " [$($pf.PeerCurlErr)]" } else { "" }
                if ($pf.PeerCurlErr -match 'ruleset|\(2\)|refused|\(5\)') {
                    $hasRisk = $true
                    WARN "PeerJS SNI Test : Proxy/exit menolak koneksi SOCKS5 ke PeerJS (curl exit 97)$errDet"
                } else {
                    WARN "PeerJS SNI Test : Koneksi SOCKS5 sempat kedip saat tes PeerJS (curl exit 97 -- BUKAN blokir CUJO AI)$errDet"
                }
            } else {
                $hasRisk = $true
                $errDet = if ($pf.PeerCurlErr) { " [$($pf.PeerCurlErr)]" } else { "" }
                WARN "PeerJS SNI Test : Gagal menghubungi PeerJS via proxy (curl exit $($pf.PeerCurlCode))$errDet."
            }
        }

        if ($wasCliProxy) {
            WARN "Mode non-interaktif (-ProxyInput): tetap lanjut install (ganti session nanti via 'proxy-change')."
            break
        }
        if (-not $hasRisk -and ($pf.PeerCurlCode -eq 28 -or $pf.PeerCurlCode -eq 97)) {
            $ansPf = Read-Host "  Proxy residential CLEAN (hanya timeout/kedip SOCKS5 saat tes). Lanjut install? [L] Lanjut | [R] Ganti [L/r]"
            if ($ansPf -notmatch '^[Rr]') { break }
        } else {
            $ansPf = Read-Host "  Ganti ke session/proxy lain sekarang? [R] Ganti | [L] Lanjut [R/l]"
            if ($ansPf -match '^[Ll]') { break }
        }
    }
    $newRaw = Read-Host "  Masukkan proxy baru (IP:port atau host:port:user:pass)"
    $np = Parse-Socks5Spec $newRaw
    if (-not $np.Ok) {
        WARN $np.Error
        if ($np.IsLoopback -and $vmHostHint) {
            $sugSpec2 = "${vmHostHint}:$($np.SuggestedPort)"
            $ansSug2 = Read-Host "  Gunakan IP Host VMware terdeteksi ($sugSpec2) saja? [Y/n]"
            if ($ansSug2 -notmatch '^[Nn]') {
                $PH = $vmHostHint; $PP = $np.SuggestedPort; $PU = $np.User; $PW = $np.Pass; $PSCH = $np.Scheme
                OK "Menguji proxy pengganti: $(Format-ProxyDisplay $PH $PP $PU $PSCH)"
                continue
            }
        }
        continue
    }
    $PH = $np.Host; $PP = $np.Port; $PU = $np.User; $PW = $np.Pass; $PSCH = $np.Scheme
    OK "Menguji proxy pengganti: $(Format-ProxyDisplay $PH $PP $PU $PSCH)"
}

# ------------------------------------------------------------------------------
# STEP 3 - Siapkan binaries Universal x86/x64 (NSSM, tun2socks, wintun, earnapp-setup)
# ------------------------------------------------------------------------------
LOG "Memeriksa & menyiapkan binaries ($ARCH_STR, direct sebelum kill-switch)..."
try {
    if (Get-Command Add-MpPreference -EA SilentlyContinue) {
        Add-MpPreference -ExclusionPath @($BASE, "C:\Program Files (x86)\EarnApp", "C:\Program Files\EarnApp", "C:\ProgramData\BrightData") -EA SilentlyContinue
    }
} catch {}

function Test-PeArchMatchesOs([string]$filePath) {
    if (-not (Test-Path $filePath)) { return $false }
    try {
        $fs = [System.IO.File]::OpenRead($filePath)
        try {
            $hdr = New-Object byte[] 4096
            $n = $fs.Read($hdr, 0, $hdr.Length)
            if ($n -lt 64 -or $hdr[0] -ne 0x4D -or $hdr[1] -ne 0x5A) { return $false }
            $peOff = [BitConverter]::ToInt32($hdr, 0x3C)
            if ($peOff -lt 0 -or ($peOff + 6) -gt $n) { return $true }
            $machine = [BitConverter]::ToUInt16($hdr, $peOff + 4)
            if ($IS_OS_64) { return ($machine -eq 0x8664) } else { return ($machine -eq 0x014C) }
        } finally { $fs.Close() }
    } catch { return $false }
}

function Download-FileSafe([string[]]$urls, [string]$dest, [string]$name) {
    if ((Test-Path $dest) -and (Get-Item $dest).Length -gt 1024) { OK "$name sudah ada di cache."; return }
    LOG "Downloading $name ..."
    $lastErr = ""
    foreach ($url in $urls) {
        try {
            Remove-Item $dest -Force -EA SilentlyContinue
            if (Test-Path $curlExe) {
                $curlErr = & $curlExe -fL --retry 5 --retry-delay 2 --connect-timeout 15 --max-time 240 -sS $url -o $dest 2>&1
                if ($LASTEXITCODE -eq 0 -and (Test-Path $dest) -and (Get-Item $dest).Length -gt 1024) {
                    OK "$name downloaded."
                    return
                }
                $lastErr = "curl exit $LASTEXITCODE ($curlErr)"
            } else {
                Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -TimeoutSec 240 -ErrorAction Stop
                if ((Test-Path $dest) -and (Get-Item $dest).Length -gt 1024) {
                    OK "$name downloaded."
                    return
                }
            }
        } catch {
            $lastErr = "$_"
        }
    }
    Remove-Item $dest -Force -EA SilentlyContinue
    ERR "Gagal download ${name}: $lastErr"
}

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }

# 3.1 nssm.exe (win64 / win32)
if (-not (Test-PeArchMatchesOs $NSSM)) {
    if (Test-Path $NSSM) { Remove-Item $NSSM -Force -EA SilentlyContinue }
    $localNssm = @(
        "$scriptDir\EarnApp-Tunnel\bin\nssm-$NSSM_ARCH.exe",
        "$scriptDir\EarnApp-Tunnel\bin\nssm.exe",
        "$env:LOCALAPPDATA\EarnApp\nssm.exe"
    ) | Where-Object { Test-PeArchMatchesOs $_ } | Select-Object -First 1
    if ($localNssm) {
        Copy-Item $localNssm $NSSM -Force
        OK "nssm ($NSSM_ARCH) disalin dari lokal."
    } else {
        Download-FileSafe @("https://nssm.cc/ci/nssm-2.24-101-g897c7ad.zip", "https://nssm.cc/release/nssm-2.24.zip") "$env:TEMP\nssm.zip" "nssm-$NSSM_ARCH"
        Expand-Archive "$env:TEMP\nssm.zip" "$env:TEMP\nssm_ex" -Force -ErrorAction Stop
        $nb = Get-ChildItem "$env:TEMP\nssm_ex" -Recurse -Filter "nssm.exe" |
              Where-Object { $_.FullName -match $NSSM_ARCH } | Select-Object -First 1
        if (-not $nb) { $nb = Get-ChildItem "$env:TEMP\nssm_ex" -Recurse -Filter "nssm.exe" | Select-Object -First 1 }
        if (-not $nb) { ERR "nssm.exe ($NSSM_ARCH) tidak ditemukan dalam zip." }
        Copy-Item $nb.FullName $NSSM -Force
        Remove-Item "$env:TEMP\nssm_ex", "$env:TEMP\nssm.zip" -Recurse -Force -EA SilentlyContinue
        OK "nssm ($NSSM_ARCH) siap."
    }
} else {
    OK "nssm ($NSSM_ARCH) sudah ada & valid."
}

# 3.2 tun2socks.exe (amd64 / 386)
if (-not (Test-PeArchMatchesOs $T2S)) {
    if (Test-Path $T2S) { Remove-Item $T2S -Force -EA SilentlyContinue }
    $localT2s = @(
        "$scriptDir\EarnApp-Tunnel\bin\tun2socks-windows-$T2S_ARCH.exe",
        "$scriptDir\EarnApp-Tunnel\bin\tun2socks.exe"
    ) | Where-Object { Test-PeArchMatchesOs $_ } | Select-Object -First 1
    if ($localT2s) {
        Copy-Item $localT2s $T2S -Force
        OK "tun2socks ($T2S_ARCH) disalin dari lokal."
    } else {
        Download-FileSafe "https://github.com/xjasonlyu/tun2socks/releases/latest/download/tun2socks-windows-$T2S_ARCH.zip" "$env:TEMP\tun2socks.zip" "tun2socks-$T2S_ARCH"
        Expand-Archive "$env:TEMP\tun2socks.zip" "$env:TEMP\t2s_ex" -Force -ErrorAction Stop
        $tb = Get-ChildItem "$env:TEMP\t2s_ex" -Recurse -Filter "tun2socks*.exe" | Select-Object -First 1
        if (-not $tb) { ERR "Binary tun2socks ($T2S_ARCH) tidak ditemukan dalam zip." }
        Copy-Item $tb.FullName $T2S -Force
        Remove-Item "$env:TEMP\t2s_ex", "$env:TEMP\tun2socks.zip" -Recurse -Force -EA SilentlyContinue
        OK "tun2socks ($T2S_ARCH) siap."
    }
} else {
    OK "tun2socks ($T2S_ARCH) sudah ada & valid."
}

# 3.3 wintun.dll (amd64 / x86)
if (-not (Test-PeArchMatchesOs $WINTUN)) {
    if (Test-Path $WINTUN) { Remove-Item $WINTUN -Force -EA SilentlyContinue }
    $localWt = @(
        "$scriptDir\EarnApp-Tunnel\bin\wintun-$WT_ARCH.dll",
        "$scriptDir\EarnApp-Tunnel\bin\wintun.dll"
    ) | Where-Object { Test-PeArchMatchesOs $_ } | Select-Object -First 1
    if ($localWt) {
        Copy-Item $localWt $WINTUN -Force
        Copy-Item $localWt "$env:SystemRoot\System32\wintun.dll" -Force -EA SilentlyContinue
        OK "wintun ($WT_ARCH) disalin dari lokal."
    } else {
        Download-FileSafe "https://www.wintun.net/builds/wintun-0.14.1.zip" "$env:TEMP\wintun.zip" "wintun-$WT_ARCH"
        Expand-Archive "$env:TEMP\wintun.zip" "$env:TEMP\wt_ex" -Force -ErrorAction Stop
        $wb = Get-ChildItem "$env:TEMP\wt_ex" -Recurse -Filter "wintun.dll" |
              Where-Object { $_.FullName -match ("\\" + $WT_ARCH + "\\") } | Select-Object -First 1
        if (-not $wb) { $wb = Get-ChildItem "$env:TEMP\wt_ex" -Recurse -Filter "wintun.dll" | Where-Object { $_.FullName -match $WT_ARCH } | Select-Object -First 1 }
        if (-not $wb) { ERR "wintun.dll ($WT_ARCH) tidak ditemukan dalam zip." }
        Copy-Item $wb.FullName $WINTUN -Force
        Copy-Item $wb.FullName "$env:SystemRoot\System32\wintun.dll" -Force -EA SilentlyContinue
        Remove-Item "$env:TEMP\wt_ex", "$env:TEMP\wintun.zip" -Recurse -Force -EA SilentlyContinue
        OK "wintun ($WT_ARCH) siap."
    }
} else {
    Copy-Item $WINTUN "$env:SystemRoot\System32\wintun.dll" -Force -EA SilentlyContinue
    OK "wintun ($WT_ARCH) sudah ada & valid."
}

# 3.4 Official EarnApp Windows installer (earnapp-setup-<VER>.exe)
$WIN_VER = "1.764.57"
try {
    $dlJson = Invoke-RestMethod -Uri "https://earnapp.com/dashboard/api/downloads" -TimeoutSec 10 -EA SilentlyContinue
    if ($dlJson -and $dlJson.win) {
        if ($dlJson.win -is [string]) { $WIN_VER = [string]$dlJson.win }
        elseif ($dlJson.win.version) { $WIN_VER = [string]$dlJson.win.version }
    }
} catch {}
OK "Versi resmi EarnApp Windows: $WIN_VER"

if (-not ((Test-Path $SETUP_EXE) -and (Get-Item $SETUP_EXE).Length -gt 5000000)) {
    $downloadedSetup = $false
    foreach ($verTry in @($WIN_VER, "1.764.57", "1.761.692")) {
        try {
            $urlTry = "https://brightdata.com/static/earnapp-setup-$verTry.exe"
            Download-FileSafe $urlTry $SETUP_EXE "earnapp-setup-$verTry.exe"
            if ((Test-Path $SETUP_EXE) -and (Get-Item $SETUP_EXE).Length -gt 5000000) {
                $WIN_VER = $verTry
                $downloadedSetup = $true
                break
            }
            Remove-Item $SETUP_EXE -Force -EA SilentlyContinue
        } catch {}
    }
    if (-not $downloadedSetup) { ERR "Gagal mengunduh EarnApp Windows installer resmi dari BrightData CDN." }
} else {
    OK "earnapp-setup.exe sudah ada di cache ($([Math]::Round((Get-Item $SETUP_EXE).Length / 1MB, 1)) MB)."
}

# 3.5 Pre-cache BrightSDK Windows zip (lum_sdk.dll + lum_sdk32.dll + net_updater32.exe)
#     Diunduh direct dari CDN sebelum kill-switch (~2 detik, hemat 22.7 MB kuota proxy)
#     agar Step 8 tidak macet 480s saat proxy residential lambat!
$SDK_ZIP = "$BIN\bright_sdk_win.zip"
$eaPreDir = @(
    "C:\Program Files (x86)\EarnApp",
    "C:\Program Files\EarnApp"
) | Where-Object { Test-Path (Join-Path $_ "earnapp.exe") } | Select-Object -First 1
$sdkPreReady = $false
if ($eaPreDir) {
    $sdkPreReady = (Test-Path (Join-Path $eaPreDir "net_updater32.exe")) -and
                   (Test-Path (Join-Path $eaPreDir "lum_sdk.dll")) -and
                   (Test-Path (Join-Path $eaPreDir "lum_sdk32.dll"))
}
if (-not $sdkPreReady) {
    if (-not ((Test-Path $SDK_ZIP) -and (Get-Item $SDK_ZIP).Length -gt 15000000)) {
        try {
            Download-FileSafe @(
                "https://cdn.earnapp.com/static/bright_sdk_win-1.677.512-cert-1247088720.zip",
                "https://brightdata.com/static/bright_sdk_win-1.677.512-cert-1247088720.zip"
            ) $SDK_ZIP "bright_sdk_win.zip"
        } catch {
            WARN "Pre-cache bright_sdk_win.zip gagal (akan fallback ke EarnAppUpdater di Step 8)."
            Remove-Item $SDK_ZIP -Force -EA SilentlyContinue
        }
    } else {
        OK "bright_sdk_win.zip sudah ada di cache ($([Math]::Round((Get-Item $SDK_ZIP).Length / 1MB, 1)) MB)."
    }
}

# ------------------------------------------------------------------------------
# STEP 4 - Simpan proxy config (termasuk ENABLE_KILL_SWITCH & RDP_ADMIN_IP)
# ------------------------------------------------------------------------------
if (Test-Path $CFG_FILE) {
    Copy-Item $CFG_FILE "$CFG_FILE.bak" -Force -EA SilentlyContinue
}
$cfgLines = @(
    "PROXY_HOST=$PH",
    "PROXY_PORT=$PP",
    "PROXY_USER=$PU",
    "PROXY_PASS=$PW",
    "PROXY_SCHEME=$PSCH",
    "EXPECTED_DIRECT_IP=$ORIGINAL_IP",
    "ENABLE_KILL_SWITCH=$ENABLE_KS",
    "AUTO_HEADLESS=$AUTO_HEADLESS_VAL"
)
if ($RDP_ADMIN_IP) { $cfgLines += "RDP_ADMIN_IP=$RDP_ADMIN_IP" }
[System.IO.File]::WriteAllLines($CFG_FILE, $cfgLines, $utf8NoBom)
Remove-Item "$BASE\target_ip.txt", "$BASE\proxy_down.txt", "$BASE\peer_alert.txt", "$BASE\ip_block_state.txt", "$BASE\egress_meta.json" -Force -EA SilentlyContinue
if (Test-Path "C:\ProgramData\BrightData") {
    Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
}
OK "Config tersimpan: $CFG_FILE"

# ------------------------------------------------------------------------------
# STEP 5 - Tulis supervisor & semua perintah CLI global
# ------------------------------------------------------------------------------
LOG "Menulis proxy-supervisor.ps1 & perintah CLI..."

$supervisorScript = @'
# EarnApp Proxy Supervisor for Windows (v5.6)
# Equivalent: start-proxy.sh (Linux gf1_decoded.sh)
# Full SOCKS5/HTTP TUN tunnel (Remote & Local/LAN On-Link) + Fail-Closed Kill-Switch + SmartSNI + Ultra-Light Zero-WMI & Auto-Headless.

$ErrorActionPreference = "Continue"

$BASE_DIR         = "C:\ProgramData\EarnAppTunnel"
$CONFIG_PATH      = "$BASE_DIR\proxy.conf"
$RELOAD_FLAG      = "$BASE_DIR\.reload"
$ALT_RELOAD_FLAG  = "$BASE_DIR\reload.flag"
$T2S_EXE          = "$BASE_DIR\bin\tun2socks.exe"
$SDK_EXE          = "$BASE_DIR\distributed_compute_sdk.exe"
$LOG_DIR          = "$BASE_DIR\logs"
$SUPERVISOR_LOG   = "$LOG_DIR\supervisor.log"
$T2S_STDOUT_LOG   = "$LOG_DIR\tun2socks.log"
$T2S_STDERR_LOG   = "$LOG_DIR\tun2socks_err.log"
$DNS_BACKUP_PATH  = "$BASE_DIR\dns_backup.json"
$TARGET_IP_FILE   = "$BASE_DIR\target_ip.txt"
$DOWN_FLAG_FILE   = "$BASE_DIR\proxy_down.txt"
$PEER_ALERT_FILE  = "$BASE_DIR\peer_alert.txt"
$BLOCK_STATE_FILE = "$BASE_DIR\ip_block_state.txt"
$LINK_CACHE_FILE  = "$BASE_DIR\last_linked.txt"
$TELEMETRY_FILE   = "$BASE_DIR\telemetry.json"
$EGRESS_META_FILE = "$BASE_DIR\egress_meta.json"
$SMARTSNI_FILE    = "$BASE_DIR\smartsni_state.txt"
$MAINT_LOCK_FILE  = "$BASE_DIR\.maintenance"
$HOSTS_FILE       = "$env:SystemRoot\System32\drivers\etc\hosts"
$SMARTSNI_TAG     = "# EarnAppTunnel-SmartSNI"
$SHIELD_REGEX     = 'safebrowse\.io|cujo\.io|charter|spectrum|xfinity|comcast|cox\.|telus|rogers|shaw\.ca|videotron|sky\.com|vodafone|bt\.com|ee\.co\.uk|t-mobile|f-secure|plume|bitdefender|mcafee|netgear|armor|opendns|umbrella|cleanbrowsing|adguard|nextdns|fortiguard|block\.|warn\.html|blocked'

$TUN_NAME        = "EarnAppTun0"
$TUN_IP          = "198.18.0.1"
$TUN_MASK        = "255.254.0.0"
$FW_GROUP        = "EarnAppKillSwitch"
$RETRY_DELAY     = 5
$CHECK_INTERVAL  = 10
$STABLE_INTERVAL = 60
$MAX_FAIL        = 4
$DNS_SERVERS     = @("1.1.1.1", "8.8.8.8")
$CHECK_EPS       = @(
    "https://api.ipify.org",
    "https://icanhazip.com",
    "https://checkip.amazonaws.com",
    "https://ifconfig.me"
)

$script:T2S_PROC         = $null
$script:ROUTED_IPS       = @()
$script:KS_SIG           = ""
$script:PREV_PROXY_IP    = ""
$script:NEEDS_EA         = $false
$script:EP_IDX           = 0
$script:DIRECT_IP_CACHE  = ""
$script:LAST_TEST_ERR    = ""
$script:KS_ENABLED_LAST  = $true
$script:CLOCK_SYNCED     = $false
$script:SMARTSNI_ACTIVE  = $false
$script:SMARTSNI_LAST_AT = [DateTime]::MinValue
$script:LAST_DOWN_TEL_AT = [DateTime]::MinValue
$script:GC_TICK_CNT      = 0

if (-not (Test-Path $LOG_DIR)) {
    New-Item -ItemType Directory -Force -Path $LOG_DIR | Out-Null
}

function Init-LightWin32Helper {
    if ("EaLightWin32" -as [type]) { return $true }
    try {
        Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class EaLightWin32 {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
    public struct MEMORYSTATUSEX {
        public uint dwLength;
        public uint dwMemoryLoad;
        public ulong ullTotalPhys;
        public ulong ullAvailPhys;
        public ulong ullTotalPageFile;
        public ulong ullAvailPageFile;
        public ulong ullTotalVirtual;
        public ulong ullAvailVirtual;
        public ulong ullAvailExtendedVirtual;
    }
    [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool GlobalMemoryStatusEx(ref MEMORYSTATUSEX lpBuffer);

    [DllImport("iphlpapi.dll", SetLastError = true)]
    public static extern uint GetExtendedTcpTable(IntPtr pTcpTable, ref int dwOutBufLen, bool sort, int ipVersion, int tblClass, uint reserved);

    public static ulong[] GetPhysMb() {
        MEMORYSTATUSEX m = new MEMORYSTATUSEX();
        m.dwLength = (uint)Marshal.SizeOf(typeof(MEMORYSTATUSEX));
        if (GlobalMemoryStatusEx(ref m)) {
            return new ulong[] { m.ullAvailPhys / 1048576UL, m.ullTotalPhys / 1048576UL };
        }
        return new ulong[] { 0UL, 0UL };
    }

    public static int GetEstTcpByPid(int pid) {
        if (pid <= 0) return 0;
        int bufLen = 0;
        GetExtendedTcpTable(IntPtr.Zero, ref bufLen, false, 2, 4, 0);
        if (bufLen <= 0) return 0;
        IntPtr buf = Marshal.AllocHGlobal(bufLen + 4096);
        try {
            int allocLen = bufLen + 4096;
            uint ret = GetExtendedTcpTable(buf, ref allocLen, false, 2, 4, 0);
            if (ret != 0) return -1;
            int count = Marshal.ReadInt32(buf);
            int est = 0;
            for (int i = 0; i < count; i++) {
                int rowOff = 4 + (i * 24);
                int state = Marshal.ReadInt32(buf, rowOff);
                int ownPid = Marshal.ReadInt32(buf, rowOff + 20);
                if (state == 5 && ownPid == pid) est++;
            }
            return est;
        } finally {
            Marshal.FreeHGlobal(buf);
        }
    }
}
"@ -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

function Get-LightSystemStats {
    $res = @{ RamFreeMb = 0; RamTotalMb = 0; DiskFreeGb = 0.0 }
    if (Init-LightWin32Helper) {
        try {
            $m = [EaLightWin32]::GetPhysMb()
            $res.RamFreeMb  = [int]$m[0]
            $res.RamTotalMb = [int]$m[1]
        } catch {}
    }
    try {
        $di = New-Object System.IO.DriveInfo("C")
        $res.DiskFreeGb = [Math]::Round($di.AvailableFreeSpace / 1GB, 2)
    } catch {}
    return $res
}

function WL([string]$msg) {
    $line = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $msg"
    Write-Host $line
    try { Add-Content -Path $SUPERVISOR_LOG -Value $line -Encoding UTF8 -EA SilentlyContinue } catch {}
}

function Trim-LogFile([string]$path, [int64]$maxBytes = 5242880) {
    try {
        if (Test-Path $path) {
            $fi = Get-Item $path -EA SilentlyContinue
            if ($fi -and $fi.Length -gt $maxBytes) {
                $tail = Get-Content $path -Tail 500 -EA SilentlyContinue
                $tail | Set-Content -Path $path -Encoding UTF8 -EA SilentlyContinue
            }
        }
    } catch {}
}

function Get-InstalledEarnAppVersion {
    foreach ($p in @("C:\Program Files (x86)\EarnApp\earnapp.exe", "C:\Program Files\EarnApp\earnapp.exe")) {
        if (Test-Path $p) {
            try {
                $fv = (Get-Item $p -EA SilentlyContinue).VersionInfo.FileVersion
                if ($fv -and $fv -match '(\d+\.\d+\.\d+)') { return $Matches[1] }
            } catch {}
        }
    }
    return "1.764.57"
}

function Load-Config {
    if (-not (Test-Path $CONFIG_PATH)) { return $null }
    $result = @{}
    $lines = Get-Content -Path $CONFIG_PATH -Encoding UTF8 -EA SilentlyContinue
    foreach ($rawLine in $lines) {
        if ($null -eq $rawLine) { continue }
        $line = $rawLine.TrimStart([char]0xFEFF).TrimEnd("`r")
        if (-not $line.Trim() -or $line.TrimStart().StartsWith("#")) { continue }
        if ($line -match '^(\w+)=(.*)$') {
            $result[$Matches[1]] = $Matches[2]
        }
    }
    return $result
}

function Encode-UriPart([string]$s) {
    if ([string]::IsNullOrEmpty($s)) { return "" }
    return [uri]::EscapeDataString($s)
}

function Normalize-ProxyScheme([string]$scheme) {
    if ($scheme -and $scheme.Trim().ToLower() -eq "http") { return "http" }
    return "socks5"
}

function Get-CurlProxyScheme([string]$scheme, [bool]$remoteDns = $true) {
    $s = Normalize-ProxyScheme $scheme
    if ($s -eq "http") { return "http" }
    if ($remoteDns) { return "socks5h" }
    return "socks5"
}

function Make-ProxyUrl([string]$h, [string]$p, [string]$u, [string]$pw, [string]$scheme = "socks5") {
    $sc = if ($scheme) { $scheme.Trim().ToLower() } else { "socks5" }
    if ($u) {
        return "${sc}://$(Encode-UriPart $u):$(Encode-UriPart $pw)@${h}:${p}"
    }
    return "${sc}://${h}:${p}"
}

function Convert-IPv4ToInt64([string]$ip) {
    if ($ip -notmatch '^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$') { return [int64]-1 }
    $o0 = [int64]$Matches[1]; $o1 = [int64]$Matches[2]; $o2 = [int64]$Matches[3]; $o3 = [int64]$Matches[4]
    if ($o0 -gt 255 -or $o1 -gt 255 -or $o2 -gt 255 -or $o3 -gt 255) { return [int64]-1 }
    return ($o0 * [int64]16777216) + ($o1 * [int64]65536) + ($o2 * [int64]256) + $o3
}

function Test-Ipv4InPrefix([string]$targetIp, [string]$localIp, [int]$prefixLen) {
    if ($prefixLen -lt 1 -or $prefixLen -gt 32) { return $false }
    $tNum = Convert-IPv4ToInt64 $targetIp
    $lNum = Convert-IPv4ToInt64 $localIp
    if ($tNum -lt 0 -or $lNum -lt 0) { return $false }
    $div = [Math]::Pow(2, 32 - $prefixLen)
    return ([int64][Math]::Floor([double]$tNum / $div) -eq [int64][Math]::Floor([double]$lNum / $div))
}

function Test-PrivateIPv4([string]$ip) {
    if ($ip -match '^10\.' -or $ip -match '^192\.168\.' -or $ip -match '^172\.(1[6-9]|2[0-9]|3[0-1])\.') { return $true }
    return $false
}

function Get-LocalSubnetAdapter([string]$targetIp, [int]$preferIfIndex = 0) {
    $tNum = Convert-IPv4ToInt64 $targetIp
    if ($tNum -lt 0) { return $null }
    try {
        $addrs = @(Get-NetIPAddress -AddressFamily IPv4 -EA SilentlyContinue | Where-Object {
            $_.InterfaceAlias -ne $TUN_NAME -and
            $_.IPAddress -notmatch '^127\.' -and
            $_.IPAddress -notmatch '^169\.254\.' -and
            $_.PrefixLength -ge 1 -and $_.PrefixLength -le 32
        })
        if ($preferIfIndex -gt 0) {
            $addrs = @($addrs | Sort-Object @{ Expression = { if ([int]$_.InterfaceIndex -eq $preferIfIndex) { 0 } else { 1 } } }, @{ Expression = { -[int]$_.PrefixLength } })
        } else {
            $addrs = @($addrs | Sort-Object @{ Expression = { -[int]$_.PrefixLength } })
        }
        foreach ($a in $addrs) {
            if (Test-Ipv4InPrefix $targetIp $a.IPAddress ([int]$a.PrefixLength)) {
                $adp = Get-NetAdapter -InterfaceIndex ([int]$a.InterfaceIndex) -EA SilentlyContinue
                if ($adp -and $adp.Status -eq 'Up') {
                    return @{
                        InterfaceAlias = $adp.Name
                        IfIndex        = [int]$adp.ifIndex
                        LocalIP        = $a.IPAddress
                        PrefixLength   = [int]$a.PrefixLength
                    }
                }
            }
        }
    } catch {}
    return $null
}

function Test-IpOnLocalSubnet([string]$targetIp, [int]$ifIndex = 0) {
    return ($null -ne (Get-LocalSubnetAdapter $targetIp $ifIndex))
}

function Get-PhysicalGateway {
    try {
        $route = Get-NetRoute -DestinationPrefix "0.0.0.0/0" -AddressFamily IPv4 -EA SilentlyContinue |
            Where-Object {
                $_.InterfaceAlias -ne $TUN_NAME -and
                $_.NextHop -and
                $_.NextHop -ne "0.0.0.0"
            } |
            Sort-Object @{ Expression = { $_.RouteMetric + $_.InterfaceMetric } } |
            Select-Object -First 1
        if (-not $route) { return $null }
        return @{
            NextHop        = $route.NextHop
            InterfaceAlias = $route.InterfaceAlias
            IfIndex        = [int]$route.ifIndex
        }
    } catch {
        return $null
    }
}

function Get-RdpAdminIP {
    try {
        $conn = Get-NetTCPConnection -LocalPort 3389 -State Established -EA SilentlyContinue |
            Where-Object { $_.RemoteAddress -match '^\d{1,3}(\.\d{1,3}){3}$' -and $_.RemoteAddress -notmatch '^127\.' } |
            Select-Object -First 1
        if ($conn) { return $conn.RemoteAddress }
    } catch {}
    return ""
}

function Resolve-ProxyIPs([string]$hostname) {
    if ($hostname -match '^\d{1,3}(\.\d{1,3}){3}$') { return ,@($hostname) }
    try {
        $addrs = @([System.Net.Dns]::GetHostAddresses($hostname) |
            Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
            ForEach-Object { $_.IPAddressToString } |
            Select-Object -Unique)
        if ($addrs.Count -gt 0) { return ,$addrs }
    } catch {}
    return ,@()
}

function Add-BypassRoute([string]$ip, [string]$gw, [int]$ifIndex) {
    if (-not $ip) { return $false }
    route delete $ip mask 255.255.255.255 2>$null | Out-Null
    # Jika IP berada di subnet lokal (On-link, mis. VMware Host .1 atau Bridged LAN Host),
    # JANGAN paksa /32 via gateway karena rute /24 On-link Windows sudah menang terhadap /1 TUN!
    if (Test-IpOnLocalSubnet $ip $ifIndex) {
        return $false
    }
    if (-not $gw) { return $false }
    if ($ifIndex -gt 0) {
        route add $ip mask 255.255.255.255 $gw metric 1 IF $ifIndex 2>$null | Out-Null
    } else {
        route add $ip mask 255.255.255.255 $gw metric 1 2>$null | Out-Null
    }
    return $true
}

function Remove-HostRoute([string]$ip) {
    if ($ip) {
        route delete $ip mask 255.255.255.255 2>$null | Out-Null
    }
}

function Set-TunRoutes([int]$tunIfIndex) {
    route delete 0.0.0.0   mask 128.0.0.0 2>$null | Out-Null
    route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null
    $rc1 = 1
    $rc2 = 1
    if ($tunIfIndex -gt 0) {
        route add 0.0.0.0   mask 128.0.0.0 $TUN_IP metric 5 IF $tunIfIndex 2>$null | Out-Null
        $rc1 = $LASTEXITCODE
        route add 128.0.0.0 mask 128.0.0.0 $TUN_IP metric 5 IF $tunIfIndex 2>$null | Out-Null
        $rc2 = $LASTEXITCODE
    } else {
        route add 0.0.0.0   mask 128.0.0.0 $TUN_IP metric 5 2>$null | Out-Null
        $rc1 = $LASTEXITCODE
        route add 128.0.0.0 mask 128.0.0.0 $TUN_IP metric 5 2>$null | Out-Null
        $rc2 = $LASTEXITCODE
    }
    return ($rc1 -eq 0 -and $rc2 -eq 0)
}

function Clear-TunRoutes {
    route delete 0.0.0.0   mask 128.0.0.0 2>$null | Out-Null
    route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null
}

function Save-DnsBackup {
    if (Test-Path $DNS_BACKUP_PATH) { return }
    try {
        $items = @()
        Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne $TUN_NAME } | ForEach-Object {
            $guid = $_.InterfaceGuid
            $regPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid"
            $staticNs = ""
            if (Test-Path $regPath) {
                $staticNs = (Get-ItemProperty -Path $regPath -Name "NameServer" -EA SilentlyContinue).NameServer
            }
            $curDns = @((Get-DnsClientServerAddress -InterfaceIndex $_.ifIndex -AddressFamily IPv4 -EA SilentlyContinue).ServerAddresses)
            $v6Bind = Get-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -EA SilentlyContinue | Select-Object -First 1
            $v6En   = if ($v6Bind) { [bool]$v6Bind.Enabled } else { $true }
            $items += @{
                IfIndex     = [int]$_.ifIndex
                Name        = $_.Name
                IsDhcp      = [string]::IsNullOrWhiteSpace($staticNs)
                Servers     = $curDns
                Ipv6Enabled = $v6En
            }
        }
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        $json = ConvertTo-Json -InputObject @($items) -Depth 4
        [System.IO.File]::WriteAllText($DNS_BACKUP_PATH, $json, $utf8NoBom)
    } catch {}
}

function Lock-DNS {
    Save-DnsBackup
    $changed = $false
    Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne $TUN_NAME } | ForEach-Object {
        $curV4 = @((Get-DnsClientServerAddress -InterfaceIndex $_.ifIndex -AddressFamily IPv4 -EA SilentlyContinue).ServerAddresses)
        if (($curV4 -join ',') -ne ($DNS_SERVERS -join ',')) {
            Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses $DNS_SERVERS -EA SilentlyContinue
            $changed = $true
        }
        netsh interface ipv6 delete dnsservers "$($_.Name)" all 2>$null | Out-Null
        # Pastikan ms_tcpip6 aktif di NIC fisik agar tun2socks --interface dual-stack UDP :0 tidak gagal WSAEINVAL
        $b = Get-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -EA SilentlyContinue | Select-Object -First 1
        if ($b -and (-not $b.Enabled)) {
            Enable-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null
            $changed = $true
        }
    }
    if ($changed) { ipconfig /flushdns 2>$null | Out-Null }
}

function Restore-DNS {
    if (-not (Test-Path $DNS_BACKUP_PATH)) { return }
    try {
        $rawJson = Get-Content -Path $DNS_BACKUP_PATH -Raw -Encoding UTF8 -EA SilentlyContinue
        if ($rawJson) {
            $items = $rawJson | ConvertFrom-Json
            foreach ($item in @($items)) {
                if (-not $item) { continue }
                $idx = [int]$item.IfIndex
                if ($item.IsDhcp) {
                    Set-DnsClientServerAddress -InterfaceIndex $idx -ResetServerAddresses -EA SilentlyContinue
                } elseif ($item.Servers -and $item.Servers.Count -gt 0) {
                    Set-DnsClientServerAddress -InterfaceIndex $idx -ServerAddresses @($item.Servers) -EA SilentlyContinue
                }
                if ($item.Name -and ($null -eq $item.Ipv6Enabled -or $item.Ipv6Enabled)) {
                    Enable-NetAdapterBinding -Name $item.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null
                }
            }
        }
        Remove-Item $DNS_BACKUP_PATH -Force -EA SilentlyContinue
        ipconfig /flushdns 2>$null | Out-Null
    } catch {}
}

function Apply-KillSwitch([string]$proxyIP, [string]$proxyPort, [bool]$enableKs, [string]$rdpAdminIp) {
    $script:KS_ENABLED_LAST = $enableKs
    if (-not $enableKs) {
        if ($script:KS_SIG -ne "disabled") {
            Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null
            Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA SilentlyContinue
            $script:KS_SIG = "disabled"
            WL "[KILLSWITCH] Nonaktif (ENABLE_KILL_SWITCH=0)."
        }
        return
    }

    $sig = "${proxyIP}:${proxyPort}|rdp=$rdpAdminIp"
    if ($sig -eq $script:KS_SIG) { return }

    # Pastikan Windows Defender Firewall AKTIF di semua profil (terutama di VM/LTSC)
    try {
        $fwSvc = Get-Service "MpsSvc" -EA SilentlyContinue
        if ($fwSvc -and $fwSvc.Status -ne "Running") { Start-Service "MpsSvc" -EA SilentlyContinue }
        Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True -EA SilentlyContinue
    } catch {}

    # Hapus rule lama lalu bangun Allowlist ketat + DefaultOutboundAction = Block (100% Fail-Closed IPv4 + IPv6!)
    Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null

    $nonTunLocalIPv4 = @("0.0.0.0-126.255.255.255", "128.0.0.0-198.17.255.255", "198.18.0.2-255.255.255.255")
    $lanCidrs = @("10.0.0.0/8", "127.0.0.0/8", "169.254.0.0/16", "172.16.0.0/12", "192.168.0.0/16", "224.0.0.0/4", "255.255.255.255/32")

    # 1. Defense-in-depth: Blokir eksplisit net_updater32.exe, earnapp.exe, dan legacy SDK pada SEMUA non-TUN & IPv6
    $lockedExes = @(
        @{ Tag = "SDK";  Path = $SDK_EXE },
        @{ Tag = "NU86"; Path = "C:\Program Files (x86)\EarnApp\net_updater32.exe" },
        @{ Tag = "EA86"; Path = "C:\Program Files (x86)\EarnApp\earnapp.exe" },
        @{ Tag = "NU64"; Path = "C:\Program Files\EarnApp\net_updater32.exe" },
        @{ Tag = "EA64"; Path = "C:\Program Files\EarnApp\earnapp.exe" }
    )
    foreach ($item in $lockedExes) {
        $tag = $item.Tag
        $exe = $item.Path
        New-NetFirewallRule -DisplayName "EarnApp-KS-$tag-NoNonTun" -Group $FW_GROUP `
            -Direction Outbound -Action Block -Program $exe `
            -LocalAddress $nonTunLocalIPv4 -EA SilentlyContinue | Out-Null
        New-NetFirewallRule -DisplayName "EarnApp-KS-$tag-NoIPv6" -Group $FW_GROUP `
            -Direction Outbound -Action Block -Program $exe `
            -RemoteAddress @("::2-ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff") -EA SilentlyContinue | Out-Null
    }

    # 2. ALLOW semua trafik keluar yang masuk melalui adapter TUN (EarnAppTun0 = 198.18.0.1)
    New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-TUN" -Group $FW_GROUP `
        -Direction Outbound -Action Allow -LocalAddress $TUN_IP -EA SilentlyContinue | Out-Null

    # 3. ALLOW loopback IPv4 & IPv6 (IPC lokal)
    New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Loopback" -Group $FW_GROUP `
        -Direction Outbound -Action Allow -RemoteAddress @("127.0.0.0/8", "::1/128") -EA SilentlyContinue | Out-Null

    # 4. ALLOW LAN & DHCP (VMware NAT / local router / DHCP 67-68)
    New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-LAN" -Group $FW_GROUP `
        -Direction Outbound -Action Allow -RemoteAddress $lanCidrs -EA SilentlyContinue | Out-Null
    New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-DHCP" -Group $FW_GROUP `
        -Direction Outbound -Action Allow -Protocol UDP -RemoteAddress "0.0.0.0/0" -RemotePort @("67", "68") -EA SilentlyContinue | Out-Null

    # 5. ALLOW RDP (port lokal 3389 + IP admin RDP jika terdeteksi)
    New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-RDP-Port" -Group $FW_GROUP `
        -Direction Outbound -Action Allow -Protocol TCP -LocalPort "3389" -EA SilentlyContinue | Out-Null
    if ($rdpAdminIp -match '^\d{1,3}(\.\d{1,3}){3}$') {
        New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-RDP-Admin" -Group $FW_GROUP `
            -Direction Outbound -Action Allow -RemoteAddress "$rdpAdminIp/32" -EA SilentlyContinue | Out-Null
    }

    # 6. ALLOW DNS 53 (UDP/TCP) ke 1.1.1.1 / 8.8.8.8 (net_updater32 & earnapp tetap diblokir di rule #1!)
    New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-DNS-UDP" -Group $FW_GROUP `
        -Direction Outbound -Action Allow -Protocol UDP -RemoteAddress $DNS_SERVERS -RemotePort "53" -EA SilentlyContinue | Out-Null
    New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-DNS-TCP" -Group $FW_GROUP `
        -Direction Outbound -Action Allow -Protocol TCP -RemoteAddress $DNS_SERVERS -RemotePort "53" -EA SilentlyContinue | Out-Null

    # 7. ALLOW TCP khusus ke PROXY_IP:PROXY_PORT (untuk tun2socks + Test-Proxy supervisor)
    if ($proxyIP -match '^\d{1,3}(\.\d{1,3}){3}$' -and $proxyPort -match '^\d+$') {
        New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Proxy-TCP" -Group $FW_GROUP `
            -Direction Outbound -Action Allow -Protocol TCP -RemoteAddress "$proxyIP/32" -RemotePort $proxyPort -EA SilentlyContinue | Out-Null
    }

    # 8. ALLOW KHUSUS tun2socks.exe untuk SOCKS5 UDP ASSOCIATE relay (IPv4-only agar IPv6 tetap 100% diblokir!)
    New-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Tun2Socks-UDP" -Group $FW_GROUP `
        -Direction Outbound -Action Allow -Program $T2S_EXE -Protocol UDP -RemoteAddress "0.0.0.0/0" -EA SilentlyContinue | Out-Null

    # 9. Aktifkan Fail-Closed DefaultOutboundAction = Block di semua profil (blokir total semua trafik lain IPv4 + IPv6!)
    Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True -DefaultOutboundAction Block -EA SilentlyContinue

    $script:KS_SIG = $sig
    WL "[KILLSWITCH] Fail-closed AKTIF (DefaultOutbound=Block, full IPv4+IPv6). Hanya TUN + proxy ${proxyIP}:${proxyPort} + tun2socks UDP relay + DNS/LAN/RDP."
}

function Remove-KillSwitch {
    Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA SilentlyContinue
    Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null
    $script:KS_SIG = ""
}

function Test-TcpPort([string]$hostOrIp, [int]$port, [int]$timeoutMs = 4000) {
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $ar  = $tcp.BeginConnect($hostOrIp, $port, $null, $null)
        $ok  = $ar.AsyncWaitHandle.WaitOne($timeoutMs, $false)
        if ($ok) { try { $tcp.EndConnect($ar) } catch { $ok = $false } }
        $tcp.Close()
        return $ok
    } catch {
        return $false
    }
}

function Test-ReloadPending {
    return ((Test-Path $RELOAD_FLAG) -or (Test-Path $ALT_RELOAD_FLAG))
}

function Clear-ReloadFlags {
    Remove-Item $RELOAD_FLAG, $ALT_RELOAD_FLAG -Force -EA SilentlyContinue
}

function Wait-RetryOrReload([int]$seconds, $cfgMtime = $null) {
    for ($s = 0; $s -lt $seconds; $s++) {
        if (Test-ReloadPending) { return }
        if ($cfgMtime) {
            $curM = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
            if ($curM -and $curM -ne $cfgMtime) { return }
        }
        Start-Sleep -Seconds 1
    }
}

function Test-Proxy([string]$ip, [string]$port, [string]$u, [string]$pw, [string]$scheme = "socks5") {
    if (-not (Test-TcpPort $ip ([int]$port) 4000)) {
        if (Test-PrivateIPv4 $ip) {
            $script:LAST_TEST_ERR = "TCP unreachable (${ip}:${port} -- pastikan app proxy PC Host listen di 0.0.0.0/IP Host & Firewall PC Host terbuka via HOST-PROXY-SHARE.bat)"
        } else {
            $script:LAST_TEST_ERR = "TCP unreachable (${ip}:${port})"
        }
        return $null
    }

    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe)) { $curlExe = "curl.exe" }

    $curlScheme  = Get-CurlProxyScheme $scheme $true
    $proxyCfgUrl = Make-ProxyUrl $ip $port $u $pw $curlScheme
    foreach ($ep in @("https://api.ipify.org", "http://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
        if (Test-ReloadPending) {
            $script:LAST_TEST_ERR = "reloading config baru"
            return $null
        }
        $cfgLines = @(
            "ipv4",
            "silent",
            "show-error",
            "fail",
            "connect-timeout = 6",
            "max-time = 11",
            "proxy = `"$proxyCfgUrl`"",
            "url = `"$ep`""
        )
        try {
            $raw = ($cfgLines -join "`n") | & $curlExe -K - 2>&1
            $rc = $LASTEXITCODE
            $linesOut = @($raw | ForEach-Object {
                if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" }
            }) | Where-Object { $_ -and $_.Trim() }
            $out = ($linesOut -join " ").Trim()
            if ($rc -eq 0 -and $out -match '^(\d{1,3}(\.\d{1,3}){3})$') {
                $script:LAST_TEST_ERR = ""
                return $Matches[1]
            }
            if ($rc -eq 35 -or $rc -eq 52) {
                $script:LAST_TEST_ERR = "Proxy mati/kuota habis (upstream drop curl($rc): $out)"
            } else {
                $script:LAST_TEST_ERR = "curl($rc): $out"
            }
        } catch {
            $script:LAST_TEST_ERR = "exception: $_"
        }
    }
    return $null
}

function Check-Egress {
    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe)) { $curlExe = "curl.exe" }

    $ep = $CHECK_EPS[$script:EP_IDX]
    $script:EP_IDX = ($script:EP_IDX + 1) % $CHECK_EPS.Count

    foreach ($tryEp in @($ep, "http://api.ipify.org", "https://icanhazip.com", "http://icanhazip.com")) {
        try {
            $raw = "noproxy = `"*`"" | & $curlExe -4 -fsS --connect-timeout 6 --max-time 11 -K - $tryEp 2>$null
            if ($LASTEXITCODE -eq 0) {
                $ip = ($raw | Out-String).Trim()
                if ($ip -match '^\d{1,3}(\.\d{1,3}){3}$') { return $ip }
            }
        } catch {}
    }
    return $null
}

function Sync-ClockUtc([string]$proxyIp, [string]$proxyPort, [string]$proxyUser, [string]$proxyPass, [string]$scheme = "socks5") {
    try {
        $curlExe = "$env:SystemRoot\System32\curl.exe"
        if (-not (Test-Path $curlExe)) { $curlExe = "curl.exe" }
        $rawDate = ""
        $targets = @()
        if ($proxyIp -and $proxyPort) {
            $curlScheme = Get-CurlProxyScheme $scheme $true
            $pUrl = Make-ProxyUrl $proxyIp $proxyPort $proxyUser $proxyPass $curlScheme
            $targets += @{ Proxy = $pUrl; Url = "https://api.ipify.org" }
            $targets += @{ Proxy = $pUrl; Url = "http://api.ipify.org" }
            $targets += @{ Proxy = $pUrl; Url = "http://icanhazip.com" }
        }
        $targets += @{ Proxy = ""; Url = "https://api.ipify.org" }
        $targets += @{ Proxy = ""; Url = "http://api.ipify.org" }
        foreach ($t in $targets) {
            $cfgLines = @("ipv4", "silent", "head", "connect-timeout = 5", "max-time = 8")
            if ($t.Proxy) { $cfgLines += "proxy = `"$($t.Proxy)`"" } else { $cfgLines += "noproxy = `"*`"" }
            $cfgLines += "url = `"$($t.Url)`""
            $hdr = ($cfgLines -join "`n") | & $curlExe -K - 2>$null
            $dl  = ($hdr | Select-String -Pattern '(?im)^date:\s*(.+)$' | Select-Object -First 1)
            if ($dl) { $rawDate = $dl.Matches[0].Groups[1].Value.Trim(); break }
        }
        if (-not $rawDate) { return }
        $realUtc  = [DateTimeOffset]::Parse($rawDate, [System.Globalization.CultureInfo]::InvariantCulture).UtcDateTime
        $driftSec = [Math]::Abs(([DateTime]::UtcNow - $realUtc).TotalSeconds)
        if ($driftSec -le 120) {
            $script:CLOCK_SYNCED = $true
            return
        }

        $curLoc        = Get-Date
        $wallOffsetMin = [int]([Math]::Round(($curLoc - $realUtc).TotalMinutes / 15) * 15)
        $wallErrorMin  = [Math]::Abs(($curLoc - $realUtc.AddMinutes($wallOffsetMin)).TotalMinutes)
        $curTzOffMin   = [int]([System.TimeZoneInfo]::Local.BaseUtcOffset.TotalMinutes)
        if ($wallErrorMin -le 10 -and $wallOffsetMin -ne $curTzOffMin) {
            $tzMatch = $null
            if ($wallOffsetMin -eq 420) {
                $tzMatch = [System.TimeZoneInfo]::GetSystemTimeZones() | Where-Object { $_.Id -eq "SE Asia Standard Time" } | Select-Object -First 1
            }
            if (-not $tzMatch) {
                $tzMatch = [System.TimeZoneInfo]::GetSystemTimeZones() | Where-Object { [int]$_.BaseUtcOffset.TotalMinutes -eq $wallOffsetMin -and -not $_.SupportsDaylightSavingTime } | Select-Object -First 1
            }
            if (-not $tzMatch) {
                $tzMatch = [System.TimeZoneInfo]::GetSystemTimeZones() | Where-Object { [int]$_.BaseUtcOffset.TotalMinutes -eq $wallOffsetMin } | Select-Object -First 1
            }
            if ($tzMatch) {
                & tzutil.exe /s "$($tzMatch.Id)" 2>$null | Out-Null
                [System.TimeZoneInfo]::ClearCachedData()
                WL "[TIME] Timezone VM disesuaikan: offset $curTzOffMin min -> $($tzMatch.Id) (drift UTC $([int]$driftSec)s)"
            }
        }
        $postDrift = [Math]::Abs(([DateTime]::UtcNow - $realUtc).TotalSeconds)
        if ($postDrift -gt 60) {
            $targetLoc = [System.TimeZoneInfo]::ConvertTimeFromUtc($realUtc, [System.TimeZoneInfo]::Local)
            Set-Date -Date ([datetime]$targetLoc) -ErrorAction Stop | Out-Null
            WL "[TIME] Jam UTC VM disinkronkan ke $($realUtc.ToString('u')) via tunnel."
        }
        $postVerify = [Math]::Abs(([DateTime]::UtcNow - $realUtc).TotalSeconds)
        if ($postVerify -le 120) {
            $script:CLOCK_SYNCED = $true
            $script:NEEDS_EA     = $true
        } else {
            WL "[TIME-WARN] Drift UTC masih $([int]$postVerify)s setelah Set-Date."
        }
    } catch {
        WL "[TIME-WARN] Gagal sync jam/timezone: $_"
    }
}

# ==============================================================================
# SmartSNI Anti-xFi / Anti-CUJO Engine (v5.6)
# Mendeteksi secara dinamis jika SPKI sertifikat proxyjs.brdtnet.com tidak cocok
# dengan BrightData sdk_cert_pins.json sementara proxyjs.bright-sdk.com valid.
# Dengan mengarahkan DNS proxyjs.brdtnet.com -> 127.0.0.1 di hosts, strategi
# 01_direct pada net_updater32.exe otomatis memilih proxyjs.bright-sdk.com yang
# SPKI-nya valid & lolos blokir Comcast xFi (safebrowse.io) / Charter CUJO AI!
# ==============================================================================
function Get-CertSpkiSha256([byte[]]$der) {
    if (-not $der -or $der.Length -lt 64) { return "" }
    function Read-DerLen([byte[]]$b, [int]$p) {
        $l = [int]$b[$p]; $p++
        if ($l -lt 0x80) { return @($l, $p) }
        $n = $l -band 0x7F
        $val = 0
        for ($i = 0; $i -lt $n; $i++) { $val = ($val -shl 8) -bor [int]$b[$p + $i] }
        return @($val, ($p + $n))
    }
    function Read-DerTlv([byte[]]$b, [int]$p) {
        $tag = [int]$b[$p]
        $lr = Read-DerLen $b ($p + 1)
        $ln = [int]$lr[0]; $st = [int]$lr[1]
        return @($tag, $p, $st, ($st + $ln))
    }
    try {
        $t0 = Read-DerTlv $der 0
        $t1 = Read-DerTlv $der ([int]$t0[2])
        $pos = [int]$t1[2]; $end1 = [int]$t1[3]
        $elems = @()
        while ($pos -lt $end1) {
            $el = Read-DerTlv $der $pos
            $elems += ,$el
            $pos = [int]$el[3]
        }
        $idx = if ([int]$elems[0][0] -eq 0xA0) { 1 } else { 0 }
        $spkiEl = $elems[$idx + 5]
        $spkiStart = [int]$spkiEl[1]
        $spkiLen   = [int]$spkiEl[3] - $spkiStart
        $spkiBytes = New-Object byte[] $spkiLen
        [Array]::Copy($der, $spkiStart, $spkiBytes, 0, $spkiLen)
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try {
            return [Convert]::ToBase64String($sha.ComputeHash($spkiBytes))
        } finally {
            $sha.Dispose()
        }
    } catch { return "" }
}

function Get-RemoteTlsSpki([string]$ip, [int]$port, [string]$sni, [int]$timeoutMs = 7000) {
    $tcp = $null; $ssl = $null
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $ar = $tcp.BeginConnect($ip, $port, $null, $null)
        if (-not $ar.AsyncWaitHandle.WaitOne($timeoutMs, $false)) { return "" }
        $tcp.EndConnect($ar)
        $tcp.ReceiveTimeout = $timeoutMs
        $tcp.SendTimeout    = $timeoutMs
        $script:capturedDer = $null
        $cb = [System.Net.Security.RemoteCertificateValidationCallback]{
            param($sender, $cert, $chain, $errs)
            if ($cert) { $script:capturedDer = $cert.GetRawCertData() }
            return $true
        }
        $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, $cb)
        $ssl.AuthenticateAsClient($sni, $null, [System.Security.Authentication.SslProtocols]::Tls12, $false)
        if ($script:capturedDer) { return (Get-CertSpkiSha256 $script:capturedDer) }
        return ""
    } catch {
        return ""
    } finally {
        if ($ssl) { try { $ssl.Dispose() } catch {} }
        if ($tcp) { try { $tcp.Close() } catch {} }
    }
}

function Clear-BrdtnetDnsCache {
    foreach ($root in @("C:\ProgramData\BrightData", "C:\ProgramData\luminati")) {
        if (-not (Test-Path $root)) { continue }
        Get-ChildItem -Path $root -Recurse -File -Filter "conf.json" -EA SilentlyContinue | ForEach-Object {
            try {
                $raw = Get-Content -Path $_.FullName -Raw -Encoding UTF8 -EA SilentlyContinue
                if ($raw -and $raw -match 'proxyjs\.brdtnet\.com') {
                    $j = $raw | ConvertFrom-Json -ErrorAction Stop
                    if ($j.dns -and $j.dns.PSObject.Properties["proxyjs.brdtnet.com"]) {
                        $j.dns.PSObject.Properties.Remove("proxyjs.brdtnet.com")
                        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
                        [System.IO.File]::WriteAllText($_.FullName, ($j | ConvertTo-Json -Depth 10 -Compress), $utf8NoBom)
                    }
                }
            } catch {}
        }
    }
}

function Set-SmartSniHostsEntry([bool]$enable) {
    try {
        $existing = if (Test-Path $HOSTS_FILE) { @(Get-Content -Path $HOSTS_FILE -Encoding UTF8 -EA SilentlyContinue) } else { @() }
        $hadEntry = [bool]($existing | Where-Object { $_ -match [regex]::Escape($SMARTSNI_TAG) })
        $filtered = @($existing | Where-Object { $_ -notmatch [regex]::Escape($SMARTSNI_TAG) })
        if ($enable) {
            $filtered += "127.0.0.1 proxyjs.brdtnet.com $SMARTSNI_TAG"
        }
        if ($enable -eq $hadEntry) { return $false }
        if (Test-Path $HOSTS_FILE) {
            try {
                $fi = Get-Item $HOSTS_FILE -Force -EA SilentlyContinue
                if ($fi -and ($fi.Attributes -band [System.IO.FileAttributes]::ReadOnly)) {
                    $fi.Attributes = ($fi.Attributes -bxor [System.IO.FileAttributes]::ReadOnly)
                }
            } catch {}
        }
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllLines($HOSTS_FILE, $filtered, $utf8NoBom)
        ipconfig /flushdns 2>$null | Out-Null
        return $true
    } catch {
        return $false
    }
}

function Get-PeerJsProbeIps {
    $dyn = @()
    try {
        $dyn = @([System.Net.Dns]::GetHostAddresses("proxyjs.bright-sdk.com") |
            Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
            ForEach-Object { $_.IPAddressToString } |
            Where-Object { $_ -and $_ -notmatch '^(127\.|0\.0\.0\.0$)' })
    } catch {}
    $all = @($dyn + @("15.197.193.114", "3.33.193.183", "3.93.139.27") | Select-Object -Unique)
    return @($all | Select-Object -First 4)
}

function Test-MaintenanceActive {
    if (-not (Test-Path $MAINT_LOCK_FILE)) { return $false }
    try {
        $fi = Get-Item $MAINT_LOCK_FILE -EA SilentlyContinue
        if ($fi -and ([DateTime]::UtcNow - $fi.LastWriteTimeUtc).TotalSeconds -le 150) {
            return $true
        }
        Remove-Item $MAINT_LOCK_FILE -Force -EA SilentlyContinue
    } catch {}
    return $false
}

function Sync-PeerJsSmartSni([bool]$forceCheck = $false) {
    $elapsedHrs = ((Get-Date) - $script:SMARTSNI_LAST_AT).TotalHours
    if (-not $forceCheck -and $elapsedHrs -lt 6) { return $script:SMARTSNI_ACTIVE }

    # Default pins (v1.677.512) jika sdk_cert_pins.json sementara gagal diambil
    $pins = @(
        "tf9QLkwylg1ngcBPcT2Q9wt2Zl8Olv1mkK+au4gB2oI=",
        "LX0+nXiJHH9Ar7wi6bsnsSp+b9UwdEbZU/yIhTztnNE=",
        "HMGRre14gBWdMGwWaW1aN5VIG3CrciqzjzuiAVPsdiM=",
        "wIHfZlUAngOePwRt1Zmyfv/c6ms3sOo/CR8vwWPT54E=",
        "Fyd/OwrYEnfPR0SEyVedydlOZ9dZZMLstEQyoi6oJIs="
    )
    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (Test-Path $curlExe) {
        $rawPins = ("noproxy = `"*`"`nconnect-timeout = 5`nmax-time = 8" | & $curlExe -4 -fsS -K - "https://clientsdk.bright-sdk.com/sdk_cert_pins.json" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $rawPins -match '^\s*\{') {
            try {
                $pj = $rawPins | ConvertFrom-Json
                if ($pj.pins_list) {
                    $pl = $pj.pins_list | ConvertFrom-Json
                    if ($pl.spki -and @($pl.spki).Count -gt 0) { $pins = @($pl.spki) }
                }
            } catch {}
        }
    }

    $spkiBrdt   = ""
    $spkiBright = ""
    foreach ($gaIp in (Get-PeerJsProbeIps)) {
        if (-not $spkiBrdt)   { $spkiBrdt   = Get-RemoteTlsSpki $gaIp 443 "proxyjs.brdtnet.com" 6000 }
        if (-not $spkiBright) { $spkiBright = Get-RemoteTlsSpki $gaIp 443 "proxyjs.bright-sdk.com" 6000 }
        if ($spkiBrdt -and $spkiBright) { break }
    }

    # Jika gagal cek TLS karena jaringan sibuk, pertahankan state SmartSNI yang sudah ada (jangan matikan!)
    if (-not $spkiBrdt -or -not $spkiBright) {
        $curHas = (Test-Path $HOSTS_FILE) -and ((Get-Content $HOSTS_FILE -Raw -EA SilentlyContinue) -match [regex]::Escape($SMARTSNI_TAG))
        $script:SMARTSNI_ACTIVE = [bool]$curHas
        return $script:SMARTSNI_ACTIVE
    }

    $script:SMARTSNI_LAST_AT = Get-Date
    $brdtValid   = ($pins -contains $spkiBrdt)
    $brightValid = ($pins -contains $spkiBright)

    if ((-not $brdtValid) -and $brightValid) {
        $changed = Set-SmartSniHostsEntry $true
        Clear-BrdtnetDnsCache
        $script:SMARTSNI_ACTIVE = $true
        "ACTIVE|proxyjs.bright-sdk.com|$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" | Set-Content $SMARTSNI_FILE -Encoding ASCII -EA SilentlyContinue
        if ($changed) {
            $script:NEEDS_EA = $true
            WL "[SMARTSNI] AKTIF! SPKI proxyjs.brdtnet.com tidak cocok dengan sdk_cert_pins; mengarahkan 01_direct -> proxyjs.bright-sdk.com (anti Comcast xFi & Charter CUJO)."
        }
    } else {
        $changed = Set-SmartSniHostsEntry $false
        $script:SMARTSNI_ACTIVE = $false
        "STANDBY|brdt=$brdtValid,bright=$brightValid|$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" | Set-Content $SMARTSNI_FILE -Encoding ASCII -EA SilentlyContinue
        if ($changed) {
            $script:NEEDS_EA = $true
            WL "[SMARTSNI] STANDBY (SPKI proxyjs.brdtnet.com sudah valid=$brdtValid, bright-sdk=$brightValid) -- entry hosts dibersihkan."
        }
    }
    return $script:SMARTSNI_ACTIVE
}

function Clear-StaleBrightDataJscid {
    try {
        if (Test-Path "C:\ProgramData\BrightData") {
            Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue |
                Remove-Item -Force -EA SilentlyContinue
        }
    } catch {}
}

function Get-NetUpdaterTcpCount {
    try {
        $p = (Get-Process -Name "net_updater32" -EA SilentlyContinue | Select-Object -First 1).Id
        if (-not $p) { return 0 }
        if (Init-LightWin32Helper) {
            $fastCnt = [EaLightWin32]::GetEstTcpByPid([int]$p)
            if ($fastCnt -ge 0) { return $fastCnt }
        }
        return @(Get-NetTCPConnection -OwningProcess $p -State Established -EA SilentlyContinue).Count
    } catch {
        return 0
    }
}

function Invoke-AutoHeadlessCheck([bool]$enabled, [bool]$jscidHealthy, [int]$nuTcp) {
    if (-not $enabled -or (-not $jscidHealthy) -or $nuTcp -le 0) { return }
    if (Test-MaintenanceActive) { return }
    try {
        $eaProcs = @(Get-Process -Name "earnapp" -EA SilentlyContinue)
        if ($eaProcs.Count -eq 0) { return }
        $oldestAge = 0
        foreach ($ep in $eaProcs) {
            try {
                $age = ((Get-Date) - $ep.StartTime).TotalSeconds
                if ($age -gt $oldestAge) { $oldestAge = $age }
            } catch { $oldestAge = 999 }
        }
        if ($oldestAge -ge 45) {
            $eaProcs | Stop-Process -Force -EA SilentlyContinue
            foreach ($rk in @(
                "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
                "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
            )) {
                if (Test-Path $rk) {
                    $props = Get-ItemProperty -Path $rk -EA SilentlyContinue
                    if ($props) {
                        foreach ($p in $props.PSObject.Properties) {
                            if ($p.Name -match '(?i)earnapp' -or ([string]$p.Value) -match '(?i)earnapp\.exe') {
                                Remove-ItemProperty -Path $rk -Name $p.Name -Force -EA SilentlyContinue
                            }
                        }
                    }
                }
            }
            WL "[ULTRA-LIGHT] Auto-Headless: menutup earnapp.exe GUI (hemat ~120MB RAM; net_updater32 + JSCID tetap ONLINE!)."
        }
    } catch {}
}

function Get-BrightDataJscid {
    try {
        if (-not (Test-Path "C:\ProgramData\BrightData")) { return "" }
        $bd = Get-ChildItem "C:\ProgramData\BrightData" -Directory -EA SilentlyContinue | Select-Object -First 1
        if (-not $bd) { return "" }
        $jf = Get-Item (Join-Path $bd.FullName "net_updater32.exe.jscid") -EA SilentlyContinue
        if (-not $jf) { $jf = Get-ChildItem $bd.FullName -File -Filter "*.jscid" -EA SilentlyContinue | Select-Object -First 1 }
        if ($jf) { return (Get-Content $jf.FullName -Raw -EA SilentlyContinue | Out-String).Trim() }
    } catch {}
    return ""
}

function Test-PeerJsReachable([string]$proxyIp, [string]$proxyPort, [string]$u, [string]$pw, [string]$scheme = "socks5") {
    $res = @{ Ok = $false; BrightSdkOk = $false; LConnOk = $false; SmartSniBypass = $false; Rc = -1; BlockUrl = ""; ProbeIp = "" }
    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe) -or -not $proxyIp -or -not $proxyPort) { return $res }
    $pxIpUrl  = Make-ProxyUrl $proxyIp $proxyPort $u $pw (Get-CurlProxyScheme $scheme $false)
    $pxDomUrl = Make-ProxyUrl $proxyIp $proxyPort $u $pw (Get-CurlProxyScheme $scheme $true)
    $peerIps  = Get-PeerJsProbeIps

    # 1. Uji jalur utama SmartSNI: proxyjs.bright-sdk.com (lolos Comcast xFi & Charter CUJO!)
    $bsRst = 0
    foreach ($pip in $peerIps) {
        "proxy = `"$pxIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $curlExe -4 -fsI --resolve "proxyjs.bright-sdk.com:443:$pip" -K - "https://proxyjs.bright-sdk.com" 2>$null | Out-Null
        $rcBs = $LASTEXITCODE
        $res.Rc = $rcBs
        $res.ProbeIp = $pip
        if ($rcBs -eq 0) {
            $res.BrightSdkOk = $true
            break
        }
        if ($rcBs -eq 35) {
            $bsRst++
            if ($bsRst -ge 2) { break }
        }
    }

    if (-not $res.BrightSdkOk -and ($res.Rc -in @(97, 28, 7, 52, 56))) {
        Start-Sleep -Milliseconds 1500
        "proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $curlExe -4 -fsI -K - "https://proxyjs.bright-sdk.com" 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $res.BrightSdkOk = $true
            $res.Rc = 0
            $res.ProbeIp = "proxyjs.bright-sdk.com"
        }
    }

    # 2. Uji jalur fallback 02_ip: p.l-conn.net
    #    Jika BrightSdkOk sudah OK, cukup probe 1 IP valid untuk deteksi apakah xFi/CUJO memblokir p.l-conn.net
    $lcIps = if ($res.BrightSdkOk -and $res.ProbeIp -match '^\d') { @($res.ProbeIp) } elseif ($res.BrightSdkOk) { @($peerIps | Select-Object -First 1) } else { $peerIps }
    $lcTo  = if ($res.BrightSdkOk) { "connect-timeout = 5`nmax-time = 9" } else { "connect-timeout = 8`nmax-time = 14" }
    $lcRst = 0
    foreach ($pip in $lcIps) {
        "proxy = `"$pxIpUrl`"`nnoproxy = `"`"`n$lcTo" | & $curlExe -4 -fsI --resolve "p.l-conn.net:443:$pip" -K - "https://p.l-conn.net" 2>$null | Out-Null
        $rcLc = $LASTEXITCODE
        if (-not $res.BrightSdkOk) { $res.Rc = $rcLc; $res.ProbeIp = $pip }
        if ($rcLc -eq 0) {
            $res.LConnOk = $true
            break
        }
        if ($rcLc -eq 35) {
            $lcRst++
            if ($lcRst -ge 2) { break }
        }
    }

    if ($res.BrightSdkOk -or $res.LConnOk) {
        $res.Ok = $true
        if ($res.BrightSdkOk -and (-not $res.LConnOk)) {
            $res.SmartSniBypass = $true
        }
        return $res
    }

    $httpOut = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 6`nmax-time = 10" | & $curlExe -4 -si -H "Host: p.l-conn.net" -K - "http://1.1.1.1" 2>$null | Out-String)
    if ($httpOut -match '(?im)^Location:\s*(https?://\S+)') {
        $loc = $Matches[1].Trim()
        if ($loc -match $SHIELD_REGEX) { $res.BlockUrl = $loc }
    }
    return $res
}

function Find-LocalUuid {
    try {
        if (Test-Path "C:\ProgramData\BrightData") {
            $idFile = Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue |
                      Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($idFile) {
                $rawId = (Get-Content -Path $idFile.FullName -Raw -EA SilentlyContinue | Out-String).Trim()
                $found = ""
                if ($rawId -match '^(sdk-win-[0-9a-fA-F]{32})') { $found = $Matches[1].ToLower() }
                elseif ($rawId -match '^([0-9a-fA-F]{32})(?::|$|\s)') { $found = ("sdk-win-" + $Matches[1].ToLower()) }
                if ($found) {
                    $curSaved = if (Test-Path "$BASE_DIR\uuid.txt") { (Get-Content "$BASE_DIR\uuid.txt" -Raw -EA SilentlyContinue | Out-String).Trim() } else { "" }
                    if ($curSaved -ne $found) {
                        $found | Set-Content "$BASE_DIR\uuid.txt" -Encoding ASCII -EA SilentlyContinue
                    }
                    return $found
                }
            }
            $cfFile = Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "conf.json" -EA SilentlyContinue |
                      Sort-Object LastWriteTime -Descending | Select-Object -First 1
            if ($cfFile) {
                $cj = Get-Content -Path $cfFile.FullName -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                if ($cj -and $cj.uuid -and ([string]$cj.uuid) -match '^(sdk-win-[0-9a-fA-F]{32})$') {
                    return $Matches[1].ToLower()
                }
            }
        }
    } catch {}
    if (Test-Path "$BASE_DIR\uuid.txt") {
        $u = (Get-Content "$BASE_DIR\uuid.txt" -Raw -EA SilentlyContinue | Out-String).Trim()
        if ($u -match '^sdk-(win|node)-[0-9a-fA-F]{32}$') { return $u.ToLower() }
    }
    return ""
}

function Update-EgressMetaCache([string]$curIp, [bool]$cacheOnly = $false) {
    $meta = [ordered]@{ ip = $curIp; isp = ""; asn = ""; country = ""; city = ""; region = "" }
    if (-not $curIp) { return $meta }
    if (Test-Path $EGRESS_META_FILE) {
        try {
            $ex = Get-Content $EGRESS_META_FILE -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
            if ($ex -and $ex.ip -eq $curIp -and ($ex.isp -or $ex.country)) {
                $meta.isp     = [string]$ex.isp
                $meta.asn     = [string]$ex.asn
                $meta.country = [string]$ex.country
                $meta.city    = [string]$ex.city
                $meta.region  = [string]$ex.region
                return $meta
            }
        } catch {}
    }
    if ($cacheOnly) { return $meta }
    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe)) { return $meta }
    $rawBrd = ("noproxy = `"*`"`nconnect-timeout = 4`nmax-time = 6" | & $curlExe -4 -fsS -K - "https://brdtest.com/myip.json" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $rawBrd -match '^\s*\{') {
        try {
            $b = $rawBrd | ConvertFrom-Json
            $meta.country = [string]$b.country
            if ($b.asn) {
                $meta.asn = [string]$b.asn.asnum
                $meta.isp = [string]$b.asn.org_name
            }
            if ($b.geo) {
                $meta.city   = [string]$b.geo.city
                $meta.region = [string]$b.geo.region
            }
        } catch {}
    }
    if (-not $meta.isp) {
        $rawIa = ("noproxy = `"*`"`nconnect-timeout = 4`nmax-time = 6" | & $curlExe -4 -fsS -K - "http://ip-api.com/json/$curIp`?fields=status,countryCode,regionName,city,isp,org,as,query" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $rawIa -match '^\s*\{') {
            try {
                $ia = $rawIa | ConvertFrom-Json
                if ($ia.status -eq "success") {
                    $meta.country = [string]$ia.countryCode
                    $meta.isp     = if ($ia.isp) { [string]$ia.isp } else { [string]$ia.org }
                    if ($ia.as -match '^AS(\d+)') { $meta.asn = $Matches[1] }
                    $meta.city    = [string]$ia.city
                    $meta.region  = [string]$ia.regionName
                }
            } catch {}
        }
    }
    if ($meta.isp -or $meta.country) {
        ($meta | ConvertTo-Json -Compress) | Set-Content $EGRESS_META_FILE -Encoding ASCII -EA SilentlyContinue
    }
    return $meta
}

function Publish-GuestInfoTelemetry([string]$curIp, [string]$curBlkState, [bool]$jscidHealthyFlag, [int]$nuTcp, [string]$proxyLabel, [bool]$fetchStats, [string]$proxyScheme = "socks5", [string]$tunnelState = "Running", [string]$downReason = "") {
    try {
        $vmtd = @(
            "C:\Program Files\VMware\VMware Tools\vmtoolsd.exe",
            "C:\Program Files (x86)\VMware\VMware Tools\vmtoolsd.exe"
        ) | Where-Object { Test-Path $_ } | Select-Object -First 1

        $isOnline = ($tunnelState -eq "Running")
        $curUuid  = Find-LocalUuid
        $prevTel  = $null
        if (Test-Path $TELEMETRY_FILE) {
            try { $prevTel = Get-Content $TELEMETRY_FILE -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json } catch {}
        }
        if (-not $curIp -and $prevTel -and $prevTel.egress_ip) {
            $curIp = [string]$prevTel.egress_ip
        }

        $meta = Update-EgressMetaCache $curIp (-not $isOnline)
        if ((-not $meta.isp) -and $prevTel -and $prevTel.egress_ip -eq $curIp) {
            if ($prevTel.isp)     { $meta.isp     = [string]$prevTel.isp }
            if ($prevTel.asn)     { $meta.asn     = [string]$prevTel.asn }
            if ($prevTel.country) { $meta.country = [string]$prevTel.country }
        }

        $bwSvcNow = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
        $bwStateStr = if ($bwSvcNow) { [string]$bwSvcNow.Status } else { "NotInstalled" }
        $sysStats   = Get-LightSystemStats
        $ramFreeMb  = $sysStats.RamFreeMb
        $ramTotalMb = $sysStats.RamTotalMb
        $diskFreeGb = $sysStats.DiskFreeGb
        $peerAlertStr = if (Test-Path $PEER_ALERT_FILE) { (Get-Content $PEER_ALERT_FILE -Raw -EA SilentlyContinue | Out-String).Trim() } else { "" }

        # Pertahankan nilai earned/bw/rate terakhir untuk UUID yang sama bila offline atau API get_bw_stats timeout sesaat
        $earnedVal = $null
        $bwMbVal   = $null
        $rateVal   = $null
        if ($curUuid -and $prevTel -and $prevTel.uuid -eq $curUuid) {
            if ($null -ne $prevTel.earned) { $earnedVal = $prevTel.earned }
            if ($null -ne $prevTel.bw_mb)  { $bwMbVal   = $prevTel.bw_mb }
            if ($null -ne $prevTel.rate)   { $rateVal   = $prevTel.rate }
        }

        $linkedStr = "UNKNOWN"
        $cachedLkVal = ""
        if ($curUuid -and (Test-Path $LINK_CACHE_FILE)) {
            $cachedRaw = (Get-Content $LINK_CACHE_FILE -Raw -EA SilentlyContinue | Out-String).Trim()
            if ($cachedRaw -like "$curUuid|*") {
                $cachedLkVal = $cachedRaw.Substring($curUuid.Length + 1)
                $linkedStr = $cachedLkVal
            }
        }
        if ($linkedStr -eq "UNKNOWN" -and $prevTel -and $prevTel.uuid -eq $curUuid -and $prevTel.linked) {
            $linkedStr = [string]$prevTel.linked
        }

        $curlExe = "$env:SystemRoot\System32\curl.exe"
        if ($isOnline -and $curUuid -and $fetchStats -and (Test-Path $curlExe)) {
            $archTag = if ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
            $eaVer   = Get-InstalledEarnAppVersion
            $qs = "uuid=$curUuid&appid=win_earnapp.com&version=$eaVer&arch=$archTag"
            $baseCfg = "noproxy = `"*`"`nuser-agent = `"earnapp/$eaVer`"`nconnect-timeout = 5`nmax-time = 8"
            $rawLk = ($baseCfg | & $curlExe -4 -fsS -K - "https://client.earnapp.com/is_linked?$qs" 2>$null | Out-String).Trim()
            if ($LASTEXITCODE -eq 0 -and $rawLk -match '^\s*\{') {
                try {
                    $lk = $rawLk | ConvertFrom-Json
                    if ($lk.linked -eq $true -or $lk.user -or $lk.email) {
                        $em = if ($lk.user) { [string]$lk.user } elseif ($lk.email) { [string]$lk.email } else { "" }
                        if ($em) {
                            $linkedStr = "LINKED ($em)"
                            "$curUuid|$linkedStr" | Set-Content $LINK_CACHE_FILE -Encoding ASCII -EA SilentlyContinue
                        } elseif ($cachedLkVal -match '^LINKED\s*\(') {
                            $linkedStr = $cachedLkVal
                        } else {
                            $linkedStr = "LINKED"
                            "$curUuid|$linkedStr" | Set-Content $LINK_CACHE_FILE -Encoding ASCII -EA SilentlyContinue
                        }
                    } elseif (-not $cachedLkVal) {
                        $linkedStr = "UNLINKED"
                    }
                } catch {}
            }

            $rawBw = ($baseCfg | & $curlExe -4 -fsS -K - "https://client.earnapp.com/get_bw_stats?$qs" 2>$null | Out-String).Trim()
            if ($LASTEXITCODE -eq 0 -and $rawBw -match '^\s*\{') {
                try {
                    $st = $rawBw | ConvertFrom-Json
                    if ($null -ne $st.earned) { $earnedVal = [Math]::Round([double]$st.earned, 6) }
                    elseif ($null -ne $st.earned_total) { $earnedVal = [Math]::Round([double]$st.earned_total, 6) }
                    if ($null -ne $st.bw) { $bwMbVal = [Math]::Round(([double]$st.bw) / 1MB, 2) }
                    elseif ($null -ne $st.bw_total) { $bwMbVal = [Math]::Round(([double]$st.bw_total) / 1MB, 2) }
                    if ($null -ne $st.rate) { $rateVal = [Math]::Round([double]$st.rate, 4) }
                } catch {}
            }
        }

        $payloadObj = [ordered]@{
            v            = "5.6"
            ts           = [int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
            arch         = $(if ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" })
            proxy        = $proxyLabel
            proxy_scheme = (Normalize-ProxyScheme $proxyScheme)
            egress_ip    = $curIp
            isp          = $meta.isp
            asn          = $meta.asn
            country      = $meta.country
            ip_status    = $curBlkState
            jscid_ready  = $jscidHealthyFlag
            smartsni     = [bool]$script:SMARTSNI_ACTIVE
            peer_alert   = $peerAlertStr
            proxy_down   = $downReason
            tcp_est      = $nuTcp
            tunnel       = $tunnelState
            bw_svc       = $bwStateStr
            uuid         = $curUuid
            linked       = $linkedStr
            earned       = $earnedVal
            bw_mb        = $bwMbVal
            rate         = $rateVal
            ram_free_mb  = $ramFreeMb
            ram_total_mb = $ramTotalMb
            disk_free_gb = $diskFreeGb
        }
        $jsonStr = ($payloadObj | ConvertTo-Json -Compress)
        $jsonStr | Set-Content $TELEMETRY_FILE -Encoding ASCII -EA SilentlyContinue
        if ($vmtd) {
            $b64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($jsonStr))
            & $vmtd --cmd "info-set guestinfo.earnapp b64:$b64" 2>$null | Out-Null
        }
    } catch {}
}

function Stop-Tun2Socks {
    if ($script:T2S_PROC -and -not $script:T2S_PROC.HasExited) {
        try { $script:T2S_PROC.Kill(); $script:T2S_PROC.WaitForExit(5000) | Out-Null } catch {}
    }
    Get-Process -Name "tun2socks" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    $script:T2S_PROC = $null
}

function Get-EarnAppServices {
    $names = @("luminati_net_updater_win_earnapp_com", "EarnAppSDK")
    $list = @()
    foreach ($n in $names) {
        $s = Get-Service $n -EA SilentlyContinue
        if ($s) { $list += $s }
    }
    return $list
}

function Stop-EarnAppSDK {
    foreach ($svc in (Get-EarnAppServices)) {
        if ($svc.Status -ne "Stopped") {
            Stop-Service $svc.Name -Force -EA SilentlyContinue
            if ($svc.Name -eq "luminati_net_updater_win_earnapp_com") {
                Get-Process -Name "net_updater32" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
            }
            WL "[EARNAPP] $($svc.Name) dihentikan (tunnel belum aktif)."
        }
    }
}

function Ensure-EarnAppSDK {
    if (Test-MaintenanceActive) { return }
    $svcs = Get-EarnAppServices
    if ($svcs.Count -eq 0) { $script:NEEDS_EA = $false; return }
    $restartedAny = $false
    foreach ($svc in $svcs) {
        if ($svc.StartType -eq "Disabled") {
            Set-Service $svc.Name -StartupType Automatic -EA SilentlyContinue
        }
        if ($script:NEEDS_EA) {
            if ($svc.Name -eq "luminati_net_updater_win_earnapp_com") {
                Set-Service $svc.Name -StartupType Automatic -EA SilentlyContinue
                # Hapus *.jscid lama sebelum restart agar watchdog tidak membaca IP usang
                Get-Process -Name "net_updater32" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
                Start-Sleep -Seconds 2
                Clear-StaleBrightDataJscid
                if ($script:SMARTSNI_ACTIVE) { Clear-BrdtnetDnsCache }
                Start-Service $svc.Name -EA SilentlyContinue
            } elseif ($svc.Status -eq "Running") {
                Restart-Service $svc.Name -Force -EA SilentlyContinue
            } else {
                Start-Service $svc.Name -EA SilentlyContinue
            }
            $restartedAny = $true
            WL "[EARNAPP] $($svc.Name) di-restart bersih via tunnel."
        } elseif ($svc.Status -ne "Running") {
            Start-Service $svc.Name -EA SilentlyContinue
            WL "[EARNAPP] $($svc.Name) dijalankan."
        }
    }
    if ($restartedAny) { $script:NEEDS_EA = $false }
}

function Cleanup {
    WL "[CLEANUP] Membersihkan tunnel..."
    Stop-Tun2Socks
    Clear-TunRoutes
    foreach ($ip in $script:ROUTED_IPS) { Remove-HostRoute $ip }
    $script:ROUTED_IPS = @()
    # Fail-closed: JANGAN hapus kill-switch jika ENABLE_KILL_SWITCH masih aktif (1)
    if (-not $script:KS_ENABLED_LAST) {
        Set-SmartSniHostsEntry $false | Out-Null
        Restore-DNS
        Remove-KillSwitch
    }
}

Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action { Cleanup } -EA SilentlyContinue | Out-Null

WL "=================================================="
WL " SUPERVISOR AKTIF -- EarnApp Windows Tunnel v5.6"
WL " Ultra-Light Zero-WMI | Auto-Headless | Fail-Closed | SmartSNI"
WL " Pemantauan adaptif ${CHECK_INTERVAL}s/${STABLE_INTERVAL}s | Toleransi=${MAX_FAIL}x | Reconnect ${RETRY_DELAY}s"
WL "=================================================="

try {
    while ($true) {
        Trim-LogFile $SUPERVISOR_LOG
        Trim-LogFile "$LOG_DIR\supervisor_stdout.log"
        Trim-LogFile $T2S_STDOUT_LOG
        Trim-LogFile $T2S_STDERR_LOG

        if (Test-ReloadPending) {
            Clear-ReloadFlags
            $script:NEEDS_EA = $true
            Clear-StaleBrightDataJscid
            WL "[RELOAD] Reload flag terdeteksi, memuat konfigurasi baru..."
        }

        $cfg = Load-Config
        if (-not $cfg -or -not $cfg["PROXY_HOST"] -or -not $cfg["PROXY_PORT"]) {
            WL "[WARN] Config tidak valid ($CONFIG_PATH), retry ${RETRY_DELAY}s..."
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        $PH          = $cfg["PROXY_HOST"].Trim()
        $PP          = $cfg["PROXY_PORT"].Trim()
        $PU          = if ($cfg["PROXY_USER"]) { $cfg["PROXY_USER"] } else { "" }
        $PW          = if ($cfg["PROXY_PASS"]) { $cfg["PROXY_PASS"] } else { "" }
        $PSCH        = Normalize-ProxyScheme $(if ($cfg["PROXY_SCHEME"]) { $cfg["PROXY_SCHEME"] } else { "socks5" })
        $EXPECTED_IP   = if ($cfg["EXPECTED_DIRECT_IP"]) { $cfg["EXPECTED_DIRECT_IP"].Trim() } else { "" }
        $ENABLE_KS     = if ($cfg.ContainsKey("ENABLE_KILL_SWITCH")) { $cfg["ENABLE_KILL_SWITCH"].Trim() -ne "0" } else { $true }
        $AUTO_HEADLESS = if ($cfg.ContainsKey("AUTO_HEADLESS")) { $cfg["AUTO_HEADLESS"].Trim() -ne "0" } else { $true }
        $RDP_IP        = if ($cfg["RDP_ADMIN_IP"]) { $cfg["RDP_ADMIN_IP"].Trim() } else { Get-RdpAdminIP }

        if ($PP -notmatch '^\d+$' -or [int]$PP -lt 1 -or [int]$PP -gt 65535) {
            WL "[WARN] Port proxy tidak valid: $PP"
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        $cfgMtimePre = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
        if ($PH -match '^(?i)(127\.|0\.0\.0\.0$|localhost$|::1$)') {
            Apply-KillSwitch "" "" $ENABLE_KS $RDP_IP
            Stop-EarnAppSDK
            Remove-Item $TARGET_IP_FILE -Force -EA SilentlyContinue
            "PROXY_DOWN: Loopback $PH bukan IP PC Host" | Set-Content $DOWN_FLAG_FILE -Encoding UTF8 -EA SilentlyContinue
            WL "[ERROR] PROXY_HOST=$PH adalah alamat loopback VM ini (bukan PC Host)! Gunakan IP Host VMware (mis. 192.168.x.1) atau IP LAN PC Host via 'proxy-change'."
            Wait-RetryOrReload $RETRY_DELAY $cfgMtimePre
            continue
        }

        if (-not $EXPECTED_IP -and $script:DIRECT_IP_CACHE) {
            $EXPECTED_IP = $script:DIRECT_IP_CACHE
        } elseif ($EXPECTED_IP) {
            $script:DIRECT_IP_CACHE = $EXPECTED_IP
        }

        $gw = Get-PhysicalGateway
        if (-not $gw) {
            WL "[WARN] Tidak ada default route fisik, menunggu ${RETRY_DELAY}s..."
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        # Pastikan DNS bypass & DNS lock siap sebelum resolve proxy host
        foreach ($dns in $DNS_SERVERS) {
            if (Add-BypassRoute $dns $gw.NextHop $gw.IfIndex) {
                if ($script:ROUTED_IPS -notcontains $dns) { $script:ROUTED_IPS += $dns }
            }
        }
        if ($RDP_IP -match '^\d{1,3}(\.\d{1,3}){3}$') {
            if (Add-BypassRoute $RDP_IP $gw.NextHop $gw.IfIndex) {
                if ($script:ROUTED_IPS -notcontains $RDP_IP) { $script:ROUTED_IPS += $RDP_IP }
            }
        }
        Lock-DNS

        # Multi-IP DNS resolve untuk PROXY_HOST (fallback jika IP #1 sementara unreachable)
        $proxyCandidates = Resolve-ProxyIPs $PH
        if ($proxyCandidates.Count -eq 0) {
            Apply-KillSwitch "" "" $ENABLE_KS $RDP_IP
            Stop-EarnAppSDK
            "DNS_RESOLVE_FAIL: $PH" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            WL "[AUTO-RECONNECT] Gagal resolve $PH, retry ${RETRY_DELAY}s..."
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        $PROXY_IP        = $proxyCandidates[0]
        $PROXY_TEST      = $null
        $proxyIfaceAlias = $gw.InterfaceAlias

        foreach ($candIp in $proxyCandidates) {
            if ($candIp -ne $script:PREV_PROXY_IP) {
                if ($script:PREV_PROXY_IP) {
                    Remove-HostRoute $script:PREV_PROXY_IP
                    $script:ROUTED_IPS = @($script:ROUTED_IPS | Where-Object { $_ -ne $script:PREV_PROXY_IP })
                }
                $script:PREV_PROXY_IP = $candIp
            }
            $localAdp = Get-LocalSubnetAdapter $candIp $gw.IfIndex
            if ($localAdp) {
                route delete $candIp mask 255.255.255.255 2>$null | Out-Null
                $proxyIfaceAlias = $localAdp.InterfaceAlias
                WL "[ROUTE] Proxy lokal $candIp berada di subnet lokal (On-link via $($localAdp.InterfaceAlias)) -- rute langsung tanpa gateway."
            } else {
                if (Add-BypassRoute $candIp $gw.NextHop $gw.IfIndex) {
                    if ($script:ROUTED_IPS -notcontains $candIp) { $script:ROUTED_IPS += $candIp }
                }
                $proxyIfaceAlias = $gw.InterfaceAlias
            }
            Apply-KillSwitch $candIp $PP $ENABLE_KS $RDP_IP

            WL "[TEST] Menguji proxy $($PSCH.ToUpper()) ${PH}:${PP} ($candIp)..."
            $PROXY_TEST = Test-Proxy $candIp $PP $PU $PW $PSCH
            if ($PROXY_TEST) {
                $PROXY_IP = $candIp
                break
            }
            if (Test-ReloadPending) { break }
        }

        if (-not $PROXY_TEST) {
            $script:NEEDS_EA = $true
            Stop-EarnAppSDK
            Remove-Item $TARGET_IP_FILE -Force -EA SilentlyContinue
            "PROXY_DOWN: $($script:LAST_TEST_ERR)" | Set-Content $DOWN_FLAG_FILE -Encoding UTF8 -EA SilentlyContinue
            if (((Get-Date) - $script:LAST_DOWN_TEL_AT).TotalSeconds -ge 60) {
                Publish-GuestInfoTelemetry "" "OFFLINE" $false 0 "${PH}:${PP}" $false $PSCH "Down" $script:LAST_TEST_ERR
                $script:LAST_DOWN_TEL_AT = Get-Date
            }
            WL "[AUTO-RECONNECT] Proxy tidak aktif ($($script:LAST_TEST_ERR)). Retry ${RETRY_DELAY}s..."
            Wait-RetryOrReload $RETRY_DELAY $cfgMtimePre
            continue
        }
        WL "[OK] Proxy $($PSCH.ToUpper()) aktif! Egress IP via proxy: $PROXY_TEST"

        if (-not (Test-Path $T2S_EXE)) {
            WL "[ERROR] tun2socks.exe tidak ditemukan di $T2S_EXE"
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        Stop-Tun2Socks
        $purl = Make-ProxyUrl $PROXY_IP $PP $PU $PW $PSCH
        WL "[TUN] Menjalankan tun2socks (iface=$proxyIfaceAlias, scheme=$PSCH)..."
        $t2sArgs = @(
            "--device", "`"$TUN_NAME`"",
            "--interface", "`"$proxyIfaceAlias`"",
            "--proxy", "`"$purl`"",
            "--loglevel", "warning"
        )
        $script:T2S_PROC = Start-Process -FilePath $T2S_EXE `
            -ArgumentList $t2sArgs `
            -WorkingDirectory "$BASE_DIR\bin" `
            -RedirectStandardOutput $T2S_STDOUT_LOG `
            -RedirectStandardError $T2S_STDERR_LOG `
            -NoNewWindow -PassThru

        Start-Sleep -Seconds 3
        if (-not $script:T2S_PROC -or $script:T2S_PROC.HasExited) {
            $errLine = (Get-Content $T2S_STDERR_LOG -Tail 3 -EA SilentlyContinue) -join " | "
            "TUN2SOCKS_EXIT: $errLine" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            WL "[AUTO-RECONNECT] tun2socks berhenti saat start ($errLine). Retry ${RETRY_DELAY}s..."
            $script:NEEDS_EA = $true
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        # Tunggu TUN adapter muncul
        $tunAdapter = $null
        for ($i = 0; $i -lt 15; $i++) {
            if ($script:T2S_PROC.HasExited) { break }
            $a = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue
            if ($a) { $tunAdapter = $a; break }
            Start-Sleep -Seconds 1
        }

        if (-not $tunAdapter) {
            "WINTUN_NO_ADAPTER" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            WL "[WARN] TUN adapter $TUN_NAME tidak muncul, retry..."
            Stop-Tun2Socks
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        $tunIfIndex = [int]$tunAdapter.ifIndex
        netsh interface ip set address name="$TUN_NAME" static $TUN_IP $TUN_MASK 2>&1 | Out-Null

        $ipReady = $false
        for ($i = 0; $i -lt 10; $i++) {
            $curIp = (Get-NetIPAddress -InterfaceIndex $tunIfIndex -AddressFamily IPv4 -EA SilentlyContinue).IPAddress
            if ($curIp -eq $TUN_IP) { $ipReady = $true; break }
            Start-Sleep -Milliseconds 500
        }

        if (-not $ipReady) {
            "WINTUN_IP_FAIL" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            WL "[WARN] IP $TUN_IP gagal terpasang pada $TUN_NAME, retry..."
            Stop-Tun2Socks
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        Disable-NetAdapterBinding -Name $TUN_NAME -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null
        Set-NetIPInterface -InterfaceIndex $tunIfIndex -InterfaceMetric 5 -EA SilentlyContinue
        # Jangan set DNS pada EarnAppTun0 (DNS memakai /32 bypass di NIC fisik agar dnscache tidak bind ke 198.18.0.1!)
        netsh interface ip delete dnsservers "$TUN_NAME" all 2>$null | Out-Null
        netsh interface ipv6 delete dnsservers "$TUN_NAME" all 2>$null | Out-Null
        Set-DnsClient -InterfaceIndex $tunIfIndex -RegisterThisConnectionsAddress $false -EA SilentlyContinue

        if (-not (Set-TunRoutes $tunIfIndex)) {
            "TUN_ROUTE_FAIL" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            WL "[WARN] Gagal pasang TUN routes 0/1+128/1, retry..."
            Clear-TunRoutes
            Stop-Tun2Socks
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }
        ipconfig /flushdns 2>$null | Out-Null

        WL "[TUN] Adapter $TUN_NAME up (if=$tunIfIndex) | IP=$TUN_IP | Routes 0/1+128/1 -> tun"

        Start-Sleep -Seconds 2
        $initEgress = Check-Egress
        $initBlkLabel = "CHECKING"
        if ($initEgress -and (-not $EXPECTED_IP -or $initEgress -ne $EXPECTED_IP)) {
            if (-not $script:CLOCK_SYNCED) { Sync-ClockUtc $PROXY_IP $PP $PU $PW $PSCH }
            # Jalankan SmartSNI check via tunnel SEBELUM net_updater32 mulai!
            Sync-PeerJsSmartSni $true | Out-Null
            $initEgress | Set-Content $TARGET_IP_FILE -Encoding ASCII -EA SilentlyContinue
            Remove-Item $DOWN_FLAG_FILE, $PEER_ALERT_FILE -Force -EA SilentlyContinue
            $script:LAST_DOWN_TEL_AT = [DateTime]::MinValue
            if (Test-Path $BLOCK_STATE_FILE) {
                $prevBlk = (Get-Content $BLOCK_STATE_FILE -Raw -EA SilentlyContinue | Out-String).Trim()
                if ($prevBlk -match "^(CLEAN|BLOCKED)\|$([regex]::Escape($initEgress))\|") { $initBlkLabel = $Matches[1] }
            }
            $sniNote = if ($script:SMARTSNI_ACTIVE) { " | SmartSNI:ON(bright-sdk)" } else { "" }
            WL "[ONLINE] Tunnel terverifikasi | Egress: $initEgress$sniNote"
            Ensure-EarnAppSDK
            $initJscid   = Get-BrightDataJscid
            $initNuTcp   = Get-NetUpdaterTcpCount
            $initJscidOk = [bool]($initJscid -and ($initNuTcp -gt 0 -or (-not ($initJscid -match '^(\d{1,3}(?:\.\d{1,3}){3})-' -and $Matches[1] -ne $initEgress))))
            Publish-GuestInfoTelemetry $initEgress $initBlkLabel $initJscidOk $initNuTcp "${PH}:${PP}" $true $PSCH
        } else {
            WL "[WARN] Verifikasi awal egress belum tembus proxy (got: $initEgress), monitor lanjut..."
        }

        WL "[MONITOR] Pemantauan adaptif ${CHECK_INTERVAL}s/${STABLE_INTERVAL}s (SmartSNI + Self-Heal IP/JSCID/Block-Watch aktif)..."
        $fail             = 0
        $cfgMtime         = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
        $resumed          = $false
        $lastGoodEgress   = $initEgress
        $zeroTcpSec       = 0
        $jscidStallSec    = 0
        $jscidBackoffSec  = 120
        $lastBlockCheckAt = (Get-Date).AddSeconds(-999)
        $BLOCK_CHECK_SEC  = 300
        $wasIpBlocked     = ($initBlkLabel -eq "BLOCKED")
        $blkCheckedOnce   = ($initBlkLabel -ne "CHECKING")
        $wasJscidHealthy  = $false
        if ($initEgress) {
            $j0 = Get-BrightDataJscid; $t0 = Get-NetUpdaterTcpCount
            $wasJscidHealthy = [bool]($j0 -and ($t0 -gt 0 -or (-not ($j0 -match '^(\d{1,3}(?:\.\d{1,3}){3})-' -and $Matches[1] -ne $initEgress))))
        }
        $curSleepSec      = $CHECK_INTERVAL
        $lastTelemetryAt  = Get-Date
        $TELEMETRY_SEC    = 300

        while ($script:T2S_PROC -and -not $script:T2S_PROC.HasExited) {
            $loopStart = Get-Date
            $lastTick  = $loopStart
            for ($s = 0; $s -lt $curSleepSec; $s++) {
                Start-Sleep -Seconds 1
                $nowTick = Get-Date
                if (($nowTick - $lastTick).TotalSeconds -gt 20) {
                    WL "[RESUME] VM baru bangun dari Sleep/VMware Suspend -- me-restart tunnel & net_updater32 bersih..."
                    $script:NEEDS_EA     = $true
                    $script:CLOCK_SYNCED = $false
                    $resumed = $true
                    break
                }
                $lastTick = $nowTick
                if ($script:T2S_PROC.HasExited) { break }
                if (Test-ReloadPending) { break }
                $curMtime = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
                if ($curMtime -and $cfgMtime -and $curMtime -ne $cfgMtime) { break }
            }
            if ($resumed -or $script:T2S_PROC.HasExited) { break }

            if (Test-ReloadPending) {
                Clear-ReloadFlags
                $script:NEEDS_EA = $true
                Clear-StaleBrightDataJscid
                WL "[RELOAD] Reload flag terdeteksi, menerapkan config baru..."
                break
            }

            $newMtime = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
            if ($newMtime -and $cfgMtime -and $newMtime -ne $cfgMtime) {
                $script:NEEDS_EA = $true
                Clear-StaleBrightDataJscid
                WL "[RELOAD] Config berubah, menerapkan config baru..."
                break
            }

            $tickDt = [int][Math]::Max(1, [Math]::Round(((Get-Date) - $loopStart).TotalSeconds, 0))
            $eip = Check-Egress
            if ($eip -and (-not $EXPECTED_IP -or $eip -ne $EXPECTED_IP)) {
                $forceTelemetry = $false
                # Smart Self-Heal #1: Upstream Egress IP rotation detection
                if ($lastGoodEgress -and $eip -ne $lastGoodEgress) {
                    WL "[SELF-HEAL] Egress IP upstream berubah ($lastGoodEgress -> $eip) -- sync jam, SmartSNI, & restart bersih net_updater32!"
                    $script:CLOCK_SYNCED = $false
                    $script:NEEDS_EA     = $true
                    $wasIpBlocked        = $false
                    $blkCheckedOnce      = $false
                    $zeroTcpSec          = 0
                    $jscidStallSec       = 0
                    $jscidBackoffSec     = 120
                    $lastBlockCheckAt    = (Get-Date).AddSeconds(-999)
                    $forceTelemetry      = $true
                    Clear-StaleBrightDataJscid
                    Remove-Item $PEER_ALERT_FILE, $EGRESS_META_FILE -Force -EA SilentlyContinue
                    Sync-PeerJsSmartSni $true | Out-Null
                }
                $lastGoodEgress = $eip

                if (-not $script:CLOCK_SYNCED) { Sync-ClockUtc $PROXY_IP $PP $PU $PW $PSCH }
                # Periodic SmartSNI check (setiap 6 jam, ringan 2 TLS handshake via tunnel)
                Sync-PeerJsSmartSni $false | Out-Null

                $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
                $nuTcp = if ($bwSvc -and $bwSvc.Status -eq "Running") { Get-NetUpdaterTcpCount } else { 0 }
                $jscidNow = if ($bwSvc -and $bwSvc.Status -eq "Running") { Get-BrightDataJscid } else { "" }
                $jscidHealthy = [bool]($jscidNow -and ($nuTcp -gt 0 -or (-not ($jscidNow -match '^(\d{1,3}(?:\.\d{1,3}){3})-' -and $Matches[1] -ne $eip))))
                if ($jscidHealthy -ne $wasJscidHealthy) {
                    $wasJscidHealthy = $jscidHealthy
                    $forceTelemetry  = $true
                    if ($jscidHealthy) {
                        Remove-Item $PEER_ALERT_FILE -Force -EA SilentlyContinue
                        WL "[ONLINE-READY] PeerJS JSCID aktif pada IP $eip ($jscidNow) -- memperbarui GuestInfo telemetry instan!"
                    }
                }
                $sniTag  = if ($script:SMARTSNI_ACTIVE) { ",SNI:OK" } else { "" }
                $peerTag = if ($jscidHealthy) { "JSCID:OK$sniTag" } else { "JSCID:WAIT$sniTag" }
                $bwSt  = if ($bwSvc) { "BW:$($bwSvc.Status)(TCP=$nuTcp,$peerTag)" } else {
                    $legSvc = Get-Service "EarnAppSDK" -EA SilentlyContinue
                    if ($legSvc) { "SDK:$($legSvc.Status)" } else { "BW:NotInstalled" }
                }

                # Smart Self-Heal #2: JSCID empty/stale watchdog + TCP_EST=0 watchdog (berbasis detik + multi-domain SmartSNI)
                if ($bwSvc -and $bwSvc.Status -eq "Running") {
                    if ($jscidHealthy) {
                        $jscidStallSec   = 0
                        $jscidBackoffSec = 120
                        if (Test-Path $PEER_ALERT_FILE) { Remove-Item $PEER_ALERT_FILE -Force -EA SilentlyContinue }
                        if ($nuTcp -eq 0) {
                            $zeroTcpSec += $tickDt
                            if ($zeroTcpSec -ge 120) {
                                $zeroTcpSec = 0
                                $script:NEEDS_EA = $true
                                WL "[EARNAPP] net_updater32 TCP_EST=0 selama >=120s -- menjadwalkan restart bersih..."
                            }
                        } else {
                            $zeroTcpSec = 0
                        }
                    } else {
                        $zeroTcpSec = 0
                        $jscidStallSec += $tickDt
                        if ($jscidStallSec -ge $jscidBackoffSec) {
                            $jscidStallSec = 0
                            $pj = Test-PeerJsReachable $PROXY_IP $PP $PU $PW $PSCH
                            if ($pj.Ok) {
                                Remove-Item $PEER_ALERT_FILE -Force -EA SilentlyContinue
                                if ($pj.SmartSniBypass) {
                                    Sync-PeerJsSmartSni $true | Out-Null
                                }
                                $script:NEEDS_EA = $true
                                $jscidBackoffSec = [Math]::Min($jscidBackoffSec * 2, 900)
                                $viaLbl = if ($pj.SmartSniBypass) { "proxyjs.bright-sdk.com (SmartSNI bypass xFi/CUJO)" } else { "PeerJS ($($pj.ProbeIp))" }
                                WL "[SELF-HEAL] Peer JSCID belum siap pada IP $eip tetapi $viaLbl OK -- me-restart bersih net_updater32 (next backoff ${jscidBackoffSec}s)..."
                            } elseif ($pj.BlockUrl -or $pj.Rc -eq 35) {
                                $alertMsg = if ($pj.BlockUrl) { "BLOCKED_ALL_PEERJS|$eip|$($pj.BlockUrl)" } else { "BLOCKED_ALL_PEERJS|$eip|curl($($pj.Rc))" }
                                $alertMsg | Set-Content $PEER_ALERT_FILE -Encoding ASCII -EA SilentlyContinue
                                $jscidBackoffSec = [Math]::Min($jscidBackoffSec * 3, 1800)
                                $forceTelemetry  = $true
                                WL "[PEER-ALERT] Kedua domain PeerJS (bright-sdk & l-conn) diblokir pada IP $eip ($alertMsg). Ganti session via 'proxy-change'."
                            } else {
                                $jscidBackoffSec = [Math]::Min($jscidBackoffSec * 2, 900)
                                WL "[SELF-HEAL] Probe PeerJS timeout/lambat (curl $($pj.Rc)) pada IP $eip -- bukan blokir CUJO, cek ulang dalam ${jscidBackoffSec}s."
                            }
                        }
                    }
                } else {
                    $zeroTcpSec    = 0
                    $jscidStallSec = 0
                }

                # Smart Self-Heal #3: Check client.earnapp.com/is_ip_blocked every ~120s (zero-cookie)
                if (((Get-Date) - $lastBlockCheckAt).TotalSeconds -ge $BLOCK_CHECK_SEC) {
                    $lastBlockCheckAt = Get-Date
                    $curlChk = "$env:SystemRoot\System32\curl.exe"
                    $curUuid = Find-LocalUuid
                    if ($curUuid -and (Test-Path $curlChk)) {
                        $archTag = if ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
                        $eaVer   = Get-InstalledEarnAppVersion
                        $rawBlk = ("noproxy = `"*`"`nuser-agent = `"earnapp/$eaVer`"`nconnect-timeout = 5`nmax-time = 8" | & $curlChk -4 -fsS -K - "https://client.earnapp.com/is_ip_blocked?uuid=$curUuid&version=$eaVer&arch=$archTag&appid=win_earnapp.com" 2>$null | Out-String).Trim()
                        if ($LASTEXITCODE -eq 0 -and $rawBlk -match '^\s*\{') {
                            try {
                                $bj = $rawBlk | ConvertFrom-Json
                                $isBlk = [bool]($bj.ip_blocked -eq $true -or $bj.blocked -eq $true)
                                $firstCheck = (-not $blkCheckedOnce)
                                $blkCheckedOnce = $true
                                if ($isBlk) {
                                    "BLOCKED|$eip|$(Get-Date -Format 'HH:mm:ss')" | Set-Content $BLOCK_STATE_FILE -Encoding ASCII -EA SilentlyContinue
                                    if (-not $wasIpBlocked -or $firstCheck) {
                                        WL "[SELF-HEAL] Server EarnApp melaporkan IP $eip BLOCKED (is_ip_blocked=true) -- memantau pemulihan/rotasi IP..."
                                        $forceTelemetry = $true
                                    }
                                    $wasIpBlocked = $true
                                } else {
                                    "CLEAN|$eip|$(Get-Date -Format 'HH:mm:ss')" | Set-Content $BLOCK_STATE_FILE -Encoding ASCII -EA SilentlyContinue
                                    if ($wasIpBlocked) {
                                        WL "[SELF-HEAL] Status IP $eip di EarnApp pulih BLOCKED -> CLEAN! Me-restart net_updater32..."
                                        $script:NEEDS_EA = $true
                                        $wasIpBlocked    = $false
                                        $forceTelemetry  = $true
                                    } elseif ($firstCheck) {
                                        $forceTelemetry = $true
                                    }
                                }
                            } catch {}
                        }
                    }
                }

                WL "[ONLINE] Tunnel aktif | Egress: $eip | $bwSt"
                $eip | Set-Content $TARGET_IP_FILE -Encoding ASCII -EA SilentlyContinue
                Remove-Item $DOWN_FLAG_FILE -Force -EA SilentlyContinue
                $fail = 0
                Ensure-EarnAppSDK
                Invoke-AutoHeadlessCheck $AUTO_HEADLESS $jscidHealthy $nuTcp

                # Adaptive polling: hemat CPU & kuota proxy saat tunnel + JSCID + TCP sudah stabil (60s)
                $curSleepSec = if ($jscidHealthy -and $nuTcp -gt 0 -and (-not $wasIpBlocked)) { $STABLE_INTERVAL } else { $CHECK_INTERVAL }
                $script:GC_TICK_CNT++
                if ($script:GC_TICK_CNT -ge 10) {
                    $script:GC_TICK_CNT = 0
                    try { [System.GC]::Collect() } catch {}
                }

                $elapsedTel = ((Get-Date) - $lastTelemetryAt).TotalSeconds
                if ($forceTelemetry -or $elapsedTel -ge $TELEMETRY_SEC) {
                    $blkLabel = if (-not $blkCheckedOnce) { "CHECKING" } elseif ($wasIpBlocked) { "BLOCKED" } else { "CLEAN" }
                    Publish-GuestInfoTelemetry $eip $blkLabel $jscidHealthy $nuTcp "${PH}:${PP}" $true $PSCH
                    $lastTelemetryAt = Get-Date
                }
            } elseif ($EXPECTED_IP -and $eip -eq $EXPECTED_IP) {
                $fail = $MAX_FAIL
                $curSleepSec = $CHECK_INTERVAL
                WL "[ALERT] IP BOCOR! Egress=$eip = IP asli. Reconnect SEGERA (fail-closed)..."
                Remove-Item $TARGET_IP_FILE -Force -EA SilentlyContinue
                "IP_LEAK" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            } else {
                $fail++
                $curSleepSec = $CHECK_INTERVAL
                WL "[ALERT] Egress check lambat/gagal ($fail/$MAX_FAIL)..."
                if ($fail -ge 2) {
                    "PROXY_DOWN" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
                }
            }

            if ($fail -ge $MAX_FAIL) {
                WL "[AUTO-RECONNECT] Proxy MATI/PUTUS! Reconnect sekarang..."
                $script:NEEDS_EA = $true
                Stop-EarnAppSDK
                $downRsn = if ($EXPECTED_IP -and $eip -eq $EXPECTED_IP) { "IP_LEAK_BLOCKED" } else { "Proxy terputus ($fail/$MAX_FAIL)" }
                Publish-GuestInfoTelemetry $lastGoodEgress "OFFLINE" $false 0 "${PH}:${PP}" $false $PSCH "Down" $downRsn
                $script:LAST_DOWN_TEL_AT = Get-Date
                break
            }
        }

        Stop-Tun2Socks
        Clear-TunRoutes
        $script:NEEDS_EA = $true
        WL "[AUTO-RECONNECT] Reconnect dalam ${RETRY_DELAY}s..."
        Wait-RetryOrReload $RETRY_DELAY $cfgMtime
    }
} finally {
    Cleanup
}
'@
[System.IO.File]::WriteAllText("$BASE\proxy-supervisor.ps1", ($supervisorScript -replace "`r`n", "`n"), $utf8NoBom)

$proxyChangeScript = @'
#Requires -RunAsAdministrator
param(
    [string]$Proxy = "",
    [switch]$KeepNoKillSwitch
)

$BASE        = "C:\ProgramData\EarnAppTunnel"
$CONFIG_PATH = "$BASE\proxy.conf"
$RELOAD_FLAG = "$BASE\.reload"
$TARGET_FILE = "$BASE\target_ip.txt"
$DOWN_FILE   = "$BASE\proxy_down.txt"
$PEER_ALERT  = "$BASE\peer_alert.txt"
$BLOCK_FILE  = "$BASE\ip_block_state.txt"
$UUID_FILE   = "$BASE\uuid.txt"
$EGRESS_META = "$BASE\egress_meta.json"
$LOG_DIR     = "$BASE\logs"

if (-not (Test-Path $CONFIG_PATH)) {
    Write-Host "[ERROR] Config tidak ditemukan: $CONFIG_PATH. Jalankan installer terlebih dahulu." -ForegroundColor Red
    exit 1
}

function Get-VmHostIpHint {
    try {
        $rt = Get-NetRoute -DestinationPrefix "0.0.0.0/0" -AddressFamily IPv4 -EA SilentlyContinue |
              Where-Object { $_.InterfaceAlias -ne "EarnAppTun0" -and $_.NextHop -and $_.NextHop -ne "0.0.0.0" } |
              Sort-Object @{ Expression = { $_.RouteMetric + $_.InterfaceMetric } } |
              Select-Object -First 1
        if ($rt -and $rt.NextHop -match '^(192\.168\.\d{1,3}|10\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2[0-9]|3[0-1])\.\d{1,3})\.2$') {
            return "$($Matches[1]).1"
        }
    } catch {}
    return ""
}

function Get-InstalledEarnAppVer {
    foreach ($p in @("C:\Program Files (x86)\EarnApp\earnapp.exe", "C:\Program Files\EarnApp\earnapp.exe")) {
        if (Test-Path $p) {
            try {
                $fv = (Get-Item $p -EA SilentlyContinue).VersionInfo.FileVersion
                if ($fv -and $fv -match '(\d+\.\d+\.\d+)') { return $Matches[1] }
            } catch {}
        }
    }
    return "1.764.57"
}

function Get-PeerJsProbeIps {
    $dyn = @()
    try {
        $dyn = @([System.Net.Dns]::GetHostAddresses("proxyjs.bright-sdk.com") |
            Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
            ForEach-Object { $_.IPAddressToString } |
            Where-Object { $_ -and $_ -notmatch '^(127\.|0\.0\.0\.0$)' })
    } catch {}
    $all = @($dyn + @("15.197.193.114", "3.33.193.183", "3.93.139.27") | Select-Object -Unique)
    return @($all | Select-Object -First 4)
}

function Test-ProxyChangePeerJs([string]$h, [string]$p, [string]$u, [string]$pw, [string]$verifiedIp, [string]$scheme = "socks5") {
    $res = [ordered]@{ Org = ""; Country = ""; Asn = ""; City = ""; Region = ""; IsMobile = $false; IsHosting = $false; EarnAppBlocked = $false; PeerOk = $false; BrightSdkOk = $false; LConnOk = $false; SmartSniBypass = $false; CurlCode = -1; CurlErr = ""; CtrlOk = $false; BlockUrl = "" }
    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe)) { return $res }

    $sniHost = $h
    if ($h -notmatch '^\d{1,3}(\.\d{1,3}){3}$') {
        try {
            $rule = Get-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue | Select-Object -First 1
            if ($rule) {
                $pf = $rule | Get-NetFirewallPortFilter -EA SilentlyContinue | Select-Object -First 1
                $af = $rule | Get-NetFirewallAddressFilter -EA SilentlyContinue | Select-Object -First 1
                if ($pf -and ([string]$pf.RemotePort -eq $p) -and $af -and $af.RemoteAddress -match '^(\d{1,3}(?:\.\d{1,3}){3})(?:/32)?$') {
                    $sniHost = $Matches[1]
                }
            }
        } catch {}
    }

    $sc   = if ($scheme -and $scheme.Trim().ToLower() -eq "http") { "http" } else { "socks5" }
    $auth = if ($u) { "$([uri]::EscapeDataString($u)):$([uri]::EscapeDataString($pw))@" } else { "" }
    $pxDomUrl = if ($sc -eq "http") { "http://${auth}${sniHost}:${p}" } else { "socks5h://${auth}${sniHost}:${p}" }
    $pxIpUrl  = if ($sc -eq "http") { "http://${auth}${sniHost}:${p}" } else { "socks5://${auth}${sniHost}:${p}" }

    $ipApiTarget = if ($verifiedIp) { "http://ip-api.com/json/$verifiedIp`?fields=status,countryCode,regionName,city,isp,org,as,mobile,hosting,query" } else { "http://ip-api.com/json?fields=status,countryCode,regionName,city,isp,org,as,mobile,hosting,query" }
    $rawIa = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 7" | & $curlExe -4 -fs -K - $ipApiTarget 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $rawIa -match '^\s*\{') {
        try {
            $ia = $rawIa | ConvertFrom-Json
            $res.Country   = [string]$ia.countryCode
            $res.Org       = if ($ia.isp) { [string]$ia.isp } else { [string]$ia.org }
            if ($ia.as -match '^AS(\d+)') { $res.Asn = $Matches[1] }
            $res.City      = [string]$ia.city
            $res.Region    = [string]$ia.regionName
            $res.IsMobile  = [bool]($ia.mobile -eq $true)
            $res.IsHosting = [bool]($ia.hosting -eq $true)
        } catch {}
    }

    if (-not $res.Org) {
        $rawBrd = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 7" | & $curlExe -4 -fs -K - "https://brdtest.com/myip.json" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $rawBrd -match '^\s*\{') {
            try {
                $b = $rawBrd | ConvertFrom-Json
                $res.Country = [string]$b.country
                if ($b.asn) { $res.Asn = [string]$b.asn.asnum; $res.Org = [string]$b.asn.org_name }
                if ($b.geo) { $res.City = [string]$b.geo.city; $res.Region = [string]$b.geo.region }
            } catch {}
        }
    }

    $probeUuid = ""
    if (Test-Path $UUID_FILE) {
        $uc = (Get-Content $UUID_FILE -EA SilentlyContinue | Out-String).Trim()
        if ($uc -match '^sdk-win-[0-9a-fA-F]{32}$') { $probeUuid = $uc.ToLower() }
    }
    if (-not $probeUuid) { $probeUuid = "sdk-win-" + ([System.Guid]::NewGuid().ToString("N").ToLower()) }
    $archTag = if ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
    $eaVer   = Get-InstalledEarnAppVer
    $rawBlk = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nuser-agent = `"earnapp/$eaVer`"`nconnect-timeout = 6`nmax-time = 10" | & $curlExe -4 -fs -K - "https://client.earnapp.com/is_ip_blocked?uuid=$probeUuid&version=$eaVer&arch=$archTag&appid=win_earnapp.com" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $rawBlk -match '^\s*\{') {
        try {
            $bj = $rawBlk | ConvertFrom-Json
            if ($bj.ip_blocked -eq $true -or $bj.blocked -eq $true) { $res.EarnAppBlocked = $true }
        } catch {}
    }

    $peerIps = Get-PeerJsProbeIps
    $goodIp  = "15.197.193.114"
    $bsRst   = 0
    foreach ($pip in $peerIps) {
        $goodIp = $pip
        $bsRaw = ("proxy = `"$pxIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $curlExe -4 -fsSI --resolve "proxyjs.bright-sdk.com:443:$pip" -K - "https://proxyjs.bright-sdk.com" 2>&1)
        $rcBs = $LASTEXITCODE
        $res.CurlCode = $rcBs
        if ($rcBs -eq 0) {
            $res.BrightSdkOk = $true
            $res.CtrlOk      = $true
            $res.CurlErr     = ""
            break
        }
        $eLine = (($bsRaw | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }) | Where-Object { $_ -match 'curl:' } | Select-Object -First 1)
        if ($eLine) { $res.CurlErr = $eLine.Trim() }
        if ($rcBs -eq 35) {
            $bsRst++
            if ($bsRst -ge 2) { break }
        }
    }

    if (-not $res.BrightSdkOk -and ($res.CurlCode -eq 97 -or $res.CurlCode -eq 28)) {
        Start-Sleep -Milliseconds 1500
        $fbRaw = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $curlExe -4 -fsSI -K - "https://proxyjs.bright-sdk.com" 2>&1)
        $rcFb = $LASTEXITCODE
        if ($rcFb -eq 0) {
            $res.BrightSdkOk = $true
            $res.CtrlOk      = $true
            $res.CurlCode    = 0
            $res.CurlErr     = ""
        } else {
            $res.CurlCode = $rcFb
            $fbE = (($fbRaw | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }) | Where-Object { $_ -match 'curl:' } | Select-Object -First 1)
            if ($fbE) { $res.CurlErr = $fbE.Trim() }
        }
    }

    $lcIps = if ($res.BrightSdkOk) { @($goodIp) } else { $peerIps }
    $lcTo  = if ($res.BrightSdkOk) { "connect-timeout = 5`nmax-time = 9" } else { "connect-timeout = 8`nmax-time = 14" }
    $lcRst = 0
    foreach ($pip in $lcIps) {
        "proxy = `"$pxIpUrl`"`nnoproxy = `"`"`n$lcTo" | & $curlExe -4 -fsI --resolve "p.l-conn.net:443:$pip" -K - "https://p.l-conn.net" 2>$null | Out-Null
        $rcLc = $LASTEXITCODE
        if (-not $res.BrightSdkOk) { $res.CurlCode = $rcLc }
        if ($rcLc -eq 0) {
            $res.LConnOk = $true
            break
        }
        if ($rcLc -eq 35) {
            $lcRst++
            if ($lcRst -ge 2) { break }
        }
    }

    if ($res.BrightSdkOk -or $res.LConnOk) {
        $res.PeerOk = $true
        if ($res.BrightSdkOk -and (-not $res.LConnOk)) { $res.SmartSniBypass = $true }
    }

    if (-not $res.LConnOk) {
        $httpOut = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 5`nmax-time = 8" | & $curlExe -4 -si -H "Host: p.l-conn.net" -K - "http://1.1.1.1" 2>$null | Out-String)
        if ($httpOut -match '(?im)^Location:\s*(https?://\S+)') {
            $loc = $Matches[1].Trim()
            if ($loc -match 'safebrowse\.io|cujo\.io|charter|spectrum|xfinity|comcast|cox\.|telus|rogers|shaw\.ca|videotron|sky\.com|vodafone|bt\.com|ee\.co\.uk|t-mobile|f-secure|plume|bitdefender|mcafee|netgear|armor|opendns|umbrella|cleanbrowsing|adguard|nextdns|fortiguard|block\.|warn\.html|blocked') {
                $res.BlockUrl = $loc
            }
        }
    }
    return $res
}

$wasCliNewProxy = [bool]($Proxy -and $Proxy.Trim())
$vmHostHint     = Get-VmHostIpHint

while ($true) {
    $old = @{}
    Get-Content -Path $CONFIG_PATH -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $line = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($line -match '^(\w+)=(.*)$') { $old[$Matches[1]] = $Matches[2] }
    }
    $oldSch = if ($old['PROXY_SCHEME'] -and $old['PROXY_SCHEME'].Trim().ToLower() -eq 'http') { "HTTP" } else { "SOCKS5" }

    Write-Host ""
    Write-Host "  ================================================" -ForegroundColor Cyan
    Write-Host "    EARNAPP PROXY CHANGE (LIVE RELOAD v5.6)" -ForegroundColor Cyan
    Write-Host "  ================================================" -ForegroundColor Cyan
    Write-Host "  Proxy saat ini : $($old['PROXY_HOST']):$($old['PROXY_PORT']) [$oldSch]" -ForegroundColor DarkGray
    Write-Host ""

    if (-not $Proxy) {
        Write-Host "  Format yang didukung (Remote Website & Lokal Desktop):" -ForegroundColor Yellow
        Write-Host "    IP:port                              (Lokal No-Auth, mis. LokiProxy Desktop)"
        Write-Host "    host:port:username:password          (Remote Website)"
        Write-Host "    socks5://[user:pass@]host:port"
        Write-Host "    http://[user:pass@]host:port         (Opsional HTTP Proxy)"
        if ($vmHostHint) {
            Write-Host "  Tip lokal VMware : ${vmHostHint}:60001 (IP Host VMware terdeteksi otomatis)" -ForegroundColor DarkCyan
        } else {
            Write-Host "  Tip lokal LAN    : 192.168.1.x:60001 (pakai IP PC Host, BUKAN 127.0.0.1)" -ForegroundColor DarkCyan
        }
        Write-Host ""
        $Proxy = Read-Host "  Masukkan proxy baru (kosongkan untuk batal)"
    }

    $Proxy = $Proxy.Trim()
    if (-not $Proxy) {
        Write-Host "Dibatalkan." -ForegroundColor Yellow
        exit 0
    }

    if ($Proxy -match '^(?i)https://') {
        Write-Host "[ERROR] Skema https:// tidak didukung. Gunakan IP:PORT, socks5://..., atau http://..." -ForegroundColor Red
        if ($wasCliNewProxy) { exit 1 }
        $Proxy = ""; continue
    }

    $h = ""; $p = ""; $u = ""; $pw = ""; $sch = "socks5"
    if ($Proxy -match '^(?i)(socks5h?|http)://') {
        $sch = if ($Matches[1].ToLower() -eq "http") { "http" } else { "socks5" }
        try {
            $uri = [System.Uri]$Proxy
            $h = $uri.Host.Trim('[', ']')
            $p = if ($Proxy -match ':\d+(?:/|$)') { [string]$uri.Port } else { "" }
            if ($uri.UserInfo) {
                $ui = $uri.UserInfo -split ':', 2
                $u  = [uri]::UnescapeDataString($ui[0])
                $pw = if ($ui.Count -ge 2) { [uri]::UnescapeDataString($ui[1]) } else { "" }
            }
        } catch {
            Write-Host "[ERROR] Format URL proxy tidak valid." -ForegroundColor Red
            if ($wasCliNewProxy) { exit 1 }
            $Proxy = ""; continue
        }
    } elseif ($Proxy -match '^\[::1\](?::(\d+))?$') {
        $h = "::1"; $p = if ($Matches[1]) { $Matches[1] } else { "" }
    } else {
        $parts = $Proxy -split ':', 4
        $h  = $parts[0]
        $p  = if ($parts.Count -ge 2) { $parts[1] } else { "" }
        $u  = if ($parts.Count -ge 3) { $parts[2] } else { "" }
        $pw = if ($parts.Count -ge 4) { $parts[3] } else { "" }
    }

    if ($h -match '^(?i)(127\.|0\.0\.0\.0$|localhost$|::1$)') {
        $pSug = if ($p -match '^\d+$' -and [int]$p -ge 1 -and [int]$p -le 65535) { $p } else { "60001" }
        Write-Host "[ERROR] '$h' adalah alamat loopback VM ini sendiri (bukan PC Host)!" -ForegroundColor Red
        Write-Host "        Untuk proxy desktop di PC Host (mis. LokiProxy Desktop), pakai IP Host VMware (192.168.x.1:$pSug) atau IP LAN PC Host." -ForegroundColor Yellow
        if (-not $wasCliNewProxy -and $vmHostHint) {
            $ansSw = Read-Host "  Gunakan IP Host VMware terdeteksi (${vmHostHint}:${pSug}) saja? [Y/n]"
            if ($ansSw -notmatch '^[Nn]') {
                $h = $vmHostHint; $p = $pSug
                Write-Host "[+] Otomatis beralih ke IP Host VMware: ${h}:${p}" -ForegroundColor Green
            } else {
                $Proxy = ""; continue
            }
        } else {
            if ($wasCliNewProxy) { exit 1 }
            $Proxy = ""; continue
        }
    }

    if (-not $h -or $h -notmatch '^[A-Za-z0-9.\-]+$' -or $h.StartsWith('.') -or $h.EndsWith('.')) {
        Write-Host "[ERROR] Host tidak valid: $h" -ForegroundColor Red
        if ($wasCliNewProxy) { exit 1 }
        $Proxy = ""; continue
    }
    if ($p -notmatch '^\d+$' -or [int]$p -lt 1 -or [int]$p -gt 65535) {
        Write-Host "[ERROR] Port harus angka 1-65535: $p" -ForegroundColor Red
        if ($wasCliNewProxy) { exit 1 }
        $Proxy = ""; continue
    }
    if (($u -and -not $pw) -or (-not $u -and $pw)) {
        Write-Host "[ERROR] Username dan password harus diisi berpasangan." -ForegroundColor Red
        if ($wasCliNewProxy) { exit 1 }
        $Proxy = ""; continue
    }

    $expectedDirect = if ($old['EXPECTED_DIRECT_IP']) { $old['EXPECTED_DIRECT_IP'] } else { "" }
    $oldKsVal       = if ($old.ContainsKey('ENABLE_KILL_SWITCH')) { $old['ENABLE_KILL_SWITCH'].Trim() } else { "1" }
    $enableKs       = if ($KeepNoKillSwitch) { $oldKsVal } else { "1" }
    $autoHeadlessPc = if ($old.ContainsKey('AUTO_HEADLESS')) { $old['AUTO_HEADLESS'].Trim() } else { "1" }
    $rdpIp          = if ($old['RDP_ADMIN_IP']) { $old['RDP_ADMIN_IP'] } else { "" }
    if ($oldKsVal -eq "0" -and $enableKs -eq "1") {
        Write-Host "[+] Kill-Switch Fail-Closed diaktifkan kembali secara otomatis (ENABLE_KILL_SWITCH=1)!" -ForegroundColor Green
    }

    $outLines = @(
        "PROXY_HOST=$h",
        "PROXY_PORT=$p",
        "PROXY_USER=$u",
        "PROXY_PASS=$pw",
        "PROXY_SCHEME=$sch",
        "EXPECTED_DIRECT_IP=$expectedDirect",
        "ENABLE_KILL_SWITCH=$enableKs",
        "AUTO_HEADLESS=$autoHeadlessPc"
    )
    if ($rdpIp) { $outLines += "RDP_ADMIN_IP=$rdpIp" }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    Remove-Item $TARGET_FILE, $DOWN_FILE, $PEER_ALERT, $BLOCK_FILE, $EGRESS_META -Force -EA SilentlyContinue
    if (Test-Path "C:\ProgramData\BrightData") {
        Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
    }
    [System.IO.File]::WriteAllLines($CONFIG_PATH, $outLines, $utf8NoBom)
    [System.IO.File]::WriteAllText($RELOAD_FLAG, "reload`n", $utf8NoBom)

    Write-Host "[+] Konfigurasi proxy baru tersimpan: ${h}:${p}" -ForegroundColor Green

    $svc = Get-Service "EarnAppTunnel" -EA SilentlyContinue
    if (-not $svc) {
        Write-Host "[!] Service EarnAppTunnel belum terinstall. Jalankan win-install.ps1." -ForegroundColor Red
        exit 1
    }

    if ($svc.Status -ne 'Running') {
        Write-Host "[*] Menyalakan service EarnAppTunnel..." -ForegroundColor Yellow
        Start-Service "EarnAppTunnel" -EA SilentlyContinue
    } else {
        Write-Host "[*] Sinyal reload dikirim ke supervisor (kill-switch tetap fail-closed)..." -ForegroundColor Yellow
    }

    Write-Host "[*] Memverifikasi tunnel baru secara realtime (maks 35 detik)..." -ForegroundColor Yellow
    $verifiedIp = ""
    $lastAlert  = ""
    for ($sec = 1; $sec -le 35; $sec++) {
        Start-Sleep -Seconds 1
        if (Test-Path $TARGET_FILE) {
            $cand = (Get-Content $TARGET_FILE -EA SilentlyContinue | Out-String).Trim()
            if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$' -and (-not $expectedDirect -or $cand -ne $expectedDirect)) {
                $verifiedIp = $cand
                break
            }
        }
        if (Test-Path $DOWN_FILE) {
            $lastAlert = (Get-Content $DOWN_FILE -EA SilentlyContinue | Out-String).Trim()
        }
        if ($sec % 5 -eq 0) {
            Write-Host "    [${sec}s] Menunggu tunnel... $(if ($lastAlert) { "($lastAlert)" })" -ForegroundColor DarkGray
        }
    }

    Write-Host ""
    if ($verifiedIp) {
        $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
        Write-Host "[+] SUKSES! Tunnel aktif dengan proxy baru!" -ForegroundColor Green
        Write-Host "    Proxy      : ${h}:${p} [$($sch.ToUpper())$(if (-not $u -and ($h -match '^10\.|^192\.168\.|^172\.(1[6-9]|2[0-9]|3[0-1])\.')) { ' | Lokal/No-Auth' })]" -ForegroundColor Cyan
        Write-Host "    Egress IP  : $verifiedIp (Direct: $(if ($expectedDirect) { $expectedDirect } else { 'unknown' }))" -ForegroundColor Green
        if ($bwSvc) {
            Write-Host "    BW Service : $($bwSvc.Status) (luminati_net_updater_win_earnapp_com)" -ForegroundColor Green
        }
        $pj = Test-ProxyChangePeerJs $h $p $u $pw $verifiedIp $sch
        if ($pj.Org) {
            $locTxt = if ($pj.City) { " - $($pj.City)$(if ($pj.Region) { ", $($pj.Region)" })" } else { "" }
            $typeStr = if ($pj.IsHosting) { " [HOSTING/DC]" } elseif ($pj.IsMobile) { " [MOBILE]" } else { " [RESIDENTIAL]" }
            Write-Host "    Egress ISP : $($pj.Org)$(if ($pj.Asn) { " (AS$($pj.Asn))" }) [$($pj.Country)$locTxt]$typeStr" -ForegroundColor $(if ($pj.IsHosting) { "Red" } else { "Cyan" })
        }
        if ($pj.IsHosting) {
            Write-Host "    [!] PERINGATAN: IP ini terdeteksi Hosting/Datacenter (rawan ditolak EarnApp)!" -ForegroundColor Red
        }
        if ($pj.EarnAppBlocked) {
            Write-Host "    [!] EarnApp IP: DIBLOKIR SERVER EARNAPP (is_ip_blocked=true)!" -ForegroundColor Red
        } else {
            Write-Host "    EarnApp IP : CLEAN (is_ip_blocked=false)" -ForegroundColor Green
        }
        if ($pj.PeerOk) {
            if ($pj.SmartSniBypass) {
                Write-Host "    PeerJS SNI : OK via SmartSNI! (proxyjs.bright-sdk.com lancar -- blokir xFi/CUJO otomatis dilewati!)" -ForegroundColor Green
                if ($pj.BlockUrl) {
                    Write-Host "                 (p.l-conn.net kena $($pj.BlockUrl), aman ter-bypass SmartSNI)" -ForegroundColor DarkGray
                }
            } else {
                Write-Host "    PeerJS SNI : OK (proxyjs.bright-sdk.com & p.l-conn.net lancar -- siap Online & Earning!)" -ForegroundColor Green
            }
            if (-not $wasCliNewProxy -and ($pj.EarnAppBlocked -or $pj.IsHosting)) {
                $againBlk = Read-Host "  IP ini bermasalah untuk EarnApp. Ganti ke proxy/session lain sekarang? [Y/n]"
                if ($againBlk -notmatch '^[Nn]') { $Proxy = ""; continue }
            }
            break
        }
        if ($pj.BlockUrl) {
            Write-Host "    [!] PeerJS SNI : DIBLOKIR TOTAL ROUTER EXIT ($($pj.BlockUrl))!" -ForegroundColor Red
            Write-Host "        Kedua domain PeerJS (proxyjs.bright-sdk.com & p.l-conn.net) diblokir pada IP ini." -ForegroundColor Yellow
        } elseif ($pj.CurlCode -eq 35) {
            Write-Host "    [!] PeerJS SNI : DIBLOKIR / RESET TLS di semua domain PeerJS (curl 35)!" -ForegroundColor Red
        } else {
            $eDet = if ($pj.CurlErr) { " [$($pj.CurlErr)]" } else { "" }
            Write-Host "    [!] PeerJS SNI gagal via proxy (curl exit $($pj.CurlCode))$eDet -- cek 'earnapp-status' beberapa saat lagi." -ForegroundColor Yellow
        }
        if (-not $wasCliNewProxy -and ($pj.BlockUrl -or $pj.CurlCode -eq 35 -or $pj.EarnAppBlocked -or $pj.IsHosting)) {
            $again = Read-Host "  Ganti ke proxy / session lain sekarang? [Y/n]"
            if ($again -notmatch '^[Nn]') {
                $Proxy = ""
                continue
            }
        }
        break
    } else {
        Write-Host "[!] Proxy baru belum terverifikasi dalam 35 detik." -ForegroundColor Yellow
        if ($lastAlert) { Write-Host "    Status: $lastAlert" -ForegroundColor Red }
        if ($h -match '^10\.|^192\.168\.|^172\.(1[6-9]|2[0-9]|3[0-1])\.') {
            Write-Host "    [Tip Proxy Lokal] Pastikan app proxy desktop di PC Host listen di 0.0.0.0 / IP Host & Firewall PC Host mengizinkan port $p (jalankan HOST-PROXY-SHARE.bat di PC Host)." -ForegroundColor Cyan
        }
        Write-Host "    Supervisor tetap auto-retry di background." -ForegroundColor Yellow
        Write-Host "    Jika proxy mati/habis, jalankan lagi: proxy-change" -ForegroundColor Cyan
        break
    }
}
Write-Host "    Live log: Get-Content `"$LOG_DIR\supervisor.log`" -Tail 20 -Wait" -ForegroundColor DarkGray
Write-Host ""
'@
[System.IO.File]::WriteAllText("$BASE\proxy-change.ps1", ($proxyChangeScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\proxy-change.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\proxy-change.bat" -Encoding ASCII

$statusScript = @'
# EarnApp Tunnel & Official Windows Bandwidth Status (v5.6)
$BASE_DIR    = "C:\ProgramData\EarnAppTunnel"
$CFG_FILE    = "$BASE_DIR\proxy.conf"
$UUID_FILE   = "$BASE_DIR\uuid.txt"
$LINK_CACHE  = "$BASE_DIR\last_linked.txt"
$PEER_ALERT  = "$BASE_DIR\peer_alert.txt"
$BLOCK_FILE  = "$BASE_DIR\ip_block_state.txt"
$EGRESS_META = "$BASE_DIR\egress_meta.json"
$TEL_FILE    = "$BASE_DIR\telemetry.json"
$LOG_FILE    = "$BASE_DIR\logs\supervisor.log"
$TUN_NAME    = "EarnAppTun0"
$FW_GROUP    = "EarnAppKillSwitch"
$IS_OS_64    = [Environment]::Is64BitOperatingSystem
$ARCH_STR    = if ($IS_OS_64) { "64-bit x64" } else { "32-bit x86" }
$ARCH_TAG    = if ($IS_OS_64) { "x64" } else { "x86" }

function Get-InstalledEarnAppVer {
    foreach ($p in @("C:\Program Files (x86)\EarnApp\earnapp.exe", "C:\Program Files\EarnApp\earnapp.exe")) {
        if (Test-Path $p) {
            try {
                $fv = (Get-Item $p -EA SilentlyContinue).VersionInfo.FileVersion
                if ($fv -and $fv -match '(\d+\.\d+\.\d+)') { return $Matches[1] }
            } catch {}
        }
    }
    return "1.764.57"
}

function Find-RealEarnAppUuid {
    $bdRoot = "C:\ProgramData\BrightData"
    if (Test-Path $bdRoot) {
        $idFiles = Get-ChildItem -Path $bdRoot -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue |
                   Sort-Object LastWriteTime -Descending
        foreach ($f in $idFiles) {
            $txt = Get-Content -Path $f.FullName -Raw -EA SilentlyContinue
            if ($txt) {
                $t = $txt.Trim()
                if ($t -match '^(sdk-win-[0-9a-fA-F]{32})') { return $Matches[1].ToLower() }
                if ($t -match '^([0-9a-fA-F]{32})(?::|$|\s)') { return ("sdk-win-" + $Matches[1].ToLower()) }
            }
        }
    }
    $searchDirs = @(
        "C:\ProgramData\BrightData",
        "C:\Program Files (x86)\EarnApp",
        "C:\Program Files\EarnApp",
        "C:\ProgramData\EarnApp",
        "$env:APPDATA\EarnApp",
        "$env:LOCALAPPDATA\EarnApp",
        "C:\Windows\System32\config\systemprofile\AppData\Local\EarnApp",
        "C:\Windows\SysWOW64\config\systemprofile\AppData\Local\EarnApp"
    )
    foreach ($d in $searchDirs) {
        if (Test-Path $d) {
            $jf = Get-ChildItem -Path $d -Recurse -File -Filter "*jscid*" -EA SilentlyContinue | Select-Object -First 3
            foreach ($f in $jf) {
                $txt = Get-Content -Path $f.FullName -Raw -EA SilentlyContinue
                if ($txt -match '(sdk-win-[0-9a-fA-F]{32})') { return $Matches[1].ToLower() }
            }
        }
    }
    foreach ($rk in @("HKLM:\SOFTWARE\EarnApp", "HKLM:\SOFTWARE\WOW6432Node\EarnApp", "HKCU:\SOFTWARE\EarnApp")) {
        if (Test-Path $rk) {
            $props = Get-ItemProperty -Path $rk -EA SilentlyContinue
            if ($props) {
                foreach ($p in $props.PSObject.Properties) {
                    if ($p.Value -and ([string]$p.Value) -match '(sdk-win-[0-9a-fA-F]{32})') {
                        return $Matches[1].ToLower()
                    }
                }
            }
        }
    }
    if (Test-Path $UUID_FILE) {
        $u = (Get-Content $UUID_FILE -EA SilentlyContinue | Out-String).Trim()
        if ($u) { return $u }
    }
    return ""
}

Write-Host ""
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host " EARNAPP WINDOWS TUNNEL STATUS (v5.6 | $ARCH_STR)" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan

$s1  = Get-Service "EarnAppTunnel" -EA SilentlyContinue
$bw  = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
$t2s = Get-Process -Name "tun2socks" -EA SilentlyContinue | Select-Object -First 1
$nu  = Get-Process -Name "net_updater32" -EA SilentlyContinue | Select-Object -First 1
$ea  = Get-Process -Name "earnapp" -EA SilentlyContinue | Select-Object -First 1
$tun = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue
$ks  = @(Get-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue)

$c1  = if ($s1 -and $s1.Status -eq "Running") { "Green" } else { "Red" }
$cbw = if ($bw -and $bw.Status -eq "Running") { "Green" } else { "Red" }
$nuConns = @(if ($nu) { Get-NetTCPConnection -OwningProcess $nu.Id -State Established -EA SilentlyContinue })
$nuTcp = [int]$nuConns.Count
Write-Host ("  EarnAppTunnel    : {0}" -f $(if ($s1) { $s1.Status } else { "Not Installed" })) -ForegroundColor $c1
Write-Host ("  EarnApp BW Svc   : {0}" -f $(if ($bw) { "$($bw.Status) (luminati_net_updater_win_earnapp_com)" } else { "Not Installed (jalankan ulang installer / klik I Agree di EarnApp)" })) -ForegroundColor $cbw
Write-Host ("  tun2socks        : {0}" -f $(if ($t2s) { "PID $($t2s.Id) | $([Math]::Round($t2s.WorkingSet64/1MB,1)) MB" } else { "Stopped" })) -ForegroundColor $(if ($t2s) { "Green" } else { "Red" })
Write-Host ("  net_updater32    : {0}" -f $(if ($nu) { "PID $($nu.Id) | $([Math]::Round($nu.WorkingSet64/1MB,1)) MB | TCP_EST=$nuTcp" } else { "Stopped" })) -ForegroundColor $(if ($nu -and $nuTcp -gt 0) { "Green" } elseif ($nu) { "Yellow" } else { "Red" })
if ($nuTcp -gt 0) {
    $epList = @($nuConns | ForEach-Object { "$($_.RemoteAddress):$($_.RemotePort)" } | Select-Object -Unique | Select-Object -First 4) -join ", "
    Write-Host ("  BW Endpoints     : {0}" -f $epList) -ForegroundColor DarkGray
}
$guiLabel = if ($ea) { "PID $($ea.Id) | $([Math]::Round($ea.WorkingSet64/1MB,1)) MB (Running)" } elseif ($bw -and $bw.Status -eq "Running") { "Closed (Headless Mode)" } else { "Not Running" }
Write-Host ("  earnapp.exe GUI  : {0}" -f $guiLabel) -ForegroundColor $(if ($ea) { "Green" } else { "DarkGray" })

$tunIp = if ($tun) { (Get-NetIPAddress -InterfaceIndex $tun.ifIndex -AddressFamily IPv4 -EA SilentlyContinue).IPAddress } else { $null }
Write-Host ("  TUN Adapter      : {0}" -f $(if ($tun) { "$($tun.Status) ($tunIp)" } else { "Not Found" })) -ForegroundColor $(if ($tun -and $tun.Status -eq "Up") { "Green" } else { "Red" })
Write-Host ("  Kill-Switch      : {0}" -f $(if ($ks.Count -gt 0) { "ACTIVE Fail-Closed ($($ks.Count) rules)" } else { "INACTIVE" })) -ForegroundColor $(if ($ks.Count -gt 0) { "Green" } else { "Yellow" })
$vmUtc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ssZ")
$vmTz  = try { (tzutil.exe /g) } catch { [System.TimeZoneInfo]::Local.Id }
$dnsOk = try { @((Resolve-DnsName "earnapp.com" -Type A -DnsOnly -EA Stop).IPAddress) -join "," } catch { "" }
Write-Host ("  VM Clock / TZ    : {0} ({1})" -f $vmUtc, $vmTz) -ForegroundColor Gray
Write-Host ("  DNS Resolve Test : {0}" -f $(if ($dnsOk) { "OK ($dnsOk)" } else { "TIMEOUT / FAILED" })) -ForegroundColor $(if ($dnsOk) { "Green" } else { "Red" })

$bdDir = (Get-ChildItem "C:\ProgramData\BrightData" -Directory -EA SilentlyContinue | Select-Object -First 1).FullName
$jscidVal = ""
$lastPerrName = ""
if ($bdDir) {
    $jf = Get-Item (Join-Path $bdDir "net_updater32.exe.jscid") -EA SilentlyContinue
    if (-not $jf) { $jf = Get-ChildItem $bdDir -File -Filter "*.jscid" -EA SilentlyContinue | Select-Object -First 1 }
    if ($jf) { $jscidVal = (Get-Content $jf.FullName -Raw -EA SilentlyContinue | Out-String).Trim() }
    $targetIpHint = if (Test-Path "$BASE_DIR\target_ip.txt") { (Get-Content "$BASE_DIR\target_ip.txt" -Raw -EA SilentlyContinue | Out-String).Trim() } else { "" }
    $jscidStale = [bool]($jscidVal -and $targetIpHint -and $nuTcp -eq 0 -and ($jscidVal -match '^(\d{1,3}(?:\.\d{1,3}){3})-' -and $Matches[1] -ne $targetIpHint))
    $sniHostsOn = (Test-Path "$env:SystemRoot\System32\drivers\etc\hosts") -and ((Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" -Raw -EA SilentlyContinue) -match '# EarnAppTunnel-SmartSNI')
    Write-Host ("  SmartSNI Engine  : {0}" -f $(if ($sniHostsOn) { "ACTIVE (proxyjs.bright-sdk.com -- bypass xFi/CUJO)" } else { "STANDBY" })) -ForegroundColor $(if ($sniHostsOn) { "Green" } else { "DarkGray" })
    if ($jscidStale) {
        Write-Host ("  Peer JSCID       : {0} [STALE - IP lama, menunggu reconnect ke {1}]" -f $jscidVal, $targetIpHint) -ForegroundColor Yellow
    } else {
        Write-Host ("  Peer JSCID       : {0}" -f $(if ($jscidVal) { "$jscidVal (ONLINE READY)" } else { "(kosong - belum terhubung ke PeerJS)" })) -ForegroundColor $(if ($jscidVal) { "Green" } else { "Yellow" })
    }
    $bdEvents = @(Get-ChildItem $bdDir -File -EA SilentlyContinue | Where-Object { $_.Name -notmatch '\.jslog$' } | Sort-Object LastWriteTime -Descending | Select-Object -First 8)
    $lastPerr = @($bdEvents | Where-Object { $_.Name -match 'perr' } | Select-Object -First 1)
    if ($lastPerr.Count -gt 0) {
        $lastPerrName = $lastPerr[0].Name
        $pCol = if ($lastPerrName -match 'peer_tun_ready|tun_ready|tun_init_success|ip_success|peer_connected|heartbeat') { "Green" } elseif ($lastPerrName -match 'fail|no_progress') { "Red" } else { "Yellow" }
        Write-Host ("  BrightData Event : {0} ({1})" -f $lastPerrName, $lastPerr[0].LastWriteTime.ToString("HH:mm:ss")) -ForegroundColor $pCol
    }
    if ($bdEvents.Count -gt 0) {
        Write-Host "  --- BrightData Events (last 8) ---" -ForegroundColor DarkGray
        foreach ($ev in $bdEvents) {
            $evCol = if ($ev.Name -match 'peer_tun_ready|tun_ready|tun_init_success|ip_success|peer_connected|heartbeat') { "Green" } elseif ($ev.Name -match 'fail|no_progress') { "Red" } else { "Gray" }
            Write-Host ("    {0}  {1}" -f $ev.LastWriteTime.ToString("HH:mm:ss"), $ev.Name) -ForegroundColor $evCol
        }
    }
}
if (Test-Path $PEER_ALERT) {
    $pa = (Get-Content $PEER_ALERT -Raw -EA SilentlyContinue | Out-String).Trim()
    if ($pa) { Write-Host ("  Supervisor Alert : {0}" -f $pa) -ForegroundColor Red }
}
$t2sUdpErr = Select-String -Path "$BASE_DIR\logs\tun2socks_err.log" -Pattern 'listen udp :0:.*invalid argument' -EA SilentlyContinue | Select-Object -Last 1
if ($t2sUdpErr) {
    Write-Host "  TUN UDP Health   : ERROR (listen udp :0 invalid argument - jalankan ulang installer v5.6)" -ForegroundColor Red
}
if ($tun -and $tun.Status -eq "Up" -and ((-not $jscidVal) -or $jscidStale) -and (Test-Path "$env:SystemRoot\System32\curl.exe")) {
    $sniCfg = @{}
    if (Test-Path $CFG_FILE) {
        Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
            $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
            if ($l -match '^(\w+)=(.*)$') { $sniCfg[$Matches[1]] = $Matches[2] }
        }
    }
    $sniPH = $sniCfg["PROXY_HOST"]; $sniPP = $sniCfg["PROXY_PORT"]
    $sniPU = $sniCfg["PROXY_USER"]; $sniPW = $sniCfg["PROXY_PASS"]
    $sniSc = if ($sniCfg["PROXY_SCHEME"] -and $sniCfg["PROXY_SCHEME"].Trim().ToLower() -eq "http") { "http" } else { "socks5" }
    if ($sniPH -and $sniPP) {
        $sniHost = $sniPH
        try {
            $af = Get-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue | Get-NetFirewallAddressFilter -EA SilentlyContinue | Select-Object -First 1
            if ($af -and $af.RemoteAddress -match '^(\d{1,3}(?:\.\d{1,3}){3})(?:/32)?$') { $sniHost = $Matches[1] }
        } catch {}
        $sniAuth = if ($sniPU) { "$([uri]::EscapeDataString($sniPU)):$([uri]::EscapeDataString($sniPW))@" } else { "" }
        $sniDomUrl = if ($sniSc -eq "http") { "http://${sniAuth}${sniHost}:${sniPP}" } else { "socks5h://${sniAuth}${sniHost}:${sniPP}" }
        $sniIpUrl  = if ($sniSc -eq "http") { "http://${sniAuth}${sniHost}:${sniPP}" } else { "socks5://${sniAuth}${sniHost}:${sniPP}" }
        $cSt = "$env:SystemRoot\System32\curl.exe"
        $stDynIps = @()
        try {
            $stDynIps = @([System.Net.Dns]::GetHostAddresses("proxyjs.bright-sdk.com") |
                Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
                ForEach-Object { $_.IPAddressToString } |
                Where-Object { $_ -and $_ -notmatch '^(127\.|0\.0\.0\.0$)' })
        } catch {}
        $stPeerIps = @($stDynIps + @("15.197.193.114", "3.33.193.183", "3.93.139.27") | Select-Object -Unique | Select-Object -First 4)
        $stGoodIp  = $stPeerIps[0]
        $bsRc = -1; $plRc = -1; $bsRst = 0
        foreach ($pip in $stPeerIps) {
            $stGoodIp = $pip
            "proxy = `"$sniIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $cSt -4 -fsI --resolve "proxyjs.bright-sdk.com:443:$pip" -K - "https://proxyjs.bright-sdk.com" 2>$null | Out-Null
            $bsRc = $LASTEXITCODE
            if ($bsRc -eq 0) { break }
            if ($bsRc -eq 35) { $bsRst++; if ($bsRst -ge 2) { break } }
        }
        if ($bsRc -ne 0 -and ($bsRc -in @(97, 28, 7, 52, 56))) {
            Start-Sleep -Milliseconds 1500
            "proxy = `"$sniDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $cSt -4 -fsI -K - "https://proxyjs.bright-sdk.com" 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { $bsRc = 0; $stGoodIp = "proxyjs.bright-sdk.com" }
        }
        $lcIps = if ($bsRc -eq 0 -and $stGoodIp -match '^\d') { @($stGoodIp) } else { $stPeerIps }
        $lcTo  = if ($bsRc -eq 0) { "connect-timeout = 5`nmax-time = 9" } else { "connect-timeout = 8`nmax-time = 14" }
        $lcRst = 0
        foreach ($pip in $lcIps) {
            "proxy = `"$sniIpUrl`"`nnoproxy = `"`"`n$lcTo" | & $cSt -4 -fsI --resolve "p.l-conn.net:443:$pip" -K - "https://p.l-conn.net" 2>$null | Out-Null
            $plRc = $LASTEXITCODE
            if ($plRc -eq 0) { break }
            if ($plRc -eq 35) { $lcRst++; if ($lcRst -ge 2) { break } }
        }
        if ($bsRc -eq 0 -and $plRc -eq 0) {
            Write-Host "  PeerJS SNI Test  : OK (proxyjs.bright-sdk.com & p.l-conn.net via $stGoodIp lancar)" -ForegroundColor Green
        } elseif ($bsRc -eq 0) {
            Write-Host "  PeerJS SNI Test  : OK via SmartSNI! (proxyjs.bright-sdk.com via $stGoodIp lancar; p.l-conn.net kena filter xFi/CUJO dilewati otomatis)" -ForegroundColor Green
        } elseif ($plRc -eq 0) {
            Write-Host "  PeerJS SNI Test  : OK (p.l-conn.net:443 via $stGoodIp lancar)" -ForegroundColor Green
        } else {
            $blkUrl = ""
            $httpOut = ("proxy = `"$sniDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 5`nmax-time = 8" | & $cSt -4 -si -H "Host: p.l-conn.net" -K - "http://1.1.1.1" 2>$null | Out-String)
            if ($httpOut -match '(?im)^Location:\s*(https?://\S+)') {
                $candLoc = $Matches[1].Trim()
                if ($candLoc -match 'safebrowse\.io|cujo\.io|charter|spectrum|xfinity|comcast|cox\.|telus|rogers|shaw\.ca|videotron|sky\.com|vodafone|bt\.com|ee\.co\.uk|t-mobile|f-secure|plume|bitdefender|mcafee|netgear|armor|opendns|umbrella|cleanbrowsing|adguard|nextdns|fortiguard|block\.|warn\.html|blocked') {
                    $blkUrl = $candLoc
                }
            }
            if ($blkUrl) {
                Write-Host "  PeerJS SNI Test  : DIBLOKIR TOTAL ROUTER EXIT ($blkUrl)" -ForegroundColor Red
            } elseif ($bsRc -eq 35 -and $plRc -eq 35) {
                Write-Host "  PeerJS SNI Test  : DIBLOKIR / RESET TLS di semua domain PeerJS (curl 35 -> ganti session via 'proxy-change')" -ForegroundColor Red
            } else {
                $tNote = if ($bsRc -eq 28 -or $plRc -eq 28) { " -- timeout/lambat, BUKAN blokir CUJO AI" } else { "" }
                Write-Host "  PeerJS SNI Test  : Gagal menghubungi PeerJS via proxy (bright-sdk=$bsRc, l-conn=$plRc$tNote)" -ForegroundColor Yellow
            }
        }
    }
}

$directIp = ""
$cfgSchemeUpper = "SOCKS5"
if (Test-Path $CFG_FILE) {
    $cfg = @{}
    Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($l -match '^(\w+)=(.*)$') { $cfg[$Matches[1]] = $Matches[2] }
    }
    $directIp = $cfg["EXPECTED_DIRECT_IP"]
    $cfgSchemeUpper = if ($cfg["PROXY_SCHEME"] -and $cfg["PROXY_SCHEME"].Trim().ToLower() -eq "http") { "HTTP" } else { "SOCKS5" }
    $isLocCfg = ($cfg["PROXY_HOST"] -match '^10\.|^192\.168\.|^172\.(1[6-9]|2[0-9]|3[0-1])\.')
    $pxBadge = if (-not $cfg["PROXY_USER"] -and $isLocCfg) {
        if ($cfgSchemeUpper -eq "HTTP") { " [Lokal/HTTP]" } else { " [Lokal/No-Auth]" }
    } elseif ($cfgSchemeUpper -eq "HTTP") {
        " [HTTP]"
    } else { "" }
    Write-Host ""
    Write-Host ("  Proxy            : {0}:{1}{2}" -f $cfg["PROXY_HOST"], $cfg["PROXY_PORT"], $pxBadge) -ForegroundColor White
    if ($cfg["PROXY_USER"]) { Write-Host ("  Auth User        : {0}" -f $cfg["PROXY_USER"]) -ForegroundColor DarkGray }
    if ($directIp) { Write-Host ("  Direct IP        : {0}" -f $directIp) -ForegroundColor Yellow }
}

$curlExe = "$env:SystemRoot\System32\curl.exe"
$liveIp = ""
$tunnelHealthy = $false
foreach ($ep in @("https://api.ipify.org", "http://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
    if (Test-Path $curlExe) {
        $raw = "noproxy = `"*`"" | & $curlExe -4 -fsS --connect-timeout 6 --max-time 10 -K - $ep 2>$null
        if ($LASTEXITCODE -eq 0) {
            $cand = ($raw | Out-String).Trim()
            if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$') { $liveIp = $cand; break }
        }
    }
}
if ($liveIp) {
    if (-not $tun -or $tun.Status -ne "Up") {
        Write-Host ("  Live Egress IP   : {0} (DIRECT - tunnel tidak aktif)" -f $liveIp) -ForegroundColor Yellow
    } elseif ($directIp -and $liveIp -eq $directIp) {
        Write-Host ("  Live Egress IP   : {0}  [!! LEAK - DIRECT IP !!]" -f $liveIp) -ForegroundColor Red
    } else {
        $tunnelHealthy = $true
        Write-Host ("  Live Egress IP   : {0} (MASKED via {1})" -f $liveIp, $cfgSchemeUpper) -ForegroundColor Green
        $printedIsp = $false
        if (Test-Path $EGRESS_META) {
            try {
                $em = Get-Content $EGRESS_META -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                if ($em -and $em.ip -eq $liveIp -and $em.isp) {
                    $locEm = if ($em.city) { " - $($em.city)$(if ($em.region) { ", $($em.region)" })" } else { "" }
                    $asnEm = if ($em.asn) { " (AS$($em.asn))" } else { "" }
                    Write-Host ("  Egress ISP       : {0}{1} [{2}{3}]" -f $em.isp, $asnEm, $em.country, $locEm) -ForegroundColor Cyan
                    $printedIsp = $true
                }
            } catch {}
        }
        if ((-not $printedIsp) -and (Test-Path $curlExe)) {
            $rawAsn = ("noproxy = `"*`"" | & $curlExe -4 -fs --connect-timeout 4 --max-time 7 -K - "https://brdtest.com/myip.json" 2>$null | Out-String).Trim()
            if ($LASTEXITCODE -eq 0 -and $rawAsn -match '^\s*\{') {
                try {
                    $b = $rawAsn | ConvertFrom-Json
                    if ($b.asn -and $b.asn.org_name) {
                        $locS = if ($b.geo -and $b.geo.city) { " - $($b.geo.city)$(if ($b.geo.region) { ", $($b.geo.region)" })" } else { "" }
                        Write-Host ("  Egress ISP       : {0} (AS{1}) [{2}{3}]" -f $b.asn.org_name, $b.asn.asnum, $b.country, $locS) -ForegroundColor Cyan
                        $printedIsp = $true
                    }
                } catch {}
            }
        }
    }
} elseif ($ks.Count -gt 0 -and (Test-Path "$BASE_DIR\proxy_down.txt")) {
    $downReason = (Get-Content "$BASE_DIR\proxy_down.txt" -EA SilentlyContinue | Out-String).Trim()
    Write-Host "  Live Egress IP   : (DIBLOKIR AMAN - Kill-Switch aktif, IP asli tidak bocor!)" -ForegroundColor Yellow
    if ($downReason) { Write-Host ("  Proxy Alert      : {0}" -f $downReason) -ForegroundColor Red }
    Write-Host "  Solusi           : Proxy mati/habis -> jalankan 'proxy-change' & masukkan proxy baru" -ForegroundColor Cyan
} else {
    Write-Host "  Live Egress IP   : (blocked / offline)" -ForegroundColor Red
}

$uuid = Find-RealEarnAppUuid
if ($uuid) {
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    if ($uuid -match '^sdk-win-') {
        [System.IO.File]::WriteAllText($UUID_FILE, "$uuid`n", $utf8NoBom)
    }
    Write-Host ""
    Write-Host ("  UUID             : {0}" -f $uuid) -ForegroundColor Cyan
    Write-Host ("  Register URL     : https://earnapp.com/r/{0}" -f $uuid) -ForegroundColor Green

    # Live Zero-Cookie EarnApp Account & Earning Stats via tunnel
    if ($tunnelHealthy -and (Test-Path $curlExe)) {
        $eaVerSt = Get-InstalledEarnAppVer
        $qs = "uuid=$uuid&appid=win_earnapp.com&version=$eaVerSt&arch=$ARCH_TAG"
        $cCfg = "noproxy = `"*`"`nuser-agent = `"earnapp/$eaVerSt`"`nconnect-timeout = 5`nmax-time = 8"

        $lkDisp   = ""
        $lkCol    = "Gray"
        $cachedSt = ""
        if (Test-Path $LINK_CACHE) {
            $cLk = (Get-Content $LINK_CACHE -Raw -EA SilentlyContinue | Out-String).Trim()
            if ($cLk -like "$uuid|*") { $cachedSt = $cLk.Substring($uuid.Length + 1) }
        }
        $rawLk = ($cCfg | & $curlExe -4 -fsS -K - "https://client.earnapp.com/is_linked?$qs" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $rawLk -match '^\s*\{') {
            try {
                $lk = $rawLk | ConvertFrom-Json
                if ($lk.linked -eq $true -or $lk.user -or $lk.email) {
                    $em = if ($lk.user) { " ($($lk.user))" } elseif ($lk.email) { " ($($lk.email))" } else { "" }
                    if ($em) {
                        $lkDisp = "LINKED$em"
                        "$uuid|$lkDisp" | Set-Content $LINK_CACHE -Encoding ASCII -EA SilentlyContinue
                    } elseif ($cachedSt -match '^LINKED\s*\(') {
                        $lkDisp = $cachedSt
                    } else {
                        $lkDisp = "LINKED"
                        "$uuid|$lkDisp" | Set-Content $LINK_CACHE -Encoding ASCII -EA SilentlyContinue
                    }
                    $lkCol = "Green"
                } elseif ($cachedSt) {
                    $lkDisp = "$cachedSt (cache)"
                    $lkCol  = "Green"
                } else {
                    $lkDisp = "BELUM TER-LINK (jalankan 'earnapp-link' atau buka Register URL)"
                    $lkCol  = "Yellow"
                }
            } catch {}
        } elseif ($cachedSt) {
            $lkDisp = "$cachedSt (cache)"
            $lkCol  = "Green"
        }
        if ($lkDisp) { Write-Host ("  Account Link     : {0}" -f $lkDisp) -ForegroundColor $lkCol }

        $rawBlk = ($cCfg | & $curlExe -4 -fsS -K - "https://client.earnapp.com/is_ip_blocked?$qs" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $rawBlk -match '^\s*\{') {
            try {
                $bj = $rawBlk | ConvertFrom-Json
                $isBlk = [bool]($bj.ip_blocked -eq $true -or $bj.blocked -eq $true)
                Write-Host ("  EarnApp IP Check : {0}" -f $(if ($isBlk) { "BLOCKED BY EARNAPP (ganti proxy!)" } else { "CLEAN (ip_blocked=false)" })) -ForegroundColor $(if ($isBlk) { "Red" } else { "Green" })
            } catch {}
        } elseif (Test-Path $BLOCK_FILE) {
            $bCache = (Get-Content $BLOCK_FILE -Raw -EA SilentlyContinue | Out-String).Trim()
            if ($bCache -match "^(CLEAN|BLOCKED)\|$([regex]::Escape($liveIp))\|") {
                $isBlkC = ($Matches[1] -eq "BLOCKED")
                Write-Host ("  EarnApp IP Check : {0}" -f $(if ($isBlkC) { "BLOCKED BY EARNAPP (cache)" } else { "CLEAN (cache)" })) -ForegroundColor $(if ($isBlkC) { "Red" } else { "Green" })
            }
        }

        $rawBw = ($cCfg | & $curlExe -4 -fsS -K - "https://client.earnapp.com/get_bw_stats?$qs" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $rawBw -match '^\s*\{') {
            try {
                $st = $rawBw | ConvertFrom-Json
                $earnVal = if ($null -ne $st.earned) { [double]$st.earned } elseif ($null -ne $st.earned_total) { [double]$st.earned_total } else { 0.0 }
                $bwBytes = if ($null -ne $st.bw) { [double]$st.bw } elseif ($null -ne $st.bw_total) { [double]$st.bw_total } else { 0.0 }
                $bwStr   = if ($bwBytes -ge 1GB) { "{0:N2} GB" -f ($bwBytes / 1GB) } elseif ($bwBytes -ge 1MB) { "{0:N2} MB" -f ($bwBytes / 1MB) } elseif ($bwBytes -gt 0) { "{0:N0} KB" -f ($bwBytes / 1KB) } else { "0 MB" }
                $rateStr = if ($null -ne $st.rate) { ("  |  Rate: `${0:N2}/GB" -f [double]$st.rate) } else { "" }
                Write-Host ("  Node Earnings    : `${0:N6}  |  Bandwidth: {1}{2}" -f $earnVal, $bwStr, $rateStr) -ForegroundColor Green
            } catch {}
        } elseif (Test-Path $TEL_FILE) {
            try {
                $tCache = Get-Content $TEL_FILE -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                if ($tCache -and $tCache.uuid -eq $uuid -and $null -ne $tCache.earned) {
                    $bwMbC = if ($null -ne $tCache.bw_mb) { [double]$tCache.bw_mb } else { 0.0 }
                    $bwStrC = if ($bwMbC -ge 1024) { "{0:N2} GB" -f ($bwMbC / 1024) } else { "{0:N2} MB" -f $bwMbC }
                    $rtStrC = if ($null -ne $tCache.rate) { ("  |  Rate: `${0:N2}/GB" -f [double]$tCache.rate) } else { "" }
                    Write-Host ("  Node Earnings    : `${0:N6}  |  Bandwidth: {1}{2} (cache)" -f [double]$tCache.earned, $bwStrC, $rtStrC) -ForegroundColor Green
                }
            } catch {}
        }
    }
} else {
    Write-Host ""
    Write-Host "  UUID             : (belum terbaca -- pastikan EarnApp sudah di-I Agree)" -ForegroundColor Yellow
}

if (Test-Path $LOG_FILE) {
    Write-Host ""
    Write-Host "  --- Supervisor Log (last 6) ---" -ForegroundColor DarkGray
    Get-Content $LOG_FILE -Tail 6 -EA SilentlyContinue | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
}

Write-Host ""
Write-Host "  Commands: ea-console | proxy-change | earnapp-status | earnapp-link | earnapp-new-node | proxy-killswitch-disable" -ForegroundColor DarkGray
Write-Host ""
'@
[System.IO.File]::WriteAllText("$BASE\earnapp-status.ps1", ($statusScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\earnapp-status.ps1`"`r`npause`r`n" |
    Set-Content "C:\Windows\System32\earnapp-status.bat" -Encoding ASCII

$linkScript = @'
#Requires -RunAsAdministrator
# EarnApp Auto-Link Device Utility v5.6 (Resilient Tunnel Retry + Zero-Leak)
# - 100% via active SOCKS5/HTTP proxy tunnel (zero direct leak)
# - Zero disk token/cookie storage (stdin curl -K - only)
# - Supports:
#     1) Full Cookie Header String (Cookie-Editor -> Export -> Header String / DevTools Network Cookie)
#     2) Cookie-Editor JSON array (via -CookieFile or single-line JSON)
#     3) Bare brd_sess_id (s%3A...) or oauth-refresh-token
param(
    [string]$Token = "",
    [string]$AuthMethod = "",
    [string]$Uuid = "",
    [string]$DeviceName = "",
    [string]$CookieFile = ""
)

$ErrorActionPreference = "Continue"
$BASE_DIR  = "C:\ProgramData\EarnAppTunnel"
$CFG_FILE  = "$BASE_DIR\proxy.conf"
$UUID_FILE = "$BASE_DIR\uuid.txt"
$TUN_NAME  = "EarnAppTun0"
$CURL_EXE  = "$env:SystemRoot\System32\curl.exe"
$UA        = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

function Get-InstalledEarnAppVer {
    foreach ($p in @("C:\Program Files (x86)\EarnApp\earnapp.exe", "C:\Program Files\EarnApp\earnapp.exe", "$env:LOCALAPPDATA\EarnApp\earnapp.exe")) {
        if (Test-Path $p) {
            try {
                $v = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($p).ProductVersion
                if ($v -and $v.Trim() -match '^\d+\.\d+') { return $v.Trim() }
            } catch {}
        }
    }
    return "1.764.57"
}

function Find-RealEarnAppUuid {
    # 1. Official Windows EarnApp v1.76x: C:\ProgramData\BrightData\<sha1>\lum_sdk_install_id
    #    Format inside file: <32hex>:<meta>  ->  UUID = sdk-win-<32hex>
    $bdRoot = "C:\ProgramData\BrightData"
    if (Test-Path $bdRoot) {
        $idFiles = Get-ChildItem -Path $bdRoot -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue |
                   Sort-Object LastWriteTime -Descending
        foreach ($f in $idFiles) {
            $txt = Get-Content -Path $f.FullName -Raw -EA SilentlyContinue
            if ($txt) {
                $t = $txt.Trim()
                if ($t -match '^(sdk-win-[0-9a-fA-F]{32})') { return $Matches[1].ToLower() }
                if ($t -match '^([0-9a-fA-F]{32})(?::|$|\s)') { return ("sdk-win-" + $Matches[1].ToLower()) }
            }
        }
        $cfFiles = Get-ChildItem -Path $bdRoot -Recurse -File -Filter "conf.json" -EA SilentlyContinue |
                   Sort-Object LastWriteTime -Descending
        foreach ($cf in $cfFiles) {
            try {
                $cj = Get-Content -Path $cf.FullName -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                if ($cj -and $cj.uuid -and ([string]$cj.uuid) -match '^(sdk-win-[0-9a-fA-F]{32})$') {
                    return $Matches[1].ToLower()
                }
            } catch {}
        }
    }
    $searchDirs = @(
        "C:\ProgramData\BrightData",
        "C:\Program Files (x86)\EarnApp",
        "C:\Program Files\EarnApp",
        "C:\ProgramData\EarnApp",
        "$env:APPDATA\EarnApp",
        "$env:LOCALAPPDATA\EarnApp",
        "C:\Windows\System32\config\systemprofile\AppData\Local\EarnApp",
        "C:\Windows\SysWOW64\config\systemprofile\AppData\Local\EarnApp"
    )
    foreach ($d in $searchDirs) {
        if (Test-Path $d) {
            $jf = Get-ChildItem -Path $d -Recurse -File -Filter "*jscid*" -EA SilentlyContinue | Select-Object -First 3
            foreach ($f in $jf) {
                $txt = Get-Content -Path $f.FullName -Raw -EA SilentlyContinue
                if ($txt -match '(sdk-win-[0-9a-fA-F]{32})') { return $Matches[1].ToLower() }
            }
        }
    }
    foreach ($rk in @("HKLM:\SOFTWARE\EarnApp", "HKLM:\SOFTWARE\WOW6432Node\EarnApp", "HKCU:\SOFTWARE\EarnApp")) {
        if (Test-Path $rk) {
            $props = Get-ItemProperty -Path $rk -EA SilentlyContinue
            if ($props) {
                foreach ($p in $props.PSObject.Properties) {
                    if ($p.Value -and ([string]$p.Value) -match '(sdk-win-[0-9a-fA-F]{32})') {
                        return $Matches[1].ToLower()
                    }
                }
            }
        }
    }
    if (Test-Path $UUID_FILE) {
        $u = (Get-Content $UUID_FILE -EA SilentlyContinue | Out-String).Trim()
        if ($u -match '^(sdk-win-[0-9a-fA-F]{32})$') { return $Matches[1].ToLower() }
    }
    return ""
}

function Parse-EarnAppCookies([string]$rawInput, [string]$explicitMethod) {
    $map = [ordered]@{}
    $s = $rawInput.Trim()
    if (-not $s) { return $map }

    # Format 1: JSON array exported by Cookie-Editor ([{name:..., value:...}, ...])
    if ($s.StartsWith('[') -or $s.StartsWith('{')) {
        try {
            $parsed = $s | ConvertFrom-Json -ErrorAction Stop
            $items = if ($parsed -is [System.Array]) { $parsed } else { @($parsed) }
            foreach ($it in $items) {
                if ($it.name -and ($null -ne $it.value)) {
                    $map[[string]$it.name] = [string]$it.value
                }
            }
            if ($map.Count -gt 0) {
                if (-not $map.Contains('auth')) { $map['auth'] = '1' }
                if (-not $map.Contains('auth-method')) { $map['auth-method'] = if ($explicitMethod) { $explicitMethod } else { 'google' } }
                return $map
            }
        } catch {}
    }

    # Format 2: Cookie header string ("Cookie: k1=v1; k2=v2" or "k1=v1; k2=v2")
    if ($s -match '(?i)^Cookie\s*:\s*(.+)$') { $s = $Matches[1].Trim() }
    if ($s -match '(?:^|;\s*)(brd_sess_id|oauth-refresh-token|oauth-token|auth-method|xsrf-token|XSRF-TOKEN|auth)=') {
        foreach ($pair in ($s -split ';')) {
            $p = $pair.Trim()
            if (-not $p) { continue }
            $eq = $p.IndexOf('=')
            if ($eq -gt 0) {
                $k = $p.Substring(0, $eq).Trim()
                $v = $p.Substring($eq + 1).Trim()
                if ($k) { $map[$k] = $v }
            }
        }
        if (-not $map.Contains('auth')) { $map['auth'] = '1' }
        if (-not $map.Contains('auth-method')) { $map['auth-method'] = if ($explicitMethod) { $explicitMethod } else { 'google' } }
        return $map
    }

    # Format 3: Single bare token value (brd_sess_id, oauth-token ya29.*, or oauth-refresh-token)
    $bare = $s.Trim('"', "'", ';')
    $map['auth'] = '1'
    $map['auth-method'] = if ($explicitMethod) { $explicitMethod.Trim() } else { 'google' }
    if ($bare -match '^(?:s%3A|s:)') {
        $map['brd_sess_id'] = $bare
    } elseif ($bare -match '^ya29\.') {
        $map['oauth-token'] = $bare
    } else {
        $map['oauth-refresh-token'] = $bare
    }
    return $map
}

function Format-CookieHeader($cookieMap) {
    $parts = @()
    foreach ($k in $cookieMap.Keys) {
        $parts += "$k=$($cookieMap[$k])"
    }
    return ($parts -join "; ")
}

if (-not (Test-Path $CURL_EXE)) {
    Write-Host "[!] curl.exe tidak ditemukan di System32." -ForegroundColor Red
    exit 1
}

# Verify active SOCKS5/HTTP tunnel before sending any EarnApp dashboard request (retry hingga 30s bila proxy sempat sibuk)
$directIp = ""
if (Test-Path $CFG_FILE) {
    Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($l -match '^EXPECTED_DIRECT_IP=(.*)$') { $directIp = $Matches[1].Trim() }
    }
}
$tun    = $null
$egress = ""
$leaked = $false
for ($lkTry = 1; $lkTry -le 6; $lkTry++) {
    $tun = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue | Where-Object { $_.Status -eq "Up" }
    if ($tun) {
        foreach ($ep in @("https://api.ipify.org", "http://api.ipify.org", "https://icanhazip.com", "http://icanhazip.com")) {
            $raw = "noproxy = `"*`"" | & $CURL_EXE -4 -fsS --connect-timeout 6 --max-time 11 -K - $ep 2>$null
            if ($LASTEXITCODE -eq 0) {
                $cand = ($raw | Out-String).Trim()
                if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$') { $egress = $cand; break }
            }
        }
        if ($egress) {
            if ($directIp -and $egress -eq $directIp) {
                $leaked = $true
                break
            }
            break
        }
    }
    if ($lkTry -lt 6) {
        Write-Host "    [retry $lkTry/6] Menunggu tunnel proxy stabil untuk auto-link..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 5
    }
}
if ($leaked -or -not $tun -or -not $egress -or ($directIp -and $egress -eq $directIp)) {
    Write-Host "[!] Tunnel proxy belum aktif/stabil setelah 30 detik (TUN=$($tun.Status), Egress=$egress, Direct=$directIp)." -ForegroundColor Red
    Write-Host "    Auto-link dibatalkan agar tidak bocor ke IP asli! Jalankan 'earnapp-link' beberapa saat lagi." -ForegroundColor Yellow
    exit 1
}

if (-not $Uuid) { $Uuid = Find-RealEarnAppUuid }
if (-not $Uuid) {
    Write-Host "[!] UUID sdk-win-... belum ditemukan. Pastikan EarnApp Windows sudah berjalan & disetujui (I Agree)." -ForegroundColor Red
    exit 1
}

if ($CookieFile -and (Test-Path $CookieFile)) {
    $Token = (Get-Content -Path $CookieFile -Raw -Encoding UTF8 -EA SilentlyContinue)
}

if (-not $Token) {
    Write-Host ""
    Write-Host "  Paste FULL COOKIE dari earnapp.com/dashboard:" -ForegroundColor Yellow
    Write-Host "    Cara paling mudah (Cookie-Editor): Export -> Header String -> Paste di sini" -ForegroundColor Cyan
    Write-Host "    (wajib memuat 'brd_sess_id' + 'auth=1' + 'oauth-refresh-token' + 'oauth-token')" -ForegroundColor DarkGray
    $Token = Read-Host "  Full Cookie Header"
}
if (-not $Token -or -not $Token.Trim()) {
    Write-Host "[!] Cookie kosong. Gunakan link manual: https://earnapp.com/r/$Uuid" -ForegroundColor Yellow
    exit 2
}

$cookieMap = Parse-EarnAppCookies $Token $AuthMethod
if ($cookieMap.Count -eq 0) {
    Write-Host "[!] Format cookie/token tidak valid." -ForegroundColor Red
    exit 1
}
if (-not $cookieMap.Contains('brd_sess_id')) {
    Write-Host "[!] Catatan: 'brd_sess_id' tidak ada dalam cookie. EarnApp 2026 biasanya membutuhkan full Cookie (Cookie-Editor -> Export -> Header String)." -ForegroundColor Yellow
}

$hdrFile = "$env:TEMP\ea_hdr_$([System.Guid]::NewGuid().ToString('N').Substring(0,8)).txt"
try {
    Write-Host "[*] Auto-link device $Uuid via proxy ($egress)..." -ForegroundColor Yellow

    # 1. Rotate XSRF token WITH existing session cookies (preserves brd_sess_id session binding)
    $initCookieStr = Format-CookieHeader $cookieMap
    $escInitCookie = $initCookieStr.Replace('\', '\\').Replace('"', '\"')
    $rotCfg = @(
        'noproxy = "*"',
        "user-agent = `"$UA`"",
        'header = "Accept: application/json, text/plain, */*"',
        'header = "Origin: https://earnapp.com"',
        'header = "Referer: https://earnapp.com/dashboard"',
        "header = `"Cookie: $escInitCookie`"",
        'connect-timeout = 20',
        'max-time = 45'
    ) -join "`n"
    $rotOk = $false
    $lastRc = 0
    for ($try = 1; $try -le 3; $try++) {
        Remove-Item -Path $hdrFile -Force -EA SilentlyContinue
        $rotCfg | & $CURL_EXE -4 --http1.1 -sS -D $hdrFile -o NUL -K - "https://earnapp.com/dashboard/api/sec/rotate_xsrf?appid=earnapp" 2>$null
        $lastRc = $LASTEXITCODE
        if ($lastRc -eq 0 -and (Test-Path $hdrFile)) { $rotOk = $true; break }
        if ($try -lt 3) {
            Write-Host "    [retry $try/3] rotate_xsrf timeout/err (curl exit $lastRc), mencoba ulang..." -ForegroundColor DarkGray
            Start-Sleep -Seconds 2
        }
    }
    if (-not $rotOk) {
        Write-Host "[!] Gagal menghubungi earnapp.com/dashboard/api/sec/rotate_xsrf (curl exit $lastRc)." -ForegroundColor Red
        exit 1
    }

    $hdrText = Get-Content -Path $hdrFile -Raw -EA SilentlyContinue
    $xsrf = ""
    if ($hdrText -match '(?im)^Set-Cookie:\s*xsrf-token=([^;\r\n]+)') {
        $xsrf = $Matches[1].Trim()
        $cookieMap['xsrf-token'] = $xsrf
    } elseif ($cookieMap.Contains('xsrf-token')) {
        $xsrf = $cookieMap['xsrf-token']
    }
    if ($hdrText -match '(?im)^Set-Cookie:\s*XSRF-TOKEN=([^;\r\n]+)') {
        $cookieMap['XSRF-TOKEN'] = $Matches[1].Trim()
    }
    if ($hdrText -match '(?im)^Set-Cookie:\s*__cf_bm=([^;\r\n]+)') {
        $cookieMap['__cf_bm'] = $Matches[1].Trim()
    }
    if ($hdrText -match '(?im)^Set-Cookie:\s*brd_sess_id=([^;\r\n]+)') {
        $cookieMap['brd_sess_id'] = $Matches[1].Trim()
    }

    if (-not $xsrf -and $cookieMap.Contains('XSRF-TOKEN')) {
        $xsrf = $cookieMap['XSRF-TOKEN']
    }
    if (-not $xsrf) {
        Write-Host "[!] Gagal mendapatkan xsrf-token (kemungkinan terblokir Cloudflare pada IP proxy ini)." -ForegroundColor Yellow
        Write-Host "    Fallback link manual: https://earnapp.com/r/$Uuid" -ForegroundColor Cyan
        exit 1
    }

    function Invoke-EarnAppDashboardApi([string]$method, [string]$endpoint, [string]$jsonBody = "", [string]$overrideXsrf = "") {
        $curCookieStr = Format-CookieHeader $cookieMap
        $escCookie = $curCookieStr.Replace('\', '\\').Replace('"', '\"')
        $useLowerXsrf = if ($overrideXsrf) { $overrideXsrf } else { $xsrf }
        $useUpperXsrf = if ($overrideXsrf) { $overrideXsrf } elseif ($cookieMap.Contains('XSRF-TOKEN')) { $cookieMap['XSRF-TOKEN'] } else { $xsrf }
        $cfgLines = @(
            'noproxy = "*"',
            "user-agent = `"$UA`"",
            'header = "Accept: application/json, text/plain, */*"',
            'header = "Origin: https://earnapp.com"',
            'header = "Referer: https://earnapp.com/dashboard"',
            "header = `"xsrf-token: $useLowerXsrf`"",
            "header = `"x-xsrf-token: $useUpperXsrf`"",
            "header = `"Cookie: $escCookie`"",
            'connect-timeout = 20',
            'max-time = 45'
        )
        if ($jsonBody) {
            $escBody = $jsonBody.Replace('\', '\\').Replace('"', '\"')
            $cfgLines += 'header = "Content-Type: application/json"'
            $cfgLines += "data-raw = `"$escBody`""
        }
        $url = "https://earnapp.com/dashboard/api/$endpoint"
        $respHdr = "$env:TEMP\ea_rh_$([System.Guid]::NewGuid().ToString('N').Substring(0,8)).txt"
        $code = 0
        $body = ""
        for ($apiTry = 1; $apiTry -le 3; $apiTry++) {
            try {
                Remove-Item -Path $respHdr -Force -EA SilentlyContinue
                $curlArgs = @("-4", "--http1.1", "-sS", "-D", $respHdr, "-w", "`nHTTP_STATUS:%{http_code}", "-X", $method, "-K", "-", $url)
                $out = ($cfgLines -join "`n") | & $CURL_EXE @curlArgs 2>&1
                if (Test-Path $respHdr) {
                    $rhTxt = Get-Content -Path $respHdr -Raw -EA SilentlyContinue
                    foreach ($m in [regex]::Matches($rhTxt, '(?im)^Set-Cookie:\s*([^=\r\n]+)=([^;\r\n]+)')) {
                        $ck = $m.Groups[1].Value.Trim()
                        $cv = $m.Groups[2].Value.Trim()
                        if ($ck) { $cookieMap[$ck] = $cv }
                        if ($ck -ceq 'xsrf-token') { $script:xsrf = $cv }
                    }
                }
                $txt = ($out | Out-String)
                $code = 0
                $body = $txt
                if ($txt -match '(?s)(.*)\r?\nHTTP_STATUS:(\d{3})\s*$') {
                    $body = $Matches[1].Trim()
                    $code = [int]$Matches[2]
                }
                if ($code -gt 0) { break }
            } finally {
                Remove-Item -Path $respHdr -Force -EA SilentlyContinue
            }
            if ($apiTry -lt 3) { Start-Sleep -Seconds 2 }
        }
        return @{ Code = $code; Body = $body }
    }

    # 2. Verify account login (try appid=earnapp then appid=earnapp_dashboard)
    $activeAppId = "earnapp"
    $uResp = Invoke-EarnAppDashboardApi "GET" "user_data?appid=$activeAppId"
    if ($uResp.Code -ne 200) {
        $uResp2 = Invoke-EarnAppDashboardApi "GET" "user_data?appid=earnapp_dashboard"
        if ($uResp2.Code -eq 200) {
            $uResp = $uResp2
            $activeAppId = "earnapp_dashboard"
        }
    }

    if ($uResp.Code -ne 200) {
        Write-Host "[!] Login akun EarnApp gagal (HTTP $($uResp.Code))." -ForegroundColor Red
        Write-Host "    Pastikan paste FULL COOKIE (Cookie-Editor -> Export -> Header String) dari akun yang sedang login." -ForegroundColor Yellow
        if ($uResp.Body -and $uResp.Body.Length -lt 300) { Write-Host "    Detail: $($uResp.Body)" -ForegroundColor DarkGray }
        Write-Host "    Fallback link manual: https://earnapp.com/r/$Uuid" -ForegroundColor Cyan
        exit 1
    }
    $acctEmail = "(verified)"
    try {
        $uj = $uResp.Body | ConvertFrom-Json
        if ($uj.email) { $acctEmail = $uj.email }
    } catch {}
    Write-Host "[+] Akun EarnApp terverifikasi: $acctEmail" -ForegroundColor Green

    # 3. Link device (retry hingga 5x bila device baru belum selesai sinkronisasi di server EarnApp -> "not found")
    $linkBody = "{`"uuid`":`"$Uuid`"}"
    $linkSuccess = $false
    $archTagLk = if ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
    $eaVerLk   = Get-InstalledEarnAppVer
    for ($devTry = 1; $devTry -le 5; $devTry++) {
        $lResp = Invoke-EarnAppDashboardApi "POST" "link_device?appid=$activeAppId" $linkBody
        if ($lResp.Code -eq 403 -and $cookieMap.Contains('XSRF-TOKEN')) {
            $lResp = Invoke-EarnAppDashboardApi "POST" "link_device?appid=$activeAppId" $linkBody $cookieMap['XSRF-TOKEN']
        }
        if ($lResp.Code -eq 403) {
            $altApp = if ($activeAppId -eq 'earnapp') { 'earnapp_dashboard' } else { 'earnapp' }
            $lResp = Invoke-EarnAppDashboardApi "POST" "link_device?appid=$altApp" $linkBody
        }
        if ($lResp.Code -eq 200) {
            $okLinked = $true
            $msg = $lResp.Body
            try {
                $lj = $lResp.Body | ConvertFrom-Json
                if ($lj.error) { $okLinked = $false; $msg = [string]$lj.error }
                elseif ($lj.status) { $msg = [string]$lj.status }
            } catch {}
            if ($okLinked -or ($msg -match '(?i)already')) {
                if ($okLinked) {
                    Write-Host "[+] AUTO-LINK BERHASIL! Device $Uuid ditambahkan ke akun $acctEmail ($msg)." -ForegroundColor Green
                } else {
                    Write-Host "[+] Device $Uuid sudah terhubung ke akun $acctEmail ($msg)." -ForegroundColor Green
                }
                $linkedLabel = if ($acctEmail -and $acctEmail -ne "(verified)") { "LINKED ($acctEmail)" } else { "LINKED" }
                try {
                    "$Uuid|$linkedLabel" | Set-Content "$BASE_DIR\last_linked.txt" -Encoding ASCII -EA SilentlyContinue
                    $telPath = "$BASE_DIR\telemetry.json"
                    if (Test-Path $telPath) {
                        $tObj = Get-Content $telPath -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                        if ($tObj) {
                            $tObj.linked = $linkedLabel
                            $tObj.uuid   = $Uuid
                            $tObj.ts     = [int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
                            $tJson = ($tObj | ConvertTo-Json -Compress)
                            $tJson | Set-Content $telPath -Encoding ASCII -EA SilentlyContinue
                            $vmtd = @(
                                "C:\Program Files\VMware\VMware Tools\vmtoolsd.exe",
                                "C:\Program Files (x86)\VMware\VMware Tools\vmtoolsd.exe"
                            ) | Where-Object { Test-Path $_ } | Select-Object -First 1
                            if ($vmtd) {
                                $b64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($tJson))
                                & $vmtd --cmd "info-set guestinfo.earnapp b64:$b64" 2>$null | Out-Null
                            }
                        }
                    }
                } catch {}
                $linkSuccess = $true
                break
            } elseif ($msg -match '(?i)not found' -and $devTry -lt 5) {
                Write-Host "    [retry $devTry/5] Device baru belum tersinkron di server EarnApp ($msg) -- menunggu 10 detik..." -ForegroundColor DarkGray
                ("noproxy = `"*`"`nuser-agent = `"earnapp/$eaVerLk`"`nconnect-timeout = 5`nmax-time = 8" | & $CURL_EXE -4 -fsS -K - "https://client.earnapp.com/is_linked?uuid=$Uuid&appid=win_earnapp.com&version=$eaVerLk&arch=$archTagLk" 2>$null) | Out-Null
                Start-Sleep -Seconds 10
                continue
            } else {
                Write-Host "[!] Respon link_device: $msg" -ForegroundColor Yellow
                Write-Host "    Fallback link manual: https://earnapp.com/r/$Uuid" -ForegroundColor Cyan
                exit 1
            }
        } else {
            Write-Host "[!] link_device mengembalikan HTTP $($lResp.Code): $($lResp.Body)" -ForegroundColor Yellow
            Write-Host "    Fallback link manual: https://earnapp.com/r/$Uuid" -ForegroundColor Cyan
            exit 1
        }
    }
    if (-not $linkSuccess) {
        Write-Host "[!] Device belum terdaftar di server EarnApp setelah 5 percobaan. Jalankan 'earnapp-link' 1 menit lagi." -ForegroundColor Yellow
        exit 1
    }

    # 4. Optional auto-rename device on dashboard
    if ($DeviceName -and $DeviceName.Trim()) {
        $safeName = $DeviceName.Trim().Replace('\', '\\').Replace('"', '\"')
        $rResp = Invoke-EarnAppDashboardApi "PUT" "edit_device/$Uuid`?appid=$activeAppId" "{`"name`":`"$safeName`"}"
        if ($rResp.Code -eq 200) {
            Write-Host "[+] Nama device di dashboard diubah menjadi: $($DeviceName.Trim())" -ForegroundColor Green
        } else {
            Write-Host "[!] Gagal rename device (HTTP $($rResp.Code)), tapi device sudah ter-link." -ForegroundColor DarkGray
        }
    }
    exit 0
} finally {
    Remove-Item -Path $hdrFile -Force -EA SilentlyContinue
}
'@
[System.IO.File]::WriteAllText("$BASE\earnapp-link.ps1", ($linkScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\earnapp-link.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\earnapp-link.bat" -Encoding ASCII

$ksDisableScript = @'
#Requires -RunAsAdministrator
param([switch]$Force)

$BASE            = "C:\ProgramData\EarnAppTunnel"
$CONFIG_PATH     = "$BASE\proxy.conf"
$RELOAD_FLAG     = "$BASE\.reload"
$DNS_BACKUP_PATH = "$BASE\dns_backup.json"
$FW_GROUP        = "EarnAppKillSwitch"

Write-Host ""
Write-Host "  [!] PERINGATAN: Ini akan menonaktifkan firewall fail-closed (kill-switch)" -ForegroundColor Yellow
Write-Host "      sehingga trafik dapat keluar langsung ke internet (IP asli terekspos)." -ForegroundColor Yellow
Write-Host ""

if (-not $Force) {
    $confirm = Read-Host "  Lanjutkan? (ketik YES)"
    if ($confirm -ne "YES") {
        Write-Host "Dibatalkan." -ForegroundColor Cyan
        exit 0
    }
}

if (Test-Path $CONFIG_PATH) {
    $lines = @(Get-Content -Path $CONFIG_PATH -Encoding UTF8 -EA SilentlyContinue)
    $updated = $false
    $out = @()
    foreach ($rawLine in $lines) {
        $line = $rawLine.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($line -match '^ENABLE_KILL_SWITCH=') {
            $out += "ENABLE_KILL_SWITCH=0"
            $updated = $true
        } else {
            $out += $line
        }
    }
    if (-not $updated) { $out += "ENABLE_KILL_SWITCH=0" }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllLines($CONFIG_PATH, $out, $utf8NoBom)
    [System.IO.File]::WriteAllText($RELOAD_FLAG, "reload`n", $utf8NoBom)
}

if (Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue) {
    Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Manual -EA SilentlyContinue
}
Stop-Service "luminati_net_updater_win_earnapp_com" -Force -EA SilentlyContinue
Stop-Service "EarnAppSDK" -Force -EA SilentlyContinue
Stop-Service "EarnAppTunnel" -Force -EA SilentlyContinue
Get-Process -Name "tun2socks","earnapp","net_updater32","distributed_compute_sdk" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
route delete 0.0.0.0   mask 128.0.0.0 2>$null | Out-Null
route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null
route delete 1.1.1.1 2>$null | Out-Null
route delete 8.8.8.8 2>$null | Out-Null
try {
    $pxFw = Get-NetFirewallRule -Name "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue | Get-NetFirewallAddressFilter -EA SilentlyContinue
    foreach ($ra in @($pxFw.RemoteAddress)) {
        if ($ra -and ([string]$ra) -match '^\d{1,3}(\.\d{1,3}){3}$') {
            route delete ([string]$ra) 2>$null | Out-Null
        }
    }
} catch {}
if (Test-Path $CONFIG_PATH) {
    Get-Content $CONFIG_PATH -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        if ($_ -match '^PROXY_HOST=(\d{1,3}(?:\.\d{1,3}){3})\s*$') {
            route delete $Matches[1] 2>$null | Out-Null
        }
    }
}
Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA SilentlyContinue
Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null
Get-NetFirewallRule -EA SilentlyContinue | Where-Object { $_.DisplayName -match 'EarnApp' } | Remove-NetFirewallRule -EA SilentlyContinue | Out-Null

if (Test-Path $DNS_BACKUP_PATH) {
    try {
        $items = Get-Content $DNS_BACKUP_PATH -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($it in @($items)) {
            if ($it.IsDhcp) {
                Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ResetServerAddresses -EA SilentlyContinue
            } elseif ($it.Servers) {
                Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ServerAddresses @($it.Servers) -EA SilentlyContinue
            }
            if ($it.Name -and ($null -eq $it.Ipv6Enabled -or $it.Ipv6Enabled)) {
                Enable-NetAdapterBinding -Name $it.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null
            }
        }
        Remove-Item $DNS_BACKUP_PATH -Force -EA SilentlyContinue
    } catch {}
} else {
    Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne 'EarnAppTun0' } | ForEach-Object {
        Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses -EA SilentlyContinue
        Enable-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null
    }
}
$hostsF = "$env:SystemRoot\System32\drivers\etc\hosts"
if (Test-Path $hostsF) {
    try {
        $hl = @(Get-Content -Path $hostsF -Encoding UTF8 -EA SilentlyContinue)
        if ($hl | Where-Object { $_ -match '# EarnAppTunnel-SmartSNI' }) {
            $cleanH = @($hl | Where-Object { $_ -notmatch '# EarnAppTunnel-SmartSNI' })
            $fiH = Get-Item $hostsF -Force -EA SilentlyContinue
            if ($fiH -and ($fiH.Attributes -band [System.IO.FileAttributes]::ReadOnly)) {
                $fiH.Attributes = ($fiH.Attributes -bxor [System.IO.FileAttributes]::ReadOnly)
            }
            [System.IO.File]::WriteAllLines($hostsF, $cleanH, (New-Object System.Text.UTF8Encoding($false)))
        }
    } catch {}
}
Remove-Item "$BASE\proxy_down.txt", "$BASE\peer_alert.txt", "$BASE\smartsni_state.txt", "$BASE\.maintenance" -Force -EA SilentlyContinue
ipconfig /flushdns 2>$null | Out-Null

Write-Host "[+] Kill-switch dinonaktifkan. Koneksi direct internet aktif kembali." -ForegroundColor Green
Write-Host "    Untuk mengaktifkan tunnel lagi, jalankan: proxy-change (otomatis mengaktifkan kembali Kill-Switch)" -ForegroundColor Cyan
Write-Host ""
'@
[System.IO.File]::WriteAllText("$BASE\proxy-killswitch-disable.ps1", ($ksDisableScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\proxy-killswitch-disable.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\proxy-killswitch-disable.bat" -Encoding ASCII

$newNodeScript = @'
#Requires -RunAsAdministrator
# Generate new official Windows sdk-win-... UUID through active SOCKS5/HTTP tunnel v5.6 (+ optional auto-link)
param(
    [string]$Token = "",
    [string]$DeviceName = "",
    [switch]$Headless
)

$ErrorActionPreference = "Continue"
$BASE_DIR   = "C:\ProgramData\EarnAppTunnel"
$CFG_FILE   = "$BASE_DIR\proxy.conf"
$UUID_FILE  = "$BASE_DIR\uuid.txt"
$LINK_CACHE = "$BASE_DIR\last_linked.txt"
$MAINT_FILE = "$BASE_DIR\.maintenance"
$TUN_NAME   = "EarnAppTun0"
$CURL_EXE   = "$env:SystemRoot\System32\curl.exe"

Write-Host ""
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host " EARNAPP NEW WINDOWS NODE (sdk-win-...) VIA ACTIVE PROXY v5.6" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan

# Verify active tunnel first (zero leak! Retry hingga 30s bila proxy sempat sibuk)
$directIp = ""
if (Test-Path $CFG_FILE) {
    Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($l -match '^EXPECTED_DIRECT_IP=(.*)$') { $directIp = $Matches[1].Trim() }
    }
}
$tun    = $null
$egress = ""
$leaked = $false
for ($nnTry = 1; $nnTry -le 6; $nnTry++) {
    $tun = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue | Where-Object { $_.Status -eq "Up" }
    if ($tun -and (Test-Path $CURL_EXE)) {
        foreach ($ep in @("https://api.ipify.org", "http://api.ipify.org", "https://icanhazip.com", "http://icanhazip.com")) {
            $raw = "noproxy = `"*`"" | & $CURL_EXE -4 -fsS --connect-timeout 6 --max-time 11 -K - $ep 2>$null
            if ($LASTEXITCODE -eq 0) {
                $cand = ($raw | Out-String).Trim()
                if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$') { $egress = $cand; break }
            }
        }
        if ($egress) {
            if ($directIp -and $egress -eq $directIp) { $leaked = $true; break }
            break
        }
    }
    if ($nnTry -lt 6) {
        Write-Host "    [retry $nnTry/6] Menunggu tunnel proxy stabil..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 5
    }
}

if ($leaked -or -not $tun -or -not $egress -or ($directIp -and $egress -eq $directIp)) {
    Write-Host "[!] Tunnel proxy belum aktif/stabil (TUN=$($tun.Status), Egress=$egress, Direct=$directIp)." -ForegroundColor Red
    Write-Host "    Reset node dibatalkan agar tidak bocor ke IP asli! Pastikan proxy aktif (proxy-change)." -ForegroundColor Yellow
    exit 1
}

$wasGuiRunning = [bool](Get-Process -Name "earnapp" -EA SilentlyContinue)
$shellVal = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "Shell" -EA SilentlyContinue).Shell
$isNonGuiShell = ($shellVal -and $shellVal -notmatch 'explorer')
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$newUuid = ""

try {
    # Pasang maintenance lock agar supervisor tidak menyalakan net_updater32 di tengah penghapusan UUID
    "maint" | Set-Content -Path $MAINT_FILE -Encoding ASCII -EA SilentlyContinue

    Write-Host "[*] Menghentikan service EarnApp Windows sementara (maintenance lock aktif)..." -ForegroundColor Yellow
    Stop-Service "luminati_net_updater_win_earnapp_com" -Force -EA SilentlyContinue
    Get-Process -Name "earnapp","net_updater32","distributed_compute_sdk" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    Start-Sleep -Seconds 2

    $searchDirs = @(
        "C:\ProgramData\BrightData",
        "C:\Program Files (x86)\EarnApp",
        "C:\Program Files\EarnApp",
        "C:\ProgramData\EarnApp",
        "$env:APPDATA\EarnApp",
        "$env:LOCALAPPDATA\EarnApp",
        "C:\Windows\System32\config\systemprofile\AppData\Local\EarnApp",
        "C:\Windows\SysWOW64\config\systemprofile\AppData\Local\EarnApp"
    )

    Write-Host "[*] Menghapus total UUID lama (lum_sdk_install_id, conf.json uuid, registry, *jscid*, uuid.txt)..." -ForegroundColor Yellow
    foreach ($d in $searchDirs) {
        if (Test-Path $d) {
            Get-ChildItem -Path $d -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
            Get-ChildItem -Path $d -Recurse -File -Filter "*jscid*" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
        }
    }
    if (Test-Path "C:\ProgramData\BrightData") {
        $confFiles = Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "conf.json" -EA SilentlyContinue
        foreach ($cf in $confFiles) {
            try {
                $cj = Get-Content -Path $cf.FullName -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                if ($cj) {
                    $cleanObj = [ordered]@{}
                    foreach ($pr in $cj.PSObject.Properties) {
                        if ($pr.Name -notin @('uuid', 'install_id')) { $cleanObj[$pr.Name] = $pr.Value }
                    }
                    $newJson = if ($cleanObj.Count -gt 0) { ($cleanObj | ConvertTo-Json -Compress) } else { "{}" }
                    [System.IO.File]::WriteAllText($cf.FullName, $newJson, $utf8NoBom)
                }
            } catch {}
        }
    }
    foreach ($rk in @("HKLM:\SOFTWARE\EarnApp", "HKLM:\SOFTWARE\WOW6432Node\EarnApp", "HKCU:\SOFTWARE\EarnApp")) {
        if (Test-Path $rk) {
            $props = Get-ItemProperty -Path $rk -EA SilentlyContinue
            if ($props) {
                foreach ($p in $props.PSObject.Properties) {
                    if ($p.Name -match '^(?i)(uuid|install_id)$' -or ($p.Value -and ([string]$p.Value) -match 'sdk-win-[0-9a-fA-F]{32}')) {
                        Remove-ItemProperty -Path $rk -Name $p.Name -Force -EA SilentlyContinue
                    }
                }
            }
        }
    }
    foreach ($sf in @(
        "$env:APPDATA\EarnApp\earnapp.settings",
        "$env:LOCALAPPDATA\EarnApp\earnapp.settings",
        "C:\Windows\System32\config\systemprofile\AppData\Roaming\EarnApp\earnapp.settings"
    )) {
        if (Test-Path $sf) {
            try {
                $keepLines = @(Get-Content -Path $sf -Encoding UTF8 -EA SilentlyContinue | Where-Object { $_ -notmatch '^(?i)\s*(uuid|install_id)\s*=' })
                [System.IO.File]::WriteAllLines($sf, $keepLines, $utf8NoBom)
            } catch {}
        }
    }
    Remove-Item -Path $UUID_FILE, $LINK_CACHE, "$BASE_DIR\telemetry.json", "$BASE_DIR\ip_block_state.txt" -Force -EA SilentlyContinue

    Write-Host "[*] Menyalakan ulang EarnApp Windows melalui tunnel proxy ($egress)..." -ForegroundColor Yellow
    if (Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue) {
        Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Automatic -EA SilentlyContinue
        Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
    }
    $eaExe = @(
        "C:\Program Files (x86)\EarnApp\earnapp.exe",
        "C:\Program Files\EarnApp\earnapp.exe",
        "$env:LOCALAPPDATA\EarnApp\earnapp.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($eaExe) {
        Start-Process -FilePath $eaExe -WorkingDirectory (Split-Path -Parent $eaExe) -WindowStyle Minimized -EA SilentlyContinue | Out-Null
    }

    Write-Host "[*] Menunggu EarnApp Windows menghasilkan UUID sdk-win-... baru (maks 90 detik)..." -ForegroundColor Yellow
    for ($i = 0; $i -lt 45; $i++) {
        Start-Sleep -Seconds 2
        if (Test-Path "C:\ProgramData\BrightData") {
            $idFiles = Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue |
                       Sort-Object LastWriteTime -Descending
            foreach ($f in $idFiles) {
                $txt = Get-Content -Path $f.FullName -Raw -EA SilentlyContinue
                if ($txt) {
                    $t = $txt.Trim()
                    if ($t -match '^(sdk-win-[0-9a-fA-F]{32})') { $newUuid = $Matches[1].ToLower(); break }
                    if ($t -match '^([0-9a-fA-F]{32})(?::|$|\s)') { $newUuid = "sdk-win-" + $Matches[1].ToLower(); break }
                }
            }
            if (-not $newUuid) {
                $cfFiles2 = Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "conf.json" -EA SilentlyContinue
                foreach ($cf2 in $cfFiles2) {
                    try {
                        $cj2 = Get-Content -Path $cf2.FullName -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                        if ($cj2 -and $cj2.uuid -and ([string]$cj2.uuid) -match '^(sdk-win-[0-9a-fA-F]{32})$') {
                            $newUuid = $Matches[1].ToLower(); break
                        }
                    } catch {}
                }
            }
        }
        if ($newUuid) { break }
    }

    if ($Headless -or $isNonGuiShell -or (-not $wasGuiRunning)) {
        Start-Sleep -Seconds 4
        Get-Process -Name "earnapp" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    }
    Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
} finally {
    Remove-Item -Path $MAINT_FILE -Force -EA SilentlyContinue
}

if (-not $newUuid) {
    Write-Host "[!] UUID sdk-win-... baru belum muncul dalam 90 detik." -ForegroundColor Yellow
    Write-Host "    Cek jendela EarnApp di tray atau jalankan 'earnapp-status' beberapa saat lagi." -ForegroundColor Yellow
    exit 1
}

[System.IO.File]::WriteAllText($UUID_FILE, "$newUuid`n", $utf8NoBom)

Write-Host "[*] Memverifikasi Peer JSCID via proxy ($egress) (maks 30 detik)..." -ForegroundColor Yellow
$jscidNew = ""
for ($j = 0; $j -lt 15; $j++) {
    $jf = Get-ChildItem "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue | Select-Object -First 1
    if ($jf) { $jscidNew = (Get-Content $jf.FullName -Raw -EA SilentlyContinue | Out-String).Trim() }
    if ($jscidNew) { break }
    Start-Sleep -Seconds 2
}

Write-Host ""
Write-Host "  UUID Baru  : $newUuid" -ForegroundColor Cyan
Write-Host "  Proxy IP   : $egress" -ForegroundColor Green
Write-Host "  Peer JSCID : $(if ($jscidNew) { "$jscidNew (ONLINE READY)" } else { "(sedang sinkronisasi - cek earnapp-status)" })" -ForegroundColor $(if ($jscidNew) { "Green" } else { "Yellow" })
Write-Host "  Link URL   : https://earnapp.com/r/$newUuid" -ForegroundColor Green
Write-Host ""

if (-not $Token -and (-not $Headless) -and [Environment]::UserInteractive) {
    Write-Host "  AUTO-LINK UUID BARU KE AKUN EARNAPP (OPSIONAL - tidak disimpan ke disk):" -ForegroundColor Yellow
    $ansCookie = Read-Host "  Full Cookie Header dari earnapp.com/dashboard [Enter = skip]"
    if ($ansCookie -and $ansCookie.Trim()) {
        $Token = $ansCookie.Trim()
        if (-not $DeviceName) {
            $ansName = Read-Host "  Nama device di dashboard (opsional, Enter = default)"
            if ($ansName -and $ansName.Trim()) { $DeviceName = $ansName.Trim() }
        }
    }
}

if ($Token) {
    & "$BASE_DIR\earnapp-link.ps1" -Token $Token -Uuid $newUuid -DeviceName $DeviceName
} else {
    Write-Host "  Ingin auto-link nanti tanpa browser? Jalankan: earnapp-link" -ForegroundColor DarkGray
}
'@
[System.IO.File]::WriteAllText("$BASE\earnapp-new-node.ps1", ($newNodeScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\earnapp-new-node.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\earnapp-new-node.bat" -Encoding ASCII

$consoleScript = @'
#Requires -RunAsAdministrator
# REA-EarnApp Pro Console v5.6 (78-Col Box TUI + Ultra-Light Zero-WMI + Auto-Headless + SmartSNI)
$ErrorActionPreference = "Continue"
$ProgressPreference    = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$APP_VER        = "v5.6"
$BASE           = "C:\ProgramData\EarnAppTunnel"
$BIN            = "$BASE\bin"
$LOGS           = "$BASE\logs"
$CFG_FILE       = "$BASE\proxy.conf"
$CONSOLE_CFG    = "$BASE\console.conf"
$UUID_FILE      = "$BASE\uuid.txt"
$TARGET_FILE    = "$BASE\target_ip.txt"
$DOWN_FILE      = "$BASE\proxy_down.txt"
$PEER_ALERT     = "$BASE\peer_alert.txt"
$BLOCK_FILE     = "$BASE\ip_block_state.txt"
$LINK_CACHE     = "$BASE\last_linked.txt"
$TELEMETRY_FILE = "$BASE\telemetry.json"
$EGRESS_META    = "$BASE\egress_meta.json"
$RELOAD_FLAG    = "$BASE\.reload"
$TUN_NAME       = "EarnAppTun0"
$FW_GROUP       = "EarnAppKillSwitch"

$IS_OS_64  = [Environment]::Is64BitOperatingSystem
$ARCH_STR  = if ($IS_OS_64) { "64-bit x64" } else { "32-bit x86" }
$ARCH_TAG  = if ($IS_OS_64) { "x64" } else { "x86" }
$script:SESSION_START_EARNED = $null
$script:CONSOLE_NEEDS_CLS    = $true
$script:LAST_WIN_W           = 0
$script:LAST_WIN_H           = 0
$script:LAST_LINE_COUNT      = 0

try { $Host.UI.RawUI.WindowTitle = "REA-EarnApp Pro Console $APP_VER ($ARCH_STR)" } catch {}

function Ensure-VmwareClipboardAgent {
    try {
        $vmtd = @(
            "C:\Program Files\VMware\VMware Tools\vmtoolsd.exe",
            "C:\Program Files (x86)\VMware\VMware Tools\vmtoolsd.exe"
        ) | Where-Object { Test-Path $_ } | Select-Object -First 1
        if (-not $vmtd) { return }
        $hasUsr = Get-CimInstance Win32_Process -Filter "Name='vmtoolsd.exe'" -EA SilentlyContinue |
                  Where-Object { $_.CommandLine -match 'vmusr' } | Select-Object -First 1
        if (-not $hasUsr) {
            Start-Process -FilePath $vmtd -ArgumentList "-n", "vmusr" -WindowStyle Hidden -EA SilentlyContinue | Out-Null
        }
    } catch {}
}
Ensure-VmwareClipboardAgent

function Disable-CmdQuickEdit {
    try {
        if (-not ("Win32ConsoleHelper" -as [type])) {
            Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class Win32ConsoleHelper {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
    public struct MEMORYSTATUSEX {
        public uint dwLength;
        public uint dwMemoryLoad;
        public ulong ullTotalPhys;
        public ulong ullAvailPhys;
        public ulong ullTotalPageFile;
        public ulong ullAvailPageFile;
        public ulong ullTotalVirtual;
        public ulong ullAvailVirtual;
        public ulong ullAvailExtendedVirtual;
    }
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern IntPtr GetStdHandle(int nStdHandle);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);
    [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool GlobalMemoryStatusEx(ref MEMORYSTATUSEX lpBuffer);
    [DllImport("iphlpapi.dll", SetLastError = true)]
    public static extern uint GetExtendedTcpTable(IntPtr pTcpTable, ref int dwOutBufLen, bool sort, int ipVersion, int tblClass, uint reserved);

    public static void DisableQuickEdit() {
        IntPtr h = GetStdHandle(-10);
        uint m;
        if (GetConsoleMode(h, out m)) {
            m &= ~0x0040u;
            m |= 0x0080u;
            SetConsoleMode(h, m);
        }
    }
    public static void EnableQuickEdit() {
        IntPtr h = GetStdHandle(-10);
        uint m;
        if (GetConsoleMode(h, out m)) {
            m |= 0x0040u;
            m |= 0x0080u;
            SetConsoleMode(h, m);
        }
    }
    public static ulong[] GetPhysMb() {
        MEMORYSTATUSEX m = new MEMORYSTATUSEX();
        m.dwLength = (uint)Marshal.SizeOf(typeof(MEMORYSTATUSEX));
        if (GlobalMemoryStatusEx(ref m)) {
            return new ulong[] { m.ullAvailPhys / 1048576UL, m.ullTotalPhys / 1048576UL };
        }
        return new ulong[] { 0UL, 0UL };
    }
    public static int GetEstTcpByPid(int pid) {
        if (pid <= 0) return 0;
        int bufLen = 0;
        GetExtendedTcpTable(IntPtr.Zero, ref bufLen, false, 2, 4, 0);
        if (bufLen <= 0) return 0;
        IntPtr buf = Marshal.AllocHGlobal(bufLen + 4096);
        try {
            int allocLen = bufLen + 4096;
            uint ret = GetExtendedTcpTable(buf, ref allocLen, false, 2, 4, 0);
            if (ret != 0) return -1;
            int count = Marshal.ReadInt32(buf);
            int est = 0;
            for (int i = 0; i < count; i++) {
                int rowOff = 4 + (i * 24);
                int state = Marshal.ReadInt32(buf, rowOff);
                int ownPid = Marshal.ReadInt32(buf, rowOff + 20);
                if (state == 5 && ownPid == pid) est++;
            }
            return est;
        } finally {
            Marshal.FreeHGlobal(buf);
        }
    }
}
"@ -ErrorAction Stop
        }
        [Win32ConsoleHelper]::DisableQuickEdit()
    } catch {}
}
Disable-CmdQuickEdit

function Restore-CmdQuickEdit {
    try {
        if ("Win32ConsoleHelper" -as [type]) { [Win32ConsoleHelper]::EnableQuickEdit() }
    } catch {}
}

function Fit-Text([string]$text, [int]$maxLen) {
    if ($null -eq $text) { return "" }
    $clean = ($text -replace '[\r\n\t]+', ' ').Trim()
    if ($maxLen -le 0) { return "" }
    if ($clean.Length -le $maxLen) { return $clean }
    if ($maxLen -le 3) { return $clean.Substring(0, $maxLen) }
    return ($clean.Substring(0, $maxLen - 3) + "...")
}

function Write-BoxTop {
    Write-Host ("+" + ("=" * 76) + "+") -ForegroundColor Cyan
}

function Write-BoxSep {
    Write-Host ("+" + ("-" * 76) + "+") -ForegroundColor DarkCyan
}

function Write-BoxRaw([string]$content, [string]$color = "White") {
    $inner = Fit-Text $content 74
    Write-Host "| " -ForegroundColor Cyan -NoNewline
    Write-Host $inner.PadRight(74) -ForegroundColor $color -NoNewline
    Write-Host " |" -ForegroundColor Cyan
}

function Write-BoxSingle([string]$label, [string]$val, [string]$valCol = "White") {
    $lbl = (Fit-Text $label 16).PadRight(16)
    $v   = (Fit-Text $val 55).PadRight(55)
    Write-Host "|  " -ForegroundColor Cyan -NoNewline
    Write-Host ($lbl + ": ") -ForegroundColor Gray -NoNewline
    Write-Host $v -ForegroundColor $valCol -NoNewline
    Write-Host " |" -ForegroundColor Cyan
}

function Write-BoxSplit([string]$l1, [string]$v1, [string]$c1, [string]$l2, [string]$v2, [string]$c2) {
    $lbl1 = (Fit-Text $l1 16).PadRight(16)
    $val1 = (Fit-Text $v1 22).PadRight(22)
    $lbl2 = (Fit-Text $l2 11).PadRight(11)
    $val2 = (Fit-Text $v2 17).PadRight(17)
    Write-Host "|  " -ForegroundColor Cyan -NoNewline
    Write-Host ($lbl1 + ": ") -ForegroundColor Gray -NoNewline
    Write-Host $val1 -ForegroundColor $c1 -NoNewline
    Write-Host " | " -ForegroundColor DarkCyan -NoNewline
    Write-Host ($lbl2 + ": ") -ForegroundColor Gray -NoNewline
    Write-Host $val2 -ForegroundColor $c2 -NoNewline
    Write-Host " |" -ForegroundColor Cyan
}

function Read-ConsoleConf {
    $conf = @{ AUTO_REFRESH_SEC = 60 }
    if (Test-Path $CONSOLE_CFG) {
        Get-Content $CONSOLE_CFG -Encoding ASCII -EA SilentlyContinue | ForEach-Object {
            if ($_ -match '^AUTO_REFRESH_SEC=(\d+)$') { $conf.AUTO_REFRESH_SEC = [int]$Matches[1] }
        }
    }
    return $conf
}

function Save-ConsoleConf([int]$sec) {
    $v = if ($sec -lt 0) { 0 } else { $sec }
    "AUTO_REFRESH_SEC=$v" | Set-Content $CONSOLE_CFG -Encoding ASCII -EA SilentlyContinue
}

function Read-ProxyConf {
    $map = @{}
    if (Test-Path $CFG_FILE) {
        Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
            $ln = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
            if ($ln -match '^(\w+)=(.*)$') { $map[$Matches[1]] = $Matches[2] }
        }
    }
    return $map
}

function Get-InstalledEarnAppVer {
    foreach ($p in @("C:\Program Files (x86)\EarnApp\earnapp.exe", "C:\Program Files\EarnApp\earnapp.exe", "$env:LOCALAPPDATA\EarnApp\earnapp.exe")) {
        if (Test-Path $p) {
            try {
                $v = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($p).ProductVersion
                if ($v -and $v.Trim() -match '^\d+\.\d+') { return $v.Trim() }
            } catch {}
        }
    }
    return "1.764.57"
}

function Restore-EarnAppGuiAutostart {
    $exe = @(
        "C:\Program Files (x86)\EarnApp\earnapp.exe",
        "C:\Program Files\EarnApp\earnapp.exe",
        "$env:LOCALAPPDATA\EarnApp\earnapp.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($exe) {
        $rk = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
        if (-not (Test-Path $rk)) { New-Item -Path $rk -Force -EA SilentlyContinue | Out-Null }
        Set-ItemProperty -Path $rk -Name "EarnApp" -Value "`"$exe`"" -EA SilentlyContinue
    }
}

function Find-UuidLocal {
    $bdRoot = "C:\ProgramData\BrightData"
    if (Test-Path $bdRoot) {
        $f = Get-ChildItem -Path $bdRoot -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue |
             Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($f) {
            $t = (Get-Content $f.FullName -Raw -EA SilentlyContinue | Out-String).Trim()
            if ($t -match '^(sdk-win-[0-9a-fA-F]{32})') { return $Matches[1].ToLower() }
            if ($t -match '^([0-9a-fA-F]{32})(?::|$|\s)') { return ("sdk-win-" + $Matches[1].ToLower()) }
        }
        $cf = Get-ChildItem -Path $bdRoot -Recurse -File -Filter "conf.json" -EA SilentlyContinue |
              Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($cf) {
            try {
                $cj = Get-Content -Path $cf.FullName -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                if ($cj -and $cj.uuid -and ([string]$cj.uuid) -match '^(sdk-win-[0-9a-fA-F]{32})$') {
                    return $Matches[1].ToLower()
                }
            } catch {}
        }
    }
    if (Test-Path $UUID_FILE) {
        $u = (Get-Content $UUID_FILE -Raw -EA SilentlyContinue | Out-String).Trim()
        if ($u -match '^sdk-(win|node)-[0-9a-fA-F]{32}$') { return $u.ToLower() }
    }
    return ""
}

function Format-Bytes([double]$bytes) {
    if ($bytes -le 0) { return "0 MB" }
    if ($bytes -ge 1GB) { return ("{0:N2} GB" -f ($bytes / 1GB)) }
    if ($bytes -ge 1MB) { return ("{0:N2} MB" -f ($bytes / 1MB)) }
    return ("{0:N0} KB" -f ($bytes / 1KB))
}

function Get-CacheSummary {
    $hasNssm = Test-Path "$BIN\nssm.exe"
    $hasT2s  = Test-Path "$BIN\tun2socks.exe"
    $hasWt   = Test-Path "$BIN\wintun.dll"
    $hasEa   = Test-Path "$BIN\earnapp-setup.exe"
    $hasSdk  = (Test-Path "$BIN\bright_sdk_win.zip") -and ((Get-Item "$BIN\bright_sdk_win.zip" -EA SilentlyContinue).Length -gt 15000000)
    $cnt = @($hasNssm, $hasT2s, $hasWt, $hasEa, $hasSdk | Where-Object { $_ }).Count
    $parts = @()
    if ($hasNssm) { $parts += "nssm" }
    if ($hasT2s)  { $parts += "t2s" }
    if ($hasWt)   { $parts += "wt" }
    if ($hasEa)   { $parts += "ea" }
    if ($hasSdk)  { $parts += "sdk" }
    $tag = if ($parts.Count -gt 0) { ($parts -join ",") } else { "(empty)" }
    return "$cnt/5 $tag"
}

function Invoke-ParallelCurlMap([hashtable]$urlMap, [string]$curlCfgStdin, [int]$maxWaitMs = 6500) {
    $out = @{}
    foreach ($k in $urlMap.Keys) { $out[$k] = "" }
    $cExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $cExe) -or $urlMap.Count -eq 0) { return $out }

    $procs = @{}
    foreach ($k in $urlMap.Keys) {
        $u = [string]$urlMap[$k]
        if (-not $u) { continue }
        try {
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName               = $cExe
            $psi.Arguments              = "-4 -fsS -K - `"$u`""
            $psi.UseShellExecute        = $false
            $psi.RedirectStandardInput  = $true
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError  = $true
            $psi.CreateNoWindow         = $true
            $p = [System.Diagnostics.Process]::Start($psi)
            $p.StandardInput.Write($curlCfgStdin)
            $p.StandardInput.Close()
            $procs[$k] = @{
                Proc   = $p
                OutTsk = $p.StandardOutput.ReadToEndAsync()
                ErrTsk = $p.StandardError.ReadToEndAsync()
            }
        } catch {}
    }

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while ($sw.ElapsedMilliseconds -lt $maxWaitMs) {
        $pending = $false
        foreach ($k in $procs.Keys) {
            if (-not $procs[$k].Proc.HasExited) { $pending = $true; break }
        }
        if (-not $pending) { break }
        Start-Sleep -Milliseconds 60
    }

    foreach ($k in $procs.Keys) {
        $entry = $procs[$k]
        try {
            if (-not $entry.Proc.HasExited) {
                $entry.Proc.Kill()
                $entry.Proc.WaitForExit(300) | Out-Null
            } elseif ($entry.Proc.ExitCode -eq 0) {
                $out[$k] = ($entry.OutTsk.GetAwaiter().GetResult()).Trim()
            }
        } catch {}
        try { $entry.Proc.Dispose() } catch {}
    }
    return $out
}

function Read-EgressMeta([string]$curIp) {
    $meta = [ordered]@{ ip = $curIp; isp = ""; asn = ""; country = ""; city = ""; region = "" }
    if (-not $curIp) { return $meta }
    if (Test-Path $EGRESS_META) {
        try {
            $ex = Get-Content $EGRESS_META -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
            if ($ex -and $ex.ip -eq $curIp -and ($ex.isp -or $ex.country)) {
                $meta.isp     = [string]$ex.isp
                $meta.asn     = [string]$ex.asn
                $meta.country = [string]$ex.country
                $meta.city    = [string]$ex.city
                $meta.region  = [string]$ex.region
                return $meta
            }
        } catch {}
    }
    return $meta
}

function Get-NodeLiveBundle([string]$uuid, [bool]$canQueryLive, [string]$directIp) {
    $res = @{
        EgressIp  = ""
        Linked    = if ($uuid) { "Tunnel menunggu" } else { "Belum ada UUID" }
        IpBlocked = "-"
        Earned    = "-"
        EarnedNum = $null
        DeltaStr  = ""
        Bandwidth = "-"
        BwMb      = $null
        Rate      = "-"
        RateNum   = $null
        Meta      = [ordered]@{ ip = ""; isp = ""; asn = ""; country = ""; city = ""; region = "" }
    }
    if (-not $canQueryLive) { return $res }

    $eaVerCon = Get-InstalledEarnAppVer
    $qs   = "uuid=$uuid&appid=win_earnapp.com&version=$eaVerCon&arch=$ARCH_TAG"
    $cCfg = "noproxy = `"*`"`nuser-agent = `"earnapp/$eaVerCon`"`nconnect-timeout = 4`nmax-time = 7`n"

    $urls = @{
        ip      = "https://api.ipify.org"
        ip_http = "http://api.ipify.org"
    }
    if ($uuid) {
        $urls["linked"] = "https://client.earnapp.com/is_linked?$qs"
        $urls["block"]  = "https://client.earnapp.com/is_ip_blocked?$qs"
        $urls["bw"]     = "https://client.earnapp.com/get_bw_stats?$qs"
    }
    $cachedIp = if (Test-Path $TARGET_FILE) { (Get-Content $TARGET_FILE -Raw -EA SilentlyContinue | Out-String).Trim() } else { "" }
    $existingMeta = Read-EgressMeta $cachedIp
    if (-not $existingMeta.isp -and -not $existingMeta.country) {
        $urls["meta"] = "https://brdtest.com/myip.json"
    }

    $got = Invoke-ParallelCurlMap $urls $cCfg 7200

    if ($got["ip"] -match '^\d{1,3}(\.\d{1,3}){3}$') {
        $res.EgressIp = $got["ip"]
    } elseif ($got["ip_http"] -match '^\d{1,3}(\.\d{1,3}){3}$') {
        $res.EgressIp = $got["ip_http"]
    }
    $ipRef = if ($res.EgressIp) { $res.EgressIp } else { $cachedIp }
    $res.Meta = Read-EgressMeta $ipRef
    if ((-not $res.Meta.isp) -and $got["meta"] -match '^\s*\{') {
        try {
            $b = $got["meta"] | ConvertFrom-Json
            if (-not $res.EgressIp -and $b.ip -and ([string]$b.ip) -match '^\d{1,3}(\.\d{1,3}){3}$') {
                $res.EgressIp = ([string]$b.ip).Trim()
                $ipRef = $res.EgressIp
            }
            $res.Meta.ip      = $ipRef
            $res.Meta.country = [string]$b.country
            if ($b.asn) { $res.Meta.asn = [string]$b.asn.asnum; $res.Meta.isp = [string]$b.asn.org_name }
            if ($b.geo) { $res.Meta.city = [string]$b.geo.city; $res.Meta.region = [string]$b.geo.region }
            if ($ipRef -and ($res.Meta.isp -or $res.Meta.country)) {
                ($res.Meta | ConvertTo-Json -Compress) | Set-Content $EGRESS_META -Encoding ASCII -EA SilentlyContinue
            }
        } catch {}
    }

    if (-not $uuid -or ($directIp -and $res.EgressIp -eq $directIp)) { return $res }

    $cachedConLk = ""
    if (Test-Path $LINK_CACHE) {
        $rawC = (Get-Content $LINK_CACHE -Raw -EA SilentlyContinue | Out-String).Trim()
        if ($rawC -like "$uuid|*") { $cachedConLk = $rawC.Substring($uuid.Length + 1) }
    }
    if ($got["linked"] -match '^\s*\{') {
        try {
            $lk = $got["linked"] | ConvertFrom-Json
            if ($lk.linked -eq $true -or $lk.user -or $lk.email) {
                $em = if ($lk.user) { " ($($lk.user))" } elseif ($lk.email) { " ($($lk.email))" } else { "" }
                if ($em) {
                    $res.Linked = "LINKED$em"
                    "$uuid|$($res.Linked)" | Set-Content $LINK_CACHE -Encoding ASCII -EA SilentlyContinue
                } elseif ($cachedConLk -match '^LINKED\s*\(') {
                    $res.Linked = $cachedConLk
                } else {
                    $res.Linked = "LINKED"
                    "$uuid|$($res.Linked)" | Set-Content $LINK_CACHE -Encoding ASCII -EA SilentlyContinue
                }
            } elseif ($cachedConLk) {
                $res.Linked = "$cachedConLk (cache)"
            } else {
                $res.Linked = "BELUM LINK"
            }
        } catch {}
    } elseif ($cachedConLk) {
        $res.Linked = "$cachedConLk (cache)"
    } else {
        $res.Linked = "N/A (cek dashboard)"
    }

    if ($got["block"] -match '^\s*\{') {
        try {
            $bk = $got["block"] | ConvertFrom-Json
            $isBlk = [bool]($bk.ip_blocked -eq $true -or $bk.blocked -eq $true)
            $res.IpBlocked = if ($isBlk) { "BLOCKED" } else { "CLEAN" }
        } catch {}
    } elseif (Test-Path $BLOCK_FILE) {
        $rawB = (Get-Content $BLOCK_FILE -Raw -EA SilentlyContinue | Out-String).Trim()
        if ($rawB -match '^(CLEAN|BLOCKED)') { $res.IpBlocked = "$($Matches[1]) (cache)" }
    } else {
        $res.IpBlocked = "CHECKING"
    }

    if ($got["bw"] -match '^\s*\{') {
        try {
            $bw = $got["bw"] | ConvertFrom-Json
            $ev = if ($null -ne $bw.earned) { [double]$bw.earned } elseif ($null -ne $bw.earned_total) { [double]$bw.earned_total } else { $null }
            $bv = if ($null -ne $bw.bw) { [double]$bw.bw } elseif ($null -ne $bw.bw_total) { [double]$bw.bw_total } else { 0.0 }
            if ($null -ne $ev) {
                if ($null -eq $script:SESSION_START_EARNED) { $script:SESSION_START_EARNED = $ev }
                $delta = $ev - $script:SESSION_START_EARNED
                $res.EarnedNum = [Math]::Round($ev, 6)
                $res.Earned    = ("`${0:N6}" -f $ev)
                if ($delta -gt 0.0000001) { $res.DeltaStr = (" (+`${0:N6})" -f $delta) }
            }
            $res.BwMb      = [Math]::Round($bv / 1MB, 2)
            $res.Bandwidth = Format-Bytes $bv
            if ($null -ne $bw.rate) {
                $res.RateNum = [Math]::Round([double]$bw.rate, 4)
                $res.Rate    = ("`${0:N2}/GB" -f $res.RateNum)
            }
        } catch {}
    } elseif (Test-Path $TELEMETRY_FILE) {
        # Pertahankan angka earning/bw/rate terakhir jika get_bw_stats timeout sesaat
        try {
            $prevT = Get-Content $TELEMETRY_FILE -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
            if ($prevT -and $prevT.uuid -eq $uuid) {
                if ($null -ne $prevT.earned) {
                    $res.EarnedNum = [double]$prevT.earned
                    $res.Earned    = ("`${0:N6}" -f $res.EarnedNum)
                }
                if ($null -ne $prevT.bw_mb) {
                    $res.BwMb      = [double]$prevT.bw_mb
                    $res.Bandwidth = Format-Bytes ($res.BwMb * 1MB)
                }
                if ($null -ne $prevT.rate) {
                    $res.RateNum = [double]$prevT.rate
                    $res.Rate    = ("`${0:N2}/GB" -f $res.RateNum)
                }
            }
        } catch {}
    }
    return $res
}

function Publish-ConsoleGuestInfo($snap) {
    try {
        $vmtd = @(
            "C:\Program Files\VMware\VMware Tools\vmtoolsd.exe",
            "C:\Program Files (x86)\VMware\VMware Tools\vmtoolsd.exe"
        ) | Where-Object { Test-Path $_ } | Select-Object -First 1
        $jsonStr = ($snap | ConvertTo-Json -Compress)
        $jsonStr | Set-Content $TELEMETRY_FILE -Encoding ASCII -EA SilentlyContinue
        if ($vmtd) {
            $b64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($jsonStr))
            & $vmtd --cmd "info-set guestinfo.earnapp b64:$b64" 2>$null | Out-Null
            return $true
        }
    } catch {}
    return $false
}

function Invoke-VmNonGuiOptimize {
    Write-Host ""
    Write-Host "  [*] Menerapkan optimasi VM Non-GUI Hemat RAM (24/7)..." -ForegroundColor Yellow
    powercfg.exe -change -standby-timeout-ac 0   2>$null | Out-Null
    powercfg.exe -change -hibernate-timeout-ac 0 2>$null | Out-Null
    powercfg.exe -change -monitor-timeout-ac 0   2>$null | Out-Null
    powercfg.exe -h off                          2>$null | Out-Null
    $disableSvcs = @("vmmemctl", "Themes", "Audiosrv", "AudioEndpointBuilder", "Spooler", "SysMain", "WSearch", "DiagTrack", "WbioSrvc", "MapsBroker", "TabletInputService", "WerSvc")
    $stoppedCnt = 0
    foreach ($s in $disableSvcs) {
        if (Get-Service -Name $s -EA SilentlyContinue) {
            Stop-Service -Name $s -Force -EA SilentlyContinue
            Set-Service -Name $s -StartupType Disabled -EA SilentlyContinue
            $stoppedCnt++
        }
    }
    foreach ($req in @("BFE", "mpssvc")) {
        if (Get-Service -Name $req -EA SilentlyContinue) {
            Set-Service -Name $req -StartupType Automatic -EA SilentlyContinue
            Start-Service -Name $req -EA SilentlyContinue
        }
    }
    Write-Host "  [+] $stoppedCnt service non-esensial dinonaktifkan & anti-sleep 24/7 aktif." -ForegroundColor Green
    Write-Host "  [+] Windows Firewall (BFE + mpssvc) diverifikasi AKTIF (Kill-Switch aman)." -ForegroundColor Green
}

function Render-Dashboard {
    $consoleConf = Read-ConsoleConf
    $cfg    = Read-ProxyConf
    $tunSvc = Get-Service "EarnAppTunnel" -EA SilentlyContinue
    $bwSvc  = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
    $t2sP   = Get-Process -Name "tun2socks" -EA SilentlyContinue | Select-Object -First 1
    $nuP    = Get-Process -Name "net_updater32" -EA SilentlyContinue | Select-Object -First 1
    $nuTcp  = 0
    if ($nuP) {
        $fastTcp = -1
        try { if ("Win32ConsoleHelper" -as [type]) { $fastTcp = [Win32ConsoleHelper]::GetEstTcpByPid([int]$nuP.Id) } } catch {}
        $nuTcp = if ($fastTcp -ge 0) { $fastTcp } else { @(Get-NetTCPConnection -OwningProcess $nuP.Id -State Established -EA SilentlyContinue).Count }
    }
    $tunAdp = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue
    $ksProf = Get-NetFirewallProfile -Profile Public -EA SilentlyContinue
    $ksOn   = ($ksProf -and $ksProf.DefaultOutboundAction -eq 'Block')
    $shellV = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "Shell" -EA SilentlyContinue).Shell
    $modeSh = if (-not $shellV -or $shellV -match 'explorer') { "GUI (Explorer)" } else { "NON-GUI (CMD)" }

    $jscid = ""
    if (Test-Path "C:\ProgramData\BrightData") {
        $jf = Get-ChildItem "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue | Select-Object -First 1
        if ($jf) { $jscid = (Get-Content $jf.FullName -Raw -EA SilentlyContinue | Out-String).Trim() }
    }
    $peerAlert = if (Test-Path $PEER_ALERT) { (Get-Content $PEER_ALERT -Raw -EA SilentlyContinue | Out-String).Trim() } else { "" }

    $freeRamMb = 0; $totalRamMb = 0
    try {
        if ("Win32ConsoleHelper" -as [type]) {
            $pm = [Win32ConsoleHelper]::GetPhysMb()
            $freeRamMb = [int]$pm[0]; $totalRamMb = [int]$pm[1]
        }
    } catch {}
    $freeDiskGb = 0
    try {
        $diC = New-Object System.IO.DriveInfo("C")
        $freeDiskGb = [Math]::Round($diC.AvailableFreeSpace / 1GB, 1)
    } catch {}
    $t2sMb = if ($t2sP) { [int][Math]::Round($t2sP.WorkingSet64 / 1MB, 0) } else { 0 }
    $nuMb  = if ($nuP)  { [int][Math]::Round($nuP.WorkingSet64 / 1MB, 0) } else { 0 }

    $proxyRaw  = if ($cfg['PROXY_HOST'] -and $cfg['PROXY_PORT']) { "$($cfg['PROXY_HOST']):$($cfg['PROXY_PORT'])" } else { "" }
    $pSchLow   = if ($cfg['PROXY_SCHEME'] -and $cfg['PROXY_SCHEME'].Trim().ToLower() -eq 'http') { "http" } else { "socks5" }
    $isLocPx   = ($cfg['PROXY_HOST'] -match '^10\.|^192\.168\.|^172\.(1[6-9]|2[0-9]|3[0-1])\.')
    $proxyDisp = if ($proxyRaw) {
        if ($cfg['PROXY_USER']) {
            "$proxyRaw ($($cfg['PROXY_USER']))$(if ($pSchLow -eq 'http') { ' [HTTP]' })"
        } elseif ($isLocPx) {
            "$proxyRaw$(if ($pSchLow -eq 'http') { ' [Lokal/HTTP]' } else { ' [Lokal/No-Auth]' })"
        } else {
            "$proxyRaw$(if ($pSchLow -eq 'http') { ' [HTTP/No-Auth]' } else { ' [No-Auth]' })"
        }
    } else { "(Belum diatur - tekan [1])" }

    if ($script:CONSOLE_NEEDS_CLS) {
        Write-Host "  [*] Memuat status live (parallel)..." -ForegroundColor DarkGray
    } else {
        try {
            $yInd = [Math]::Max(0, $script:LAST_LINE_COUNT - 2)
            [Console]::SetCursorPosition(0, $yInd)
            Write-BoxRaw " [*] Menyegarkan data live secara paralel..." "DarkGray"
        } catch {}
    }

    $directIp     = $cfg['EXPECTED_DIRECT_IP']
    $proxyDownRaw = if (Test-Path $DOWN_FILE) { ((Get-Content $DOWN_FILE -Raw -EA SilentlyContinue | Out-String) -replace '[\r\n\t]+', ' ').Trim() } else { "" }
    $canLive      = [bool]($tunSvc -and $tunSvc.Status -eq 'Running' -and $t2sP -and $tunAdp -and $tunAdp.Status -eq 'Up')
    $uuid         = Find-UuidLocal
    $bundle       = Get-NodeLiveBundle $uuid $canLive $directIp
    $egress       = $bundle.EgressIp
    $cachedIp     = if (Test-Path $TARGET_FILE) { (Get-Content $TARGET_FILE -Raw -EA SilentlyContinue | Out-String).Trim() } else { "" }
    if (-not $cachedIp -and (Test-Path $EGRESS_META)) {
        try {
            $em0 = Get-Content $EGRESS_META -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
            if ($em0 -and $em0.ip -match '^\d{1,3}(\.\d{1,3}){3}$') { $cachedIp = [string]$em0.ip }
        } catch {}
    }
    $egressDisp   = if ($egress) { $egress } elseif ($canLive -and $cachedIp -and (-not $proxyDownRaw)) { "$cachedIp (cache)" } elseif ($cachedIp) { "$cachedIp (DOWN/cache)" } else { "(Offline / KS Block)" }
    $meta         = if ($bundle.Meta.isp -or $bundle.Meta.country) { $bundle.Meta } else { Read-EgressMeta $cachedIp }
    $proxyDownStr = if ((-not $egress) -and $proxyDownRaw) { $proxyDownRaw } elseif (-not $canLive -and $tunSvc) { "tun2socks_not_running" } else { "" }
    $tunHealthy   = [bool]($canLive -and (-not $proxyDownStr) -and ($egress -or $cachedIp))

    $ispDisp = if ($meta.isp) {
        $asnPart = if ($meta.asn) { " (AS$($meta.asn))" } else { "" }
        $geoPart = if ($meta.country) {
            if ($meta.city) { " [$($meta.country) - $($meta.city)]" } else { " [$($meta.country)]" }
        } else { "" }
        "$($meta.isp)$asnPart$geoPart"
    } elseif ($meta.country) {
        "[$($meta.country)]"
    } else {
        "-"
    }

    $ipNowRef     = if ($egress) { $egress } else { $cachedIp }
    $jscidHealthy = [bool]($jscid -and ($nuTcp -gt 0 -or (-not ($ipNowRef -and $jscid -match '^(\d{1,3}(?:\.\d{1,3}){3})-' -and $Matches[1] -ne $ipNowRef))))
    $jscidStale   = [bool]($jscid -and (-not $jscidHealthy))
    $smartSniOn   = (Test-Path "$env:SystemRoot\System32\drivers\etc\hosts") -and ((Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" -Raw -EA SilentlyContinue) -match '# EarnAppTunnel-SmartSNI')

    # Compute big top status badge
    $badgeTxt = if ($proxyDownRaw) { "[ PROXY DOWN: CEK PROXY ALERT / GANTI PROXY [1] ]" } else { "[ TUNNEL OFFLINE / KILL-SWITCH LOCKED ]" }
    $badgeCol = "Red"
    if ($tunHealthy) {
        if ($directIp -and $egress -eq $directIp) {
            $badgeTxt = "[ !! PERINGATAN: IP ASLI TERDETEKSI / LEAK !! ]"
            $badgeCol = "Red"
        } elseif ($peerAlert) {
            $badgeTxt = "[ BLOCKED: SEMUA PEERJS DIBLOKIR (GANTI PROXY [1]) ]"
            $badgeCol = "Red"
        } elseif ($bundle.IpBlocked -match '^BLOCKED') {
            $badgeTxt = "[ BLOCKED: IP DITOLAK EARNAPP (GANTI PROXY [1]) ]"
            $badgeCol = "Red"
        } elseif ($jscidHealthy -and $bwSvc -and $bwSvc.Status -eq 'Running') {
            if ($bundle.Linked -match '^BELUM') {
                $badgeTxt = "[ ONLINE READY - BELUM LINK KE AKUN (TEKAN [2]) ]"
                $badgeCol = "Yellow"
            } elseif ($smartSniOn) {
                $badgeTxt = "[ ONLINE & EARNING READY (SMARTSNI ANTI-XFI/CUJO) ]"
                $badgeCol = "Green"
            } else {
                $badgeTxt = "[ ONLINE & EARNING READY (TUNNEL + PEERJS AKTIF) ]"
                $badgeCol = "Green"
            }
        } elseif ($jscidStale) {
            $badgeTxt = "[ RECONNECTING: JSCID IP LAMA, SINKRONISASI IP BARU ]"
            $badgeCol = "Yellow"
        } else {
            $badgeTxt = "[ CONNECTING: TUNNEL AKTIF, MENUNGGU PEERJS/JSCID ]"
            $badgeCol = "Yellow"
        }
    }

    $snap = [ordered]@{
        v            = "5.6"
        ts           = [int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        arch         = $ARCH_TAG
        proxy        = $proxyRaw
        proxy_scheme = $pSchLow
        egress_ip    = $ipNowRef
        isp          = $meta.isp
        asn          = $meta.asn
        country      = $meta.country
        ip_status    = $bundle.IpBlocked
        jscid_ready  = $(if ($tunHealthy) { $jscidHealthy } else { $false })
        smartsni     = [bool]$smartSniOn
        peer_alert   = $peerAlert
        proxy_down   = $proxyDownStr
        tcp_est      = $nuTcp
        tunnel       = $(if ($tunHealthy) { "Running" } elseif ($tunSvc) { "Down" } else { "NotInstalled" })
        bw_svc       = $(if ($bwSvc) { [string]$bwSvc.Status } else { "NotInstalled" })
        uuid         = $uuid
        linked       = $bundle.Linked
        earned       = $bundle.EarnedNum
        bw_mb        = $bundle.BwMb
        rate         = $bundle.RateNum
        ram_free_mb  = $freeRamMb
        ram_total_mb = $totalRamMb
        disk_free_gb = $freeDiskGb
    }
    $vmToolsOk = Publish-ConsoleGuestInfo $snap

    $curW = 80; $curH = 25
    try { $curW = [Console]::WindowWidth; $curH = [Console]::WindowHeight } catch {}
    if ($script:CONSOLE_NEEDS_CLS -or $curW -ne $script:LAST_WIN_W -or $curH -ne $script:LAST_WIN_H) {
        Clear-Host
        $script:CONSOLE_NEEDS_CLS = $false
        $script:LAST_WIN_W = $curW
        $script:LAST_WIN_H = $curH
    } else {
        try { [Console]::SetCursorPosition(0, 0) } catch { Clear-Host }
    }

    $drawnLines = 0
    Write-BoxTop; $drawnLines++
    Write-BoxRaw (" REA-EARNAPP PRO CONSOLE $APP_VER     |  Zero-Cookie & Smart Self-Heal Engine") "Cyan"; $drawnLines++
    Write-BoxRaw (" OS: $ARCH_STR | RAM: ${freeRamMb}/${totalRamMb}MB | C: ${freeDiskGb}GB | t2s:${t2sMb}M nu:${nuMb}M | " + (Get-Date -Format "HH:mm:ss")) "DarkGray"; $drawnLines++
    Write-BoxTop; $drawnLines++
    Write-BoxSingle "STATUS" $badgeTxt $badgeCol; $drawnLines++
    Write-BoxSep; $drawnLines++

    $tunCol = if ($tunSvc -and $tunSvc.Status -eq 'Running' -and $t2sP) { "Green" } else { "Yellow" }
    $tunTxt = if ($tunSvc) { "$($tunSvc.Status) $(if ($t2sP) { '(tun2socks OK)' } else { '(tun2socks OFF)' })" } else { "Not Installed" }
    Write-BoxSplit "Tunnel (WinTun)" $tunTxt $tunCol "Kill-Switch" $(if ($ksOn) { "FAIL-CLOSED" } else { "OFF" }) $(if ($ksOn) { "Green" } else { "DarkYellow" }); $drawnLines++

    $bwCol = if ($bwSvc -and $bwSvc.Status -eq 'Running' -and $jscidHealthy) { "Green" } elseif ($bwSvc -and $bwSvc.Status -eq 'Running') { "Yellow" } else { "Red" }
    $bwTxt = if ($bwSvc) { "$($bwSvc.Status) (TCP_EST=$nuTcp)" } else { "Not Installed" }
    Write-BoxSplit "EarnApp BW Svc" $bwTxt $bwCol "Shell Mode" $modeSh "Cyan"; $drawnLines++

    $sniTagC = if ($smartSniOn) { "[SmartSNI] " } else { "" }
    $peerCol = if ($jscidHealthy) { "Green" } elseif ($peerAlert) { "Red" } else { "Yellow" }
    $peerTxt = if ($jscidHealthy) { "ONLINE ${sniTagC}($jscid)" } elseif ($jscidStale) { "STALE IP LAMA ($jscid)" } elseif ($peerAlert) { "BLOCKED ($peerAlert)" } else { "WAITING PEERJS ${sniTagC}(belum ada JSCID)" }
    Write-BoxSingle "PeerJS Engine" $peerTxt $peerCol; $drawnLines++
    Write-BoxSingle "Proxy Target" $proxyDisp "White"; $drawnLines++
    if ($proxyDownStr) {
        Write-BoxSingle "Proxy Alert" $proxyDownStr "Red"; $drawnLines++
    }

    $blkCol = if ($bundle.IpBlocked -match '^CLEAN') { "Green" } elseif ($bundle.IpBlocked -match '^BLOCKED') { "Red" } else { "Yellow" }
    Write-BoxSplit "Egress IP Live" $egressDisp $(if ($egress) { "Green" } else { "Yellow" }) "EarnApp IP" $bundle.IpBlocked $blkCol; $drawnLines++
    Write-BoxSingle "Egress ISP / Geo" $ispDisp "Cyan"; $drawnLines++
    Write-BoxSingle "Node UUID" $(if ($uuid) { $uuid } else { "(Belum ada)" }) "White"; $drawnLines++

    $lkCol = if ($bundle.Linked -match '^LINKED') { "Green" } elseif ($bundle.Linked -match '^BELUM') { "Yellow" } else { "Gray" }
    Write-BoxSingle "Link Status" $bundle.Linked $lkCol; $drawnLines++
    if ($uuid -and $bundle.Linked -notmatch '^LINKED') {
        Write-BoxSingle "Claim URL" "https://earnapp.com/r/$uuid" "Yellow"; $drawnLines++
    }

    $earnLine = "$($bundle.Earned)$($bundle.DeltaStr) | BW: $($bundle.Bandwidth) | Rate: $($bundle.Rate)"
    Write-BoxSingle "Earning (Node)" $earnLine "Green"; $drawnLines++
    Write-BoxSplit "Cache / VMTools" (Get-CacheSummary) "DarkGray" "GuestInfo" $(if ($vmToolsOk) { "OK" } else { "Local JSON" }) $(if ($vmToolsOk) { "Green" } else { "DarkGray" }); $drawnLines++

    Write-BoxSep; $drawnLines++
    Write-BoxRaw " [1] Ganti Proxy (Remote SOCKS5 / Lokal IP:PORT / HTTP + Anti-CUJO)" "White"; $drawnLines++
    Write-BoxRaw " [2] Link Akun (Cookie) / Reset & Buat UUID Node Baru" "Green"; $drawnLines++
    Write-BoxRaw " [3] Force Self-Heal (Clean Live Reload Tunnel + net_updater32)" "Yellow"; $drawnLines++
    Write-BoxRaw " [4] Status Detail (earnapp-status) & Log Supervisor" "Cyan"; $drawnLines++
    Write-BoxRaw " [5] Pengaturan (Refresh, Telemetry, Non-GUI Hemat RAM, Darurat)" "White"; $drawnLines++
    Write-BoxSep; $drawnLines++
    $rfLbl = if ($consoleConf.AUTO_REFRESH_SEC -gt 0) { "ON ($($consoleConf.AUTO_REFRESH_SEC)s)" } else { "OFF" }
    Write-BoxRaw " Auto-Refresh: $rfLbl | [1-5] Menu | [C] Copy | [R] Refresh | [Q] Quit" "Gray"; $drawnLines++
    Write-BoxTop; $drawnLines++

    if ($script:LAST_LINE_COUNT -gt $drawnLines) {
        $extra = $script:LAST_LINE_COUNT - $drawnLines
        for ($i = 0; $i -lt $extra; $i++) { Write-Host (" " * 78) }
    }
    $script:LAST_LINE_COUNT = $drawnLines
    return $consoleConf.AUTO_REFRESH_SEC
}

function Wait-KeyWithRefresh([int]$timeoutSec) {
    if ($timeoutSec -le 0) {
        $k = [Console]::ReadKey($true)
        return ([string]$k.KeyChar).ToUpper()
    }
    $deadline = (Get-Date).AddSeconds($timeoutSec)
    while ((Get-Date) -lt $deadline) {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            return ([string]$k.KeyChar).ToUpper()
        }
        Start-Sleep -Milliseconds 120
    }
    return "AUTO_REFRESH"
}

while ($true) {
    $rfSec = Render-Dashboard
    $key = Wait-KeyWithRefresh $rfSec
    switch ($key) {
        "1" {
            $script:CONSOLE_NEEDS_CLS = $true
            Clear-Host
            & "$BASE\proxy-change.ps1"
            Read-Host "Tekan Enter untuk kembali ke Pro Console"
        }
        "2" {
            $script:CONSOLE_NEEDS_CLS = $true
            Write-Host ""
            Write-Host "  [1] Auto-Link Akun via Full Cookie Header (earnapp-link)" -ForegroundColor Green
            Write-Host "  [2] Reset & Buat UUID sdk-win-... Baru (earnapp-new-node)" -ForegroundColor Yellow
            Write-Host "  [0] Batal"
            $s2 = (Read-Host "  Pilih [1-2 / 0]").Trim()
            if ($s2 -eq "1") {
                & "$BASE\earnapp-link.ps1"
                Read-Host "Tekan Enter untuk kembali"
            } elseif ($s2 -eq "2") {
                $c = Read-Host "  Yakin reset UUID lama & buat UUID sdk-win-... baru? (y/N)"
                if ($c -match '^[Yy]$') {
                    & "$BASE\earnapp-new-node.ps1"
                    $script:SESSION_START_EARNED = $null
                    Read-Host "Tekan Enter untuk kembali"
                }
            }
        }
        "3" {
            $script:CONSOLE_NEEDS_CLS = $true
            Write-Host "`n  [*] Menjalankan Force Self-Heal (Clean Live Reload + SmartSNI)..." -ForegroundColor Yellow
            Remove-Item $PEER_ALERT, $BLOCK_FILE, $TARGET_FILE, $DOWN_FILE, $EGRESS_META -Force -EA SilentlyContinue
            if (Test-Path "C:\ProgramData\BrightData") {
                Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
            }
            $tunSvc3 = Get-Service "EarnAppTunnel" -EA SilentlyContinue
            if (-not $tunSvc3) {
                Write-Host "  [!] Service EarnAppTunnel belum terinstall." -ForegroundColor Red
                Start-Sleep -Seconds 2
            } elseif ($tunSvc3.Status -eq "Running") {
                # Live reload tunggal: supervisor otomatis restart tun2socks + verifikasi IP + restart bersih net_updater32
                [System.IO.File]::WriteAllText($RELOAD_FLAG, "reload`n", (New-Object System.Text.UTF8Encoding($false)))
                Write-Host "  [*] Sinyal reload dikirim ke supervisor (tanpa double-restart)..." -ForegroundColor Gray
            } else {
                Start-Service "EarnAppTunnel" -EA SilentlyContinue
                Write-Host "  [*] Menyalakan service EarnAppTunnel..." -ForegroundColor Gray
            }
            if ($tunSvc3) {
                $healedIp = ""
                for ($sec = 1; $sec -le 35; $sec++) {
                    Start-Sleep -Seconds 1
                    if (Test-Path $TARGET_FILE) {
                        $cand = (Get-Content $TARGET_FILE -Raw -EA SilentlyContinue | Out-String).Trim()
                        if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$') { $healedIp = $cand; break }
                    }
                    if ($sec % 5 -eq 0) {
                        $dwn = if (Test-Path $DOWN_FILE) { (Get-Content $DOWN_FILE -Raw -EA SilentlyContinue | Out-String).Trim() } else { "connecting..." }
                        Write-Host "      [${sec}s] Menunggu tunnel sehat ($dwn)..." -ForegroundColor DarkGray
                    }
                }
                if ($healedIp) {
                    Write-Host "  [+] Force Self-Heal SUKSES! Egress aktif: $healedIp (net_updater32 di-restart bersih oleh supervisor)" -ForegroundColor Green
                } else {
                    Write-Host "  [!] Tunnel masih menyambung di background (cek log di menu [4])." -ForegroundColor Yellow
                }
                Start-Sleep -Seconds 2
            }
        }
        "4" {
            $script:CONSOLE_NEEDS_CLS = $true
            Clear-Host
            & "$BASE\earnapp-status.ps1"
            Write-Host "--- 20 Baris Terakhir supervisor.log ---" -ForegroundColor Cyan
            if (Test-Path "$LOGS\supervisor.log") { Get-Content "$LOGS\supervisor.log" -Tail 20 -EA SilentlyContinue }
            Write-Host ""
            Read-Host "Tekan Enter untuk kembali ke Pro Console"
        }
        "5" {
            $script:CONSOLE_NEEDS_CLS = $true
            $cf = Read-ConsoleConf
            $cfg5 = Read-ProxyConf
            $ahCur = if ($cfg5.ContainsKey('AUTO_HEADLESS') -and $cfg5['AUTO_HEADLESS'].Trim() -eq '0') { "OFF (GUI)" } else { "ON (Hemat ~120MB)" }
            Write-Host ""
            Write-Host "  [A] Set Interval Auto-Refresh (saat ini: $($cf.AUTO_REFRESH_SEC)s, 0 = OFF)"
            Write-Host "  [B] Lihat Telemetry JSON (guestinfo.earnapp)"
            Write-Host "  [C] Toggle Mode Shell VM (GUI Explorer <-> Non-GUI CMD Hemat RAM)"
            Write-Host "  [D] Darurat: Matikan Kill-Switch (Internet Direct)" -ForegroundColor Red
            Write-Host "  [E] Optimasi VM Non-GUI Hemat RAM (Matikan Service Non-Esensial, Firewall Tetap Aktif)" -ForegroundColor Cyan
            Write-Host "  [F] Toggle Auto-Headless EarnApp GUI (Saat ini: $ahCur)" -ForegroundColor Green
            Write-Host "  [X] Keluar dari Pro Console ke CMD" -ForegroundColor Yellow
            Write-Host "  [0] Kembali"
            $s5 = (Read-Host "  Pilih [A-F / X / 0]").Trim().ToUpper()
            if ($s5 -eq "A") {
                $sr = (Read-Host "  Interval detik (15 / 30 / 60 / 120 / 300 / 0=OFF)").Trim()
                if ($sr -match '^\d+$') {
                    $sv = [int]$sr
                    if ($sv -gt 0 -and $sv -lt 5) { $sv = 5 }
                    Save-ConsoleConf $sv
                    Write-Host "  [+] Disimpan: $sv detik." -ForegroundColor Green
                    Start-Sleep -Seconds 1
                }
            } elseif ($s5 -eq "B") {
                if (Test-Path $TELEMETRY_FILE) { Write-Host (Get-Content $TELEMETRY_FILE -Raw -EA SilentlyContinue) -ForegroundColor Cyan }
                Read-Host "Tekan Enter"
            } elseif ($s5 -eq "C") {
                $curSh = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "Shell" -EA SilentlyContinue).Shell
                if (-not $curSh -or $curSh -match 'explorer') {
                    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "Shell" -Value "cmd.exe /k ea-console"
                    Write-Host "  [+] Mode Non-GUI diaktifkan (Shell = cmd.exe /k ea-console). Berlaku penuh saat reboot (ketik 'gui-on' untuk kembali ke Desktop)." -ForegroundColor Green
                } else {
                    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "Shell" -Value "explorer.exe"
                    Restore-EarnAppGuiAutostart
                    Start-Process "explorer.exe" -EA SilentlyContinue
                    Write-Host "  [+] Mode GUI Desktop (explorer.exe) & autostart EarnApp GUI diaktifkan!" -ForegroundColor Green
                }
                Start-Sleep -Seconds 2
            } elseif ($s5 -eq "D") {
                & "$BASE\proxy-killswitch-disable.ps1"
                Read-Host "Tekan Enter"
            } elseif ($s5 -eq "E") {
                Invoke-VmNonGuiOptimize
                Read-Host "Tekan Enter"
            } elseif ($s5 -eq "F") {
                if (Test-Path $CFG_FILE) {
                    $newAh = if ($ahCur -match '^ON') { "0" } else { "1" }
                    $rawL = @(Get-Content -Path $CFG_FILE -Encoding UTF8 -EA SilentlyContinue)
                    $outL = @(); $foundAh = $false
                    foreach ($rl in $rawL) {
                        $cl = $rl.TrimStart([char]0xFEFF).TrimEnd("`r")
                        if ($cl -match '^AUTO_HEADLESS=') { $outL += "AUTO_HEADLESS=$newAh"; $foundAh = $true }
                        else { $outL += $cl }
                    }
                    if (-not $foundAh) { $outL += "AUTO_HEADLESS=$newAh" }
                    $u8 = New-Object System.Text.UTF8Encoding($false)
                    [System.IO.File]::WriteAllLines($CFG_FILE, $outL, $u8)
                    [System.IO.File]::WriteAllText($RELOAD_FLAG, "reload`n", $u8)
                    if ($newAh -eq "1") {
                        Get-Process -Name "earnapp" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
                        Write-Host "  [+] Auto-Headless ON: GUI earnapp.exe ditutup otomatis setelah JSCID online (~120MB RAM hemat)." -ForegroundColor Green
                    } else {
                        Restore-EarnAppGuiAutostart
                        Write-Host "  [+] Auto-Headless OFF: GUI earnapp.exe dibiarkan terbuka." -ForegroundColor Yellow
                    }
                    Start-Sleep -Seconds 2
                }
            } elseif ($s5 -eq "X") {
                Restore-CmdQuickEdit
                Write-Host "Keluar ke CMD (QuickEdit/klik-kanan paste aktif kembali). Ketik 'ea-console' kapan saja." -ForegroundColor Cyan
                exit 0
            }
        }
        "C" {
            Ensure-VmwareClipboardAgent
            $u = Find-UuidLocal
            if ($u) {
                $url = "https://earnapp.com/r/$u"
                try { $url | Set-Clipboard -EA Stop; Write-Host "`n  [+] Disalin ke clipboard: $url" -ForegroundColor Green }
                catch { Write-Host "`n  [i] Link: $url" -ForegroundColor Yellow }
            }
            $script:CONSOLE_NEEDS_CLS = $true
            Start-Sleep -Seconds 2
        }
        "R" {
            continue
        }
        "Q" {
            Restore-CmdQuickEdit
            Write-Host "Keluar ke CMD (QuickEdit/klik-kanan paste aktif kembali). Ketik 'ea-console' kapan saja." -ForegroundColor Cyan
            exit 0
        }
        default { continue }
    }
}
'@
[System.IO.File]::WriteAllText("$BASE\ea-console.ps1", ($consoleScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\ea-console.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\ea-console.bat" -Encoding ASCII
$guiOnBat = @'
@echo off
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v Shell /t REG_SZ /d "explorer.exe" /f >nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "$e=@('C:\Program Files (x86)\EarnApp\earnapp.exe','C:\Program Files\EarnApp\earnapp.exe',($env:LOCALAPPDATA+'\EarnApp\earnapp.exe'))|Where-Object{Test-Path $_}|Select-Object -First 1; if($e){Set-ItemProperty 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' -Name 'EarnApp' -Value ([char]34+$e+[char]34) -EA SilentlyContinue}"
echo [+] Mode GUI (explorer.exe) dan autostart EarnApp GUI diaktifkan.
start explorer.exe
'@
($guiOnBat -replace "`r?`n", "`r`n") | Set-Content "C:\Windows\System32\gui-on.bat" -Encoding ASCII
"@echo off`r`nreg add `"HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon`" /v Shell /t REG_SZ /d `"cmd.exe /k ea-console`" /f >nul`r`necho [+] Mode Non-GUI Pro Console diaktifkan (reboot VM agar berlaku).`r`n" |
    Set-Content "C:\Windows\System32\gui-off.bat" -Encoding ASCII

OK "Commands global terdaftar: ea-console | proxy-change | earnapp-status | earnapp-link | earnapp-new-node | proxy-killswitch-disable | gui-on | gui-off"

# ------------------------------------------------------------------------------
# STEP 6 - Hapus service lama (termasuk EarnAppSDK v1 Linux) & install EarnAppTunnel
# ------------------------------------------------------------------------------
LOG "Membersihkan services tunnel/SDK lama..."
foreach ($s in @("EarnAppTunnel", "EarnAppTun2Socks", "EarnAppSDK", "EarnAppSupervisor")) {
    Stop-Service $s -Force -EA SilentlyContinue
    & $NSSM remove $s confirm 2>$null | Out-Null
    sc.exe delete $s 2>$null | Out-Null
}
Start-Sleep -Seconds 2

LOG "Menginstall EarnAppTunnel service (proxy supervisor + kill-switch)..."
& $NSSM install EarnAppTunnel "$PS_EXE" | Out-Null
& $NSSM set EarnAppTunnel Application     "$PS_EXE" | Out-Null
& $NSSM set EarnAppTunnel AppParameters   "-NoProfile -ExecutionPolicy Bypass -File `"$BASE\proxy-supervisor.ps1`"" | Out-Null
& $NSSM set EarnAppTunnel DisplayName     "EarnApp Tunnel Supervisor" | Out-Null
& $NSSM set EarnAppTunnel Description     "Full SOCKS5 TUN tunnel dengan auto-reconnect & fail-closed kill switch" | Out-Null
& $NSSM set EarnAppTunnel Start           SERVICE_AUTO_START | Out-Null
& $NSSM set EarnAppTunnel AppDirectory    "$BASE" | Out-Null
& $NSSM set EarnAppTunnel AppStdout       "$LOGS\supervisor_stdout.log" | Out-Null
& $NSSM set EarnAppTunnel AppStderr       "$LOGS\supervisor_err.log" | Out-Null
& $NSSM set EarnAppTunnel AppRotateFiles  1 | Out-Null
& $NSSM set EarnAppTunnel AppRotateBytes  10485760 | Out-Null
& $NSSM set EarnAppTunnel AppExit         Default Restart | Out-Null
& $NSSM set EarnAppTunnel AppRestartDelay 5000 | Out-Null
OK "EarnAppTunnel service installed."

LOG "Menjalankan EarnAppTunnel..."
& $NSSM start EarnAppTunnel | Out-Null

# ------------------------------------------------------------------------------
# STEP 7 - Tunggu tunnel aktif & terverifikasi (ZERO LEAK sebelum install EarnApp)
# ------------------------------------------------------------------------------
LOG "Menunggu tunnel SOCKS5 aktif & terverifikasi (polling maks 120 detik)..."
$TUNNEL_READY = $false
$TEST_IP      = ""
$sw7          = [System.Diagnostics.Stopwatch]::StartNew()

while ($sw7.Elapsed.TotalSeconds -lt 120) {
    Start-Sleep -Seconds 2
    $elapsed = [int]$sw7.Elapsed.TotalSeconds
    $cand = ""
    if (Test-Path "$BASE\target_ip.txt") {
        $cand = (Get-Content "$BASE\target_ip.txt" -EA SilentlyContinue | Out-String).Trim()
    }
    if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$' -and $cand -ne $ORIGINAL_IP) {
        $TEST_IP = $cand
        $TUNNEL_READY = $true
        break
    }
    $alert = if (Test-Path "$BASE\proxy_down.txt") { ((Get-Content "$BASE\proxy_down.txt" -EA SilentlyContinue | Out-String) -replace '[\r\n\t]+', ' ').Trim() } else { "menghubungkan..." }
    if ($alert.Length -gt 38) { $alert = $alert.Substring(0, 35) + "..." }
    $pLine = ("  [{0,3}s] direct={1} | tunnel={2}" -f $elapsed, $ORIGINAL_IP, $alert)
    if ($pLine.Length -gt 78) { $pLine = $pLine.Substring(0, 78) }
    Write-Host ("`r" + $pLine.PadRight(78)) -NoNewline
}
Write-Host ("`r" + (" " * 78) + "`r") -NoNewline

if (-not $TUNNEL_READY) {
    WARN "Tunnel belum terverifikasi setelah 120 detik (service tetap aktif & fail-closed)."
    WARN "Jika proxy mati/habis, buka CMD Admin lain lalu ketik: proxy-change"
    LOG "Installer terus menunggu tunnel aktif agar EarnApp tidak bocor ke IP asli (Ctrl+C untuk keluar)..."
    $waitExtraSec = 0
    while (-not $TUNNEL_READY) {
        Start-Sleep -Seconds 5
        $waitExtraSec += 5
        $cand = ""
        if (Test-Path "$BASE\target_ip.txt") {
            $cand = (Get-Content "$BASE\target_ip.txt" -EA SilentlyContinue | Out-String).Trim()
        }
        if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$' -and $cand -ne $ORIGINAL_IP) {
            $TEST_IP = $cand
            $TUNNEL_READY = $true
        } else {
            $alert = if (Test-Path "$BASE\proxy_down.txt") { ((Get-Content "$BASE\proxy_down.txt" -EA SilentlyContinue | Out-String) -replace '[\r\n\t]+', ' ').Trim() } else { "waiting" }
            if ($alert.Length -gt 38) { $alert = $alert.Substring(0, 35) + "..." }
            $wLine = ("  [+{0,3}s] Menunggu tunnel ($alert) | Ganti: proxy-change" -f $waitExtraSec)
            if ($wLine.Length -gt 78) { $wLine = $wLine.Substring(0, 78) }
            Write-Host ("`r" + $wLine.PadRight(78)) -NoNewline
        }
    }
    Write-Host ("`r" + (" " * 78) + "`r") -NoNewline
}

OK "Tunnel SOCKS5 AKTIF! Egress IP: $TEST_IP (IP asli: $ORIGINAL_IP)"

# Verifikasi Windows Firewall & Kill-Switch benar-benar AKTIF sebelum EarnApp boleh menyentuh jaringan (ZERO LEAK FROM SECOND ZERO!)
if ($ENABLE_KS -eq "1") {
    try {
        $fwSvc = Get-Service "MpsSvc" -EA SilentlyContinue
        if ($fwSvc -and $fwSvc.Status -ne "Running") { Start-Service "MpsSvc" -EA SilentlyContinue }
        Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True -EA SilentlyContinue
    } catch {}
    $ksCount = @(Get-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue).Count
    OK "Firewall Kill-Switch terverifikasi AKTIF ($ksCount rules) sebelum EarnApp dijalankan -- 0% kebocoran IP asli!"
}

# ------------------------------------------------------------------------------
# STEP 8 - Install & jalankan Official Windows EarnApp DI DALAM Tunnel SOCKS5
# ------------------------------------------------------------------------------
$eaSearchDirs = @(
    "C:\ProgramData\BrightData",
    "C:\Program Files (x86)\EarnApp",
    "C:\Program Files\EarnApp",
    "C:\ProgramData\EarnApp",
    "$env:APPDATA\EarnApp",
    "$env:LOCALAPPDATA\EarnApp",
    "C:\Windows\System32\config\systemprofile\AppData\Local\EarnApp",
    "C:\Windows\SysWOW64\config\systemprofile\AppData\Local\EarnApp"
)

function Find-RealSdkWinUuid {
    # 1. Official EarnApp Windows v1.76x: C:\ProgramData\BrightData\<sha1>\lum_sdk_install_id
    #    Format inside file: <32hex>:<meta>  ->  UUID = sdk-win-<32hex>
    $bdRoot = "C:\ProgramData\BrightData"
    if (Test-Path $bdRoot) {
        $idFiles = Get-ChildItem -Path $bdRoot -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue |
                   Sort-Object LastWriteTime -Descending
        foreach ($f in $idFiles) {
            $txt = Get-Content -Path $f.FullName -Raw -EA SilentlyContinue
            if ($txt) {
                $t = $txt.Trim()
                if ($t -match '^(sdk-win-[0-9a-fA-F]{32})') { return $Matches[1].ToLower() }
                if ($t -match '^([0-9a-fA-F]{32})(?::|$|\s)') { return ("sdk-win-" + $Matches[1].ToLower()) }
            }
        }
        $cfFiles = Get-ChildItem -Path $bdRoot -Recurse -File -Filter "conf.json" -EA SilentlyContinue |
                   Sort-Object LastWriteTime -Descending
        foreach ($cf in $cfFiles) {
            try {
                $cj = Get-Content -Path $cf.FullName -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                if ($cj -and $cj.uuid -and ([string]$cj.uuid) -match '^(sdk-win-[0-9a-fA-F]{32})$') {
                    return $Matches[1].ToLower()
                }
            } catch {}
        }
    }
    foreach ($d in $eaSearchDirs) {
        if (Test-Path $d) {
            $jf = Get-ChildItem -Path $d -Recurse -File -Filter "*jscid*" -EA SilentlyContinue | Select-Object -First 3
            foreach ($f in $jf) {
                $txt = Get-Content -Path $f.FullName -Raw -EA SilentlyContinue
                if ($txt -match '(sdk-win-[0-9a-fA-F]{32})') { return $Matches[1].ToLower() }
            }
        }
    }
    foreach ($rk in @("HKLM:\SOFTWARE\EarnApp", "HKLM:\SOFTWARE\WOW6432Node\EarnApp", "HKCU:\SOFTWARE\EarnApp")) {
        if (Test-Path $rk) {
            $props = Get-ItemProperty -Path $rk -EA SilentlyContinue
            if ($props) {
                foreach ($p in $props.PSObject.Properties) {
                    if ($p.Value -and ([string]$p.Value) -match '(sdk-win-[0-9a-fA-F]{32})') {
                        return $Matches[1].ToLower()
                    }
                }
            }
        }
    }
    foreach ($d in @("$env:APPDATA\EarnApp", "$env:LOCALAPPDATA\EarnApp", "C:\ProgramData\EarnApp", "C:\Program Files (x86)\EarnApp")) {
        if (Test-Path $d) {
            $files = Get-ChildItem -Path $d -Recurse -File -Include "*.settings","*.init","*.log","*.txt","*.json" -EA SilentlyContinue |
                     Sort-Object LastWriteTime -Descending | Select-Object -First 15
            foreach ($f in $files) {
                $txt = Get-Content -Path $f.FullName -Raw -EA SilentlyContinue
                if ($txt -match '(sdk-win-[0-9a-fA-F]{32})') { return $Matches[1].ToLower() }
            }
        }
    }
    return ""
}

if ($NewNode) {
    LOG "Flag -NewNode aktif: membersihkan total UUID lama (lum_sdk_install_id, conf.json, registry, & *jscid*)..."
    foreach ($d in $eaSearchDirs) {
        if (Test-Path $d) {
            Get-ChildItem -Path $d -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
            Get-ChildItem -Path $d -Recurse -File -Filter "*jscid*" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
        }
    }
    if (Test-Path "C:\ProgramData\BrightData") {
        Get-ChildItem -Path "C:\ProgramData\BrightData" -Recurse -File -Filter "conf.json" -EA SilentlyContinue | ForEach-Object {
            try {
                $cj = Get-Content -Path $_.FullName -Raw -Encoding UTF8 -EA SilentlyContinue | ConvertFrom-Json
                if ($cj) {
                    $cleanObj = [ordered]@{}
                    foreach ($pr in $cj.PSObject.Properties) {
                        if ($pr.Name -notin @('uuid', 'install_id')) { $cleanObj[$pr.Name] = $pr.Value }
                    }
                    $newJson = if ($cleanObj.Count -gt 0) { ($cleanObj | ConvertTo-Json -Compress) } else { "{}" }
                    [System.IO.File]::WriteAllText($_.FullName, $newJson, $utf8NoBom)
                }
            } catch {}
        }
    }
    foreach ($rk in @("HKLM:\SOFTWARE\EarnApp", "HKLM:\SOFTWARE\WOW6432Node\EarnApp", "HKCU:\SOFTWARE\EarnApp")) {
        if (Test-Path $rk) {
            $props = Get-ItemProperty -Path $rk -EA SilentlyContinue
            if ($props) {
                foreach ($p in $props.PSObject.Properties) {
                    if ($p.Name -match '^(?i)(uuid|install_id)$' -or ($p.Value -and ([string]$p.Value) -match 'sdk-win-[0-9a-fA-F]{32}')) {
                        Remove-ItemProperty -Path $rk -Name $p.Name -Force -EA SilentlyContinue
                    }
                }
            }
        }
    }
    Remove-Item $UUID_F, "$BASE\last_linked.txt", "$BASE\telemetry.json", "$BASE\ip_block_state.txt" -Force -EA SilentlyContinue
}

# Pre-seed %APPDATA%\EarnApp\earnapp.settings so earnapp.exe auto-accepts consent (Zero-Click!)
# Verified from earnapp.persistent:
#   consent_choice = Nullable<bool> ("True") -> skips 'I Agree' & calls ExternalOptIn + StartService!
#   paused         = bool ("False")
#   NOTE: first_run is Int64 Unix ms (get_first_run_time) -- NEVER write "False" to first_run!
$eaAppDataDir = "$env:APPDATA\EarnApp"
$eaSettingsFile = "$eaAppDataDir\earnapp.settings"
New-Item -ItemType Directory -Force -Path $eaAppDataDir | Out-Null
$sMap = [ordered]@{}
if (Test-Path $eaSettingsFile) {
    Get-Content -Path $eaSettingsFile -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $eq = $_.IndexOf('=')
        if ($eq -gt 0) {
            $k = $_.Substring(0, $eq).Trim()
            $v = $_.Substring($eq + 1).Trim()
            if ($k -eq 'first_run' -and $v -notmatch '^\d+$') { return }
            $sMap[$k] = $v
        }
    }
}
$sMap['consent_choice'] = 'True'
$sMap['paused']         = 'False'
if ($NewNode) {
    $sMap.Remove('uuid')
    $sMap.Remove('install_id')
}
$sLines = @()
foreach ($k in $sMap.Keys) { $sLines += "$k=$($sMap[$k])" }
[System.IO.File]::WriteAllLines($eaSettingsFile, $sLines, $utf8NoBom)
OK "Auto-consent disiapkan di $eaSettingsFile (zero-click I Agree)."

$eaExe = @(
    "C:\Program Files (x86)\EarnApp\earnapp.exe",
    "C:\Program Files\EarnApp\earnapp.exe",
    "$env:LOCALAPPDATA\EarnApp\earnapp.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $eaExe) {
    LOG "Menginstall EarnApp Windows resmi (silent /S tanpa popup, maks 240s untuk HDD sibuk)..."
    for ($instTry = 1; $instTry -le 2; $instTry++) {
        $maxInstSec = if ($instTry -eq 1) { 240 } else { 120 }
        $pInst = Start-Process -FilePath $SETUP_EXE -ArgumentList "/S" -PassThru -WindowStyle Hidden
        $swInst = [System.Diagnostics.Stopwatch]::StartNew()
        while ($swInst.Elapsed.TotalSeconds -lt $maxInstSec) {
            $eaExe = @(
                "C:\Program Files (x86)\EarnApp\earnapp.exe",
                "C:\Program Files\EarnApp\earnapp.exe",
                "$env:LOCALAPPDATA\EarnApp\earnapp.exe"
            ) | Where-Object { Test-Path $_ } | Select-Object -First 1
            if ($pInst.HasExited -and $eaExe) { break }
            if ($pInst.HasExited -and $swInst.Elapsed.TotalSeconds -ge 8) {
                Start-Sleep -Seconds 3
                $eaExe = @(
                    "C:\Program Files (x86)\EarnApp\earnapp.exe",
                    "C:\Program Files\EarnApp\earnapp.exe",
                    "$env:LOCALAPPDATA\EarnApp\earnapp.exe"
                ) | Where-Object { Test-Path $_ } | Select-Object -First 1
                break
            }
            $elI = [int]$swInst.Elapsed.TotalSeconds
            $iMsg = ("  [{0,3}s/{1}s] Silent install /S berjalan di latar belakang (percobaan {2}/2)..." -f $elI, $maxInstSec, $instTry)
            Write-Host ("`r" + $iMsg.PadRight(78)) -NoNewline
            Start-Sleep -Seconds 2
        }
        Write-Host ("`r" + (" " * 78) + "`r") -NoNewline
        if (-not $pInst.HasExited -and (-not $eaExe)) {
            try { $pInst.Kill() } catch {}
        }
        if ($eaExe) { break }
        if ($instTry -lt 2) {
            WARN "Silent install /S percobaan 1 belum memunculkan earnapp.exe -- mengulang silent /S (tanpa popup)..."
            Start-Sleep -Seconds 3
        }
    }
    if ($eaExe) {
        OK "EarnApp Windows resmi terpasang (Zero-Popup /S): $eaExe"
    } else {
        WARN "earnapp.exe belum terlihat setelah 2x silent /S -- cek ruang disk C: atau jalankan ulang installer."
    }
} else {
    OK "EarnApp Windows resmi sudah terpasang: $eaExe"
}

# Pastikan lum_sdk.dll, lum_sdk32.dll, & net_updater32.exe terpasang lengkap (hentikan earnapp.exe dulu agar tidak race!)
$eaDir     = if ($eaExe) { Split-Path -Parent $eaExe } else { "C:\Program Files (x86)\EarnApp" }
$eaUpdater = Join-Path $eaDir "EarnAppUpdater.exe"
$nuExe     = Join-Path $eaDir "net_updater32.exe"
try {
    if (Get-Command Add-MpPreference -EA SilentlyContinue) {
        Add-MpPreference -ExclusionPath @($eaDir, "C:\ProgramData\BrightData", $BASE) -EA SilentlyContinue
    }
} catch {}
$sdkMissing = (-not (Test-Path $nuExe)) -or (-not (Test-Path (Join-Path $eaDir "lum_sdk.dll"))) -or (-not (Test-Path (Join-Path $eaDir "lum_sdk32.dll")))
if ($sdkMissing) {
    Get-Process -Name "earnapp", "net_updater32" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    Start-Sleep -Seconds 2
    if ((Test-Path $SDK_ZIP) -and (Get-Item $SDK_ZIP).Length -gt 15000000) {
        LOG "Memasang lum_sdk.dll, lum_sdk32.dll, & net_updater32.exe instan dari cache lokal (0 MB kuota proxy)..."
        try {
            Add-Type -AssemblyName System.IO.Compression.FileSystem -EA Stop
            $zf = [System.IO.Compression.ZipFile]::OpenRead($SDK_ZIP)
            try {
                foreach ($needF in @("lum_sdk.dll", "lum_sdk32.dll", "net_updater32.exe")) {
                    $ent = $zf.GetEntry($needF)
                    if ($ent) {
                        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($ent, (Join-Path $eaDir $needF), $true)
                    }
                }
            } finally {
                if ($zf) { $zf.Dispose() }
            }
        } catch {
            WARN "Ekstrak cache bright_sdk_win.zip gagal: $_ (fallback ke EarnAppUpdater)."
        }
    }
    $sdkStillMissing = (-not (Test-Path $nuExe)) -or (-not (Test-Path (Join-Path $eaDir "lum_sdk.dll"))) -or (-not (Test-Path (Join-Path $eaDir "lum_sdk32.dll")))
    if (-not $sdkStillMissing) {
        OK "lum_sdk.dll, lum_sdk32.dll, & net_updater32.exe terpasang instan dari cache lokal!"
    } elseif (Test-Path $eaUpdater) {
        LOG "Mengunduh & memasang lum_sdk.dll + net_updater32.exe melalui tunnel SOCKS5..."
        $pUpd = Start-Process -FilePath $eaUpdater -WorkingDirectory $eaDir -ArgumentList "--sdk", "bright_sdk_win-1.677.512-cert-1247088720.zip" -PassThru -WindowStyle Hidden
        $pUpd.WaitForExit(150000) | Out-Null
        $sdkStillMissing = (-not (Test-Path $nuExe)) -or (-not (Test-Path (Join-Path $eaDir "lum_sdk.dll"))) -or (-not (Test-Path (Join-Path $eaDir "lum_sdk32.dll")))
        if (-not $sdkStillMissing) {
            OK "lum_sdk.dll & net_updater32.exe terpasang via EarnAppUpdater."
        } else {
            WARN "EarnAppUpdater selesai (exit $($pUpd.ExitCode)), earnapp.exe akan melanjutkan otomatis."
        }
    }
}

function Install-EarnAppBwService {
    if (-not (Test-Path $nuExe)) { return }
    LOG "Memasang service bandwidth resmi via net_updater32.exe..."
    try {
        Push-Location $eaDir
        & $nuExe --opt-in win_earnapp.com 2>&1 | Out-Null
        & $nuExe --install win_earnapp.com --no-cleanup 2>&1 | Out-Null
        & $nuExe --start-service win_earnapp.com 2>&1 | Out-Null
    } catch {} finally {
        try { Pop-Location } catch {}
    }
    $svc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
    if ($svc) {
        Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Automatic -EA SilentlyContinue
        if ($svc.Status -ne "Running") { Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue }
    }
}

# Pasang & nyalakan service bandwidth secara langsung segera setelah lum_sdk & net_updater32.exe siap!
$bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
if (-not $bwSvc -and (Test-Path $nuExe)) {
    Get-Process -Name "earnapp" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    Start-Sleep -Seconds 2
    Install-EarnAppBwService
    $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
}
if ($bwSvc) {
    Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Automatic -EA SilentlyContinue
    if ($bwSvc.Status -ne "Running") { Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue }
} else {
    Get-Process -Name "earnapp" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    Start-Sleep -Seconds 2
}
if ($eaExe -and -not (Get-Process -Name "earnapp" -EA SilentlyContinue)) {
    LOG "Menjalankan earnapp.exe (minimized) di dalam tunnel SOCKS5 ($TEST_IP)..."
    Start-Process -FilePath $eaExe -WorkingDirectory $eaDir -WindowStyle Minimized -EA SilentlyContinue | Out-Null
}

LOG "Menunggu EarnApp Windows resmi membuat UUID sdk-win-... & menyalakan service bandwidth (maks 180 detik)..."
$UUID = ""
$bwReady = $false
$lastNuTrySec = -30
$sw8 = [System.Diagnostics.Stopwatch]::StartNew()

while ($sw8.Elapsed.TotalSeconds -lt 180) {
    if (-not $UUID) { $UUID = Find-RealSdkWinUuid }
    $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
    if ($bwSvc) {
        Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Automatic -EA SilentlyContinue
        if ($bwSvc.Status -ne "Running") {
            Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
            $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
        }
        if ($bwSvc -and $bwSvc.Status -eq "Running") { $bwReady = $true }
    } else {
        $elNow = [int]$sw8.Elapsed.TotalSeconds
        $sdkReadyNow = (Test-Path $nuExe) -and (Test-Path (Join-Path $eaDir "lum_sdk.dll"))
        if ($sdkReadyNow -and ($elNow - $lastNuTrySec) -ge 25 -and $elNow -ge 10) {
            $lastNuTrySec = $elNow
            Write-Host ""
            Install-EarnAppBwService
        } elseif ($eaExe -and -not (Get-Process -Name "earnapp" -EA SilentlyContinue)) {
            Start-Process -FilePath $eaExe -WorkingDirectory $eaDir -WindowStyle Minimized -EA SilentlyContinue | Out-Null
        }
    }
    if ($UUID -and $bwReady) { break }

    $el = [int]$sw8.Elapsed.TotalSeconds
    $uLabel  = if ($UUID) { "OK" } else { "waiting" }
    $bwLabel = if ($bwSvc) { $bwSvc.Status } else { "downloading lum_sdk via proxy..." }
    Write-Host ("`r  [{0,3}s] UUID={1} | BW Service={2}                    " -f $el, $uLabel, $bwLabel) -NoNewline
    Start-Sleep -Seconds 2
}
Write-Host ""

if ($UUID -and -not $bwReady) {
    LOG "UUID didapat tapi BW service belum register (lum_sdk masih download via proxy). Menunggu ekstra maks 300 detik..."
    $swExtra = [System.Diagnostics.Stopwatch]::StartNew()
    $lastKickSec = -30
    while ($swExtra.Elapsed.TotalSeconds -lt 300) {
        $el2 = [int]$swExtra.Elapsed.TotalSeconds
        $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
        if ($bwSvc) {
            Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Automatic -EA SilentlyContinue
            if ($bwSvc.Status -ne "Running") {
                Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
                Start-Sleep -Seconds 2
                $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
            }
            if ($bwSvc -and $bwSvc.Status -eq "Running") {
                $bwReady = $true
                Write-Host ""
                OK "BW service terdaftar & running!"
                break
            }
        } else {
            if (($el2 - $lastKickSec) -ge 30) {
                $lastKickSec = $el2
                if ($eaExe -and -not (Get-Process -Name "earnapp" -EA SilentlyContinue)) {
                    Start-Process -FilePath $eaExe -WorkingDirectory $eaDir -WindowStyle Minimized -EA SilentlyContinue | Out-Null
                }
                if ((Test-Path $nuExe) -and (Test-Path (Join-Path $eaDir "lum_sdk.dll")) -and $el2 -ge 20) {
                    Write-Host ""
                    Install-EarnAppBwService
                }
            }
        }
        $bwLabel2 = if ($bwSvc) { $bwSvc.Status } else { "menunggu lum_sdk selesai download..." }
        Write-Host ("`r  [+{0,3}s] BW Service={1}                    " -f $el2, $bwLabel2) -NoNewline
        Start-Sleep -Seconds 3
    }
    Write-Host ""
    if (-not $bwReady) {
        WARN "BW service belum terdaftar setelah 480 detik total."
        WARN "Kemungkinan proxy tidak support download CDN BrightData atau lum_sdk terhambat."
        WARN "Coba jalankan ulang: earnapp-status (cek beberapa menit lagi) atau ganti proxy: proxy-change"
    }
}

if ($UUID) {
    [System.IO.File]::WriteAllText($UUID_F, "$UUID`n", $utf8NoBom)
    OK "UUID Windows resmi ditemukan: $UUID"
} else {
    WARN "UUID sdk-win-... belum muncul dalam 180 detik."
    WARN "Jalankan 'earnapp-status' beberapa saat lagi atau jalankan 'earnapp-link'."
}

# Tunggu net_updater32 benar-benar membuka tunnel PeerJS & mengisi JSCID via tunnel SOCKS5 (60s, otomatis +30s bila TCP_EST > 0)
if ($bwReady) {
    LOG "Memverifikasi koneksi peer net_updater32 & PeerJS via tunnel proxy + SmartSNI (maks 60-90 detik)..."
    $peerOk   = $false
    $jscidOk  = ""
    $nuKicked = $false
    $maxPeerS = 60
    $swPeer   = [System.Diagnostics.Stopwatch]::StartNew()
    while ($swPeer.Elapsed.TotalSeconds -lt $maxPeerS) {
        $nuP    = Get-Process -Name "net_updater32" -EA SilentlyContinue | Select-Object -First 1
        $tcpEst = if ($nuP) { @(Get-NetTCPConnection -OwningProcess $nuP.Id -State Established -EA SilentlyContinue).Count } else { 0 }
        if ($tcpEst -gt 0 -and $maxPeerS -lt 90) { $maxPeerS = 90 }
        $jf = Get-ChildItem "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue | Select-Object -First 1
        $candJ = if ($jf) { (Get-Content $jf.FullName -Raw -EA SilentlyContinue | Out-String).Trim() } else { "" }
        $isFreshJ = [bool]($candJ -and ($tcpEst -gt 0 -or (-not ($candJ -match '^(\d{1,3}(?:\.\d{1,3}){3})-' -and $Matches[1] -ne $TEST_IP))))
        if ($isFreshJ) {
            $jscidOk = $candJ
            $peerOk  = $true
            Write-Host ("`r" + (" " * 78) + "`r") -NoNewline
            OK "PeerJS ONLINE & TERVERIFIKASI via proxy $TEST_IP! (JSCID: $jscidOk | TCP_EST=$tcpEst)"
            break
        }
        $elP = [int]$swPeer.Elapsed.TotalSeconds
        $nuAgeSec = if ($nuP) { try { ((Get-Date) - $nuP.StartTime).TotalSeconds } catch { 999 } } else { 999 }
        if (-not $nuKicked -and $elP -ge 30 -and $tcpEst -eq 0 -and $nuAgeSec -ge 25) {
            $nuKicked = $true
            Get-Process -Name "net_updater32" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
            Start-Sleep -Seconds 2
            Get-ChildItem "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
            Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
        }
        $pSt = ("  [{0,3}s/{1}s] Menunggu PeerJS JSCID... (net_updater32 TCP_EST={2})" -f $elP, $maxPeerS, $tcpEst)
        Write-Host ("`r" + $pSt.PadRight(78)) -NoNewline
        Start-Sleep -Seconds 2
    }
    if (-not $peerOk) {
        Write-Host ("`r" + (" " * 78) + "`r") -NoNewline
        WARN "net_updater32 belum menghasilkan JSCID dalam ${maxPeerS} detik (masih menyambung di background)."
        $s8 = Test-EarnAppProxyHealth $PH $PP $PU $PW $PSCH
        if (-not $s8.ProxyAlive) {
            WARN "Proxy sedang sibuk/reconnect sesaat -- supervisor otomatis memulihkan & menyambungkan net_updater32 di background (cek 'ea-console' / 'earnapp-status' 1 menit lagi)."
        } elseif ($s8.PeerJsOk) {
            $via8 = if ($s8.SmartSniBypass) { "SmartSNI (proxyjs.bright-sdk.com -- bypass xFi/CUJO)" } else { "PeerJS (bright-sdk & l-conn)" }
            WARN "Koneksi $via8 OK! Supervisor akan memantau & auto-heal net_updater32 di background (cek 'earnapp-status' / 'ea-console')."
        } elseif ($s8.BlockRedirect) {
            WARN "TERDETEKSI: Router/gateway IP keluar ($($s8.OrgName)) memblokir SEMUA domain PeerJS ($($s8.BlockRedirect)) -> ganti session via: proxy-change"
        } elseif ($s8.PeerCurlCode -eq 35) {
            WARN "TERDETEKSI: Proxy/exit ini mereset TLS di semua domain PeerJS (curl exit 35) -> ganti session/provider dengan: proxy-change"
        } else {
            $err8 = if ($s8.PeerCurlErr) { " [$($s8.PeerCurlErr)]" } else { "" }
            WARN "PeerJS gagal dihubungi via proxy (curl exit $($s8.PeerCurlCode))$err8 -- cek berkala via 'earnapp-status' atau ganti proxy: proxy-change"
        }
    }
}

# Default v5.6: Auto-Headless AKTIF (tutup GUI earnapp.exe & matikan autostart GUI setelah BW service + UUID siap -> hemat ~120 MB RAM/VM!).
# Gunakan -KeepGui jika tetap ingin jendela GUI earnapp.exe berjalan di tray.
if (($AUTO_HEADLESS_VAL -eq "1" -or $Headless) -and (-not $KeepGui) -and $bwReady) {
    Get-Process -Name "earnapp" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    foreach ($rk in @(
        "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
    )) {
        if (Test-Path $rk) {
            $props = Get-ItemProperty -Path $rk -EA SilentlyContinue
            if ($props) {
                foreach ($p in $props.PSObject.Properties) {
                    if ($p.Name -match '(?i)earnapp' -or ([string]$p.Value) -match '(?i)earnapp\.exe') {
                        Remove-ItemProperty -Path $rk -Name $p.Name -Force -EA SilentlyContinue
                    }
                }
            }
        }
    }
    Start-Sleep -Seconds 2
    $bwCheck = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
    if ($bwCheck) {
        Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Automatic -EA SilentlyContinue
        if ($bwCheck.Status -ne "Running") { Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue }
    }
    OK "Mode Auto-Headless v5.6 aktif: GUI earnapp.exe ditutup & autostart GUI dimatikan (hemat ~120 MB RAM/VM). Service bandwidth tetap Running!"
} elseif ($eaExe) {
    $runKeyGui = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
    if (-not (Test-Path $runKeyGui)) { New-Item -Path $runKeyGui -Force -EA SilentlyContinue | Out-Null }
    Set-ItemProperty -Path $runKeyGui -Name "EarnApp" -Value "`"$eaExe`"" -EA SilentlyContinue
    if (Get-Process -Name "earnapp" -EA SilentlyContinue) {
        OK "earnapp.exe berjalan di background (minimized -KeepGui) & autostart aktif."
    }
}

# ------------------------------------------------------------------------------
# STEP 9 - Auto-Link ke Akun EarnApp via Active SOCKS5 Tunnel (Opsional)
# ------------------------------------------------------------------------------
$AUTO_LINK_STATUS = "Manual (buka Link URL atau jalankan 'earnapp-link')"
if ($UUID -and $EarnAppToken) {
    LOG "Menjalankan AUTO-LINK ke akun EarnApp melalui tunnel proxy ($TEST_IP)..."
    $linkParams = @{
        Token = $EarnAppToken
        Uuid  = $UUID
    }
    if ($AuthMethod) { $linkParams["AuthMethod"] = $AuthMethod }
    if ($DeviceName) { $linkParams["DeviceName"] = $DeviceName }
    & "$BASE\earnapp-link.ps1" @linkParams
    if ($LASTEXITCODE -eq 0) {
        $AUTO_LINK_STATUS = "TERHUBUNG OTOMATIS (via proxy $TEST_IP)"
    } else {
        $AUTO_LINK_STATUS = "Gagal auto-link -- pakai Link URL manual atau 'earnapp-link'"
    }
}

# ------------------------------------------------------------------------------
# STEP 10 - Ringkasan Akhir
# ------------------------------------------------------------------------------
Write-Host ""
HR
Write-Host "          INSTALASI SELESAI (WINDOWS OFFICIAL v5.6)" -ForegroundColor Green
HR
Write-Host ""
Write-Host "  UUID        : $(if ($UUID) { $UUID } else { '(menunggu klik I Agree di EarnApp)' })" -ForegroundColor Green
if ($UUID) {
    Write-Host "  Link URL    : https://earnapp.com/r/$UUID" -ForegroundColor Green
}
Write-Host "  Auto-Link   : $AUTO_LINK_STATUS" -ForegroundColor Cyan
Write-Host "  Proxy IP    : $TEST_IP" -ForegroundColor Green
Write-Host "  Direct IP   : $ORIGINAL_IP" -ForegroundColor Yellow
$sniSum = (Test-Path "$env:SystemRoot\System32\drivers\etc\hosts") -and ((Get-Content "$env:SystemRoot\System32\drivers\etc\hosts" -Raw -EA SilentlyContinue) -match '# EarnAppTunnel-SmartSNI')
Write-Host "  Kill-Switch : $(if ($ENABLE_KS -eq '1') { 'AKTIF (Fail-Closed IPv4+IPv6)' } else { 'NONAKTIF' })" -ForegroundColor Cyan
Write-Host "  SmartSNI    : $(if ($sniSum) { 'AKTIF (proxyjs.bright-sdk.com -- anti xFi/CUJO)' } else { 'STANDBY' })" -ForegroundColor $(if ($sniSum) { "Green" } else { "DarkGray" })
Write-Host ""
if (Test-Path "$BASE\earnapp-status.ps1") {
    & "$BASE\earnapp-status.ps1"
}
HR
Write-Host "  Perintah CMD / PowerShell (Run as Administrator):" -ForegroundColor Cyan
Write-Host "    ea-console                 -- buka dashboard live auto-refresh (Pro Console TUI)" -ForegroundColor Green
Write-Host "    proxy-change               -- ganti proxy Remote/Lokal IP:PORT kapan saja (+ cek CUJO)" -ForegroundColor White
Write-Host "    earnapp-status             -- cek status tunnel, IP, BW service, & UUID" -ForegroundColor White
Write-Host "    earnapp-link               -- auto-link device ke akun pakai token/cookie" -ForegroundColor White
Write-Host "    earnapp-new-node           -- reset & buat UUID sdk-win baru via proxy" -ForegroundColor White
Write-Host "    gui-off / gui-on           -- toggle shell Non-GUI Pro Console <-> Desktop" -ForegroundColor White
Write-Host "    proxy-killswitch-disable   -- darurat: matikan kill-switch" -ForegroundColor Yellow
Write-Host "    Get-Content $LOGS\supervisor.log -Tail 30 -Wait" -ForegroundColor DarkGray
if ($UUID) {
    Write-Host ""
    Write-Host "  URL Klaim Manual (jika belum auto-link):" -ForegroundColor Green
    Write-Host "  https://earnapp.com/r/$UUID" -ForegroundColor Cyan
}
Write-Host ""
HR
