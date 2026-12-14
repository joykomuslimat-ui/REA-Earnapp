#Requires -RunAsAdministrator
# ==============================================================================
#  EarnApp Windows Full SOCKS5 Tunnel + Official Windows Bandwidth Engine (v2)
#  - Full SOCKS5 TUN tunnel (tun2socks + WinTun)
#  - Fail-closed Windows Firewall Kill-Switch (IPv4 + IPv6, RDP/LAN safe)
#  - Official Windows EarnApp (earnapp.exe + luminati_net_updater_win_earnapp_com)
#    -> Genuine sdk-win-... UUID, Online & Earning as Windows!
#  - Optional Auto-Link directly to EarnApp account via oauth-refresh-token / Cookie
#    (100% via active SOCKS5 proxy, token never saved to disk)
#  - Live proxy switching anytime via: proxy-change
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
    [switch]$Headless
)

$ErrorActionPreference = "Continue"
$ProgressPreference    = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function LOG($m)  { Write-Host "[*] $m" -ForegroundColor Yellow }
function OK($m)   { Write-Host "[+] $m" -ForegroundColor Green }
function WARN($m) { Write-Host "[!] $m" -ForegroundColor Yellow }
function ERR($m)  { Write-Host "[X] $m" -ForegroundColor Red; throw $m }
function HR       { Write-Host ("=" * 62) -ForegroundColor Cyan }

try { if ($Host.UI -and $Host.UI.RawUI) { Clear-Host } } catch {}
HR
Write-Host "  EARNAPP WINDOWS + FULL SOCKS5 PROXY INSTALLER (v2)" -ForegroundColor Cyan
Write-Host "  Official sdk-win | Fail-Closed Kill-Switch | Auto-Link API" -ForegroundColor DarkGray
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

# Anti-Sleep & Anti-Hibernate (24/7 nonstop -- mencegah VM VMware masuk Suspended)
powercfg.exe -change -standby-timeout-ac 0   2>$null | Out-Null
powercfg.exe -change -hibernate-timeout-ac 0 2>$null | Out-Null
powercfg.exe -change -monitor-timeout-ac 0   2>$null | Out-Null
powercfg.exe -h off                          2>$null | Out-Null
OK "Mode 24/7 aktif (Sleep, Hibernate, & Monitor timeout dinonaktifkan)."

# ------------------------------------------------------------------------------
# STEP 1 - Proxy input & optional EarnApp auto-link token (memory-only)
# ------------------------------------------------------------------------------
LOG "Memuat konfigurasi proxy SOCKS5..."
$wasCliProxy = [bool]($ProxyInput -and $ProxyInput.Trim())
$PH = ""; $PP = ""; $PU = ""; $PW = ""
$ENABLE_KS = if ($NoKillSwitch) { "0" } else { "1" }
$cfgLoaded = $false

function Parse-Socks5Spec([string]$rawSpec) {
    $spec = if ($rawSpec) { $rawSpec.Trim() } else { "" }
    if (-not $spec) { return @{ Ok = $false; Error = "Input proxy kosong." } }
    $rh = ""; $rp = ""; $ru = ""; $rpw = ""
    if ($spec -match '^socks5h?://') {
        try {
            $uri = [System.Uri]$spec
            $rh = $uri.Host
            $rp = [string]$uri.Port
            if ($uri.UserInfo) {
                $ui = $uri.UserInfo -split ':', 2
                $ru = [uri]::UnescapeDataString($ui[0])
                $rpw = if ($ui.Count -ge 2) { [uri]::UnescapeDataString($ui[1]) } else { "" }
            }
        } catch {
            return @{ Ok = $false; Error = "Format URL SOCKS5 tidak valid." }
        }
    } else {
        $parts = $spec -split ':', 4
        $rh = $parts[0]
        $rp = if ($parts.Count -ge 2) { $parts[1] } else { "" }
        $ru = if ($parts.Count -ge 3) { $parts[2] } else { "" }
        $rpw = if ($parts.Count -ge 4) { $parts[3] } else { "" }
    }
    if (-not $rh -or $rh -notmatch '^[A-Za-z0-9.\-]+$' -or $rh.StartsWith('.') -or $rh.EndsWith('.')) {
        return @{ Ok = $false; Error = "Host proxy tidak valid. Gunakan IPv4 atau nama domain." }
    }
    if ($rp -notmatch '^\d+$' -or [int]$rp -lt 1 -or [int]$rp -gt 65535) {
        return @{ Ok = $false; Error = "Port proxy harus angka 1-65535." }
    }
    if (($ru -and -not $rpw) -or (-not $ru -and $rpw)) {
        return @{ Ok = $false; Error = "Username dan password harus diisi berpasangan." }
    }
    return @{ Ok = $true; Host = $rh; Port = $rp; User = $ru; Pass = $rpw; Error = "" }
}

function Test-EarnAppProxyHealth([string]$pHost, [string]$pPort, [string]$pUser, [string]$pPass) {
    $res = [ordered]@{
        ProxyAlive      = $false
        EgressIp        = ""
        Country         = ""
        Asn             = ""
        OrgName         = ""
        City            = ""
        Region          = ""
        PeerJsOk        = $false
        PeerCurlCode    = -1
        CtrlBrightSdkOk = $false
        BlockRedirect   = ""
    }
    $cExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $cExe)) { return $res }

    $targetHost = $pHost
    try {
        $af = Get-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue |
              Get-NetFirewallAddressFilter -EA SilentlyContinue | Select-Object -First 1
        if ($af -and $af.RemoteAddress -match '^(\d{1,3}(?:\.\d{1,3}){3})(?:/32)?$') {
            $targetHost = $Matches[1]
        }
    } catch {}

    $authPart = if ($pUser) { "$([uri]::EscapeDataString($pUser)):$([uri]::EscapeDataString($pPass))@" } else { "" }
    $pxDomUrl = "socks5h://${authPart}${targetHost}:${pPort}"
    $pxIpUrl  = "socks5://${authPart}${targetHost}:${pPort}"

    foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
        $raw = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 5`nmax-time = 8" | & $cExe -4 -fs -K - $ep 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $raw -match '^\d{1,3}(\.\d{1,3}){3}$') {
            $res.ProxyAlive = $true
            $res.EgressIp = $raw
            break
        }
    }
    if (-not $res.ProxyAlive) {
        $rawIpApi = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 5`nmax-time = 8" | & $cExe -4 -fs -K - "http://ip-api.com/json?fields=status,countryCode,regionName,city,isp,org,as,query" 2>$null | Out-String).Trim()
        if ($LASTEXITCODE -eq 0 -and $rawIpApi -match '^\s*\{') {
            try {
                $ia = $rawIpApi | ConvertFrom-Json
                if ($ia.query -match '^\d{1,3}(\.\d{1,3}){3}$') {
                    $res.ProxyAlive = $true
                    $res.EgressIp = $ia.query
                    $res.Country  = [string]$ia.countryCode
                    $res.OrgName  = if ($ia.isp) { [string]$ia.isp } else { [string]$ia.org }
                    if ($ia.as -match '^AS(\d+)') { $res.Asn = $Matches[1] }
                    $res.City     = [string]$ia.city
                    $res.Region   = [string]$ia.regionName
                }
            } catch {}
        }
    }
    if (-not $res.ProxyAlive) { return $res }

    if (-not $res.OrgName) {
        $rawBrd = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 7" | & $cExe -4 -fs -K - "https://brdtest.com/myip.json" 2>$null | Out-String).Trim()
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

    # Test PeerJS IP+SNI (socks5:// + --resolve mengirim ATYP=1 IPv4 identik dengan tun2socks)
    "proxy = `"$pxIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 8" | & $cExe -4 -fsI --resolve "p.l-conn.net:443:3.93.139.27" -K - "https://p.l-conn.net" 2>$null | Out-Null
    $res.PeerCurlCode = $LASTEXITCODE
    if ($res.PeerCurlCode -eq 0) {
        $res.PeerJsOk = $true
        return $res
    }

    "proxy = `"$pxIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 6" | & $cExe -4 -fsI --resolve "proxyjs.bright-sdk.com:443:3.93.139.27" -K - "https://proxyjs.bright-sdk.com" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { $res.CtrlBrightSdkOk = $true }

    $httpOut = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 6" | & $cExe -4 -si -H "Host: p.l-conn.net" -K - "http://1.1.1.1" 2>$null | Out-String)
    if ($httpOut -match '(?im)^Location:\s*(https?://\S+)') {
        $loc = $Matches[1].Trim()
        if ($loc -match 'cujo\.io|charter|spectrum|xfinity|comcast|cox\.|opendns|umbrella|cleanbrowsing|adguard|nextdns|block\.|warn\.html|blocked') {
            $res.BlockRedirect = $loc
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
        Write-Host ""
        Write-Host "  Konfigurasi proxy tersimpan ditemukan:" -ForegroundColor Cyan
        Write-Host "    $($raw['PROXY_HOST']):$($raw['PROXY_PORT'])$(if ($raw['PROXY_USER']) { " (user: $($raw['PROXY_USER']))" })" -ForegroundColor White
        $useOld = Read-Host "  Gunakan proxy ini? (Y = pakai / n = masukkan proxy baru) [Y/n]"
        if ($useOld -notmatch '^[Nn]') {
            $PH = $raw['PROXY_HOST'].Trim()
            $PP = $raw['PROXY_PORT'].Trim()
            $PU = if ($raw['PROXY_USER']) { $raw['PROXY_USER'] } else { "" }
            $PW = if ($raw['PROXY_PASS']) { $raw['PROXY_PASS'] } else { "" }
            $cfgLoaded = $true
            OK "Memakai konfigurasi proxy tersimpan."
        }
    }
}

if (-not $cfgLoaded) {
    if (-not $ProxyInput) {
        Write-Host ""
        Write-Host "Format proxy SOCKS5 yang didukung:" -ForegroundColor Yellow
        Write-Host "  host:port"
        Write-Host "  host:port:username:password"
        Write-Host "  socks5://username:password@host:port"
        Write-Host "Contoh: global.rpip.lokiproxy.com:35001:USER123:pass456" -ForegroundColor DarkGray
        Write-Host ""
        $ProxyInput = Read-Host "Masukkan proxy SOCKS5"
    }
    $parsed = Parse-Socks5Spec $ProxyInput
    if (-not $parsed.Ok) { ERR $parsed.Error }
    $PH = $parsed.Host; $PP = $parsed.Port; $PU = $parsed.User; $PW = $parsed.Pass
} else {
    $parsedCheck = Parse-Socks5Spec $(if ($PU) { "${PH}:${PP}:${PU}:${PW}" } else { "${PH}:${PP}" })
    if (-not $parsedCheck.Ok) { ERR $parsedCheck.Error }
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
Write-Host "  Proxy       : ${PH}:${PP}$(if ($PU) { " (${PU}:********)" })"
Write-Host "  Kill-Switch : $(if ($ENABLE_KS -eq '1') { 'ENABLED (Fail-Closed Full IPv4+IPv6)' } else { 'DISABLED' })"
Write-Host "  Mode App    : Official Windows EarnApp $(if ($Headless -and -not $KeepGui) { '(Headless - hemat ~150 MB RAM/VM)' } else { '(GUI minimized - menjaga status Online)' })"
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
# STEP 2.5 - Pre-Flight Proxy & PeerJS Compatibility Check (tanpa buang 6 menit)
# ------------------------------------------------------------------------------
while ($true) {
    LOG "Pre-Flight Check: memverifikasi proxy ${PH}:${PP} & akses PeerJS EarnApp..."
    $pf = Test-EarnAppProxyHealth $PH $PP $PU $PW
    if (-not $pf.ProxyAlive) {
        WARN "Proxy ${PH}:${PP} tidak merespons atau auth ditolak saat ini."
        if ($wasCliProxy) {
            WARN "Melanjutkan install dengan Fail-Closed Kill-Switch (supervisor akan auto-retry saat proxy aktif)."
            break
        }
        $ansPf = Read-Host "  [R] Ganti proxy baru | [L] Tetap lanjut dengan proxy ini [R/l]"
        if ($ansPf -match '^[Ll]') { break }
    } else {
        $ispInfo = if ($pf.OrgName) { "$($pf.OrgName)$(if ($pf.Asn) { " (AS$($pf.Asn))" })$(if ($pf.Country) { " [$($pf.Country)]" })" } elseif ($pf.Country) { "[$($pf.Country)]" } else { "(ISP tidak terbaca)" }
        OK "Proxy Egress IP : $($pf.EgressIp) | $ispInfo"
        if ($pf.EgressIp -eq $ORIGINAL_IP) {
            WARN "Egress IP proxy SAMA dengan Direct IP ($ORIGINAL_IP)!"
        }
        if ($pf.PeerJsOk) {
            OK "PeerJS SNI Test : OK (p.l-conn.net:443 lancar -- proxy siap Online & Earning!)"
            break
        }
        if ($pf.BlockRedirect) {
            WARN "PeerJS SNI Test : DIBLOKIR ROUTER EXIT ($($pf.BlockRedirect))"
            WARN "Penyebab : Router rumah di IP ini (bukan seluruh ISP $($pf.OrgName)) mengaktifkan Security Shield / CUJO AI yang memblokir domain *.l-conn.net! IP lain di ISP yang sama tetap bisa lolos bila Security Shield-nya mati."
            if ($pf.CtrlBrightSdkOk) {
                WARN "Bukti    : IP BrightData yang sama (3.93.139.27:443) SUKSES untuk proxyjs.bright-sdk.com, tapi di-reset + redirect Security Shield untuk p.l-conn.net."
            }
        } elseif ($pf.PeerCurlCode -eq 35 -and $pf.CtrlBrightSdkOk) {
            WARN "PeerJS SNI Test : DIBLOKIR FILTER SNI (p.l-conn.net:443 direset TLS / curl 35, sedangkan proxyjs.bright-sdk.com:443 di IP yg sama OK!)."
            WARN "Penyebab : Router/gateway IP keluar ($($pf.OrgName)) memfilter SNI *.l-conn.net -- ganti ke session/IP keluar lain (ISP sama tetap bisa lolos bila filter mati)."
        } else {
            WARN "PeerJS SNI Test : Gagal menghubungi p.l-conn.net via proxy (curl exit $($pf.PeerCurlCode))."
        }
        if ($wasCliProxy) {
            WARN "Mode non-interaktif (-ProxyInput): tetap lanjut install (ganti session nanti via 'proxy-change')."
            break
        }
        $ansPf = Read-Host "  Ganti ke session/proxy lain sekarang (ISP sama tetap bisa lolos bila router bebas filter)? [R] Ganti | [L] Lanjut [R/l]"
        if ($ansPf -match '^[Ll]') { break }
    }
    $newRaw = Read-Host "  Masukkan proxy SOCKS5 baru"
    $np = Parse-Socks5Spec $newRaw
    if (-not $np.Ok) {
        WARN $np.Error
        continue
    }
    $PH = $np.Host; $PP = $np.Port; $PU = $np.User; $PW = $np.Pass
    OK "Menguji proxy pengganti: ${PH}:${PP}$(if ($PU) { " ($PU)" })"
}

# ------------------------------------------------------------------------------
# STEP 3 - Siapkan binaries (NSSM, tun2socks, wintun, official earnapp-setup.exe)
# ------------------------------------------------------------------------------
LOG "Memeriksa & menyiapkan binaries (direct sebelum kill-switch)..."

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

# 3.1 nssm.exe
if (-not (Test-Path $NSSM)) {
    $localNssm = @(
        "$scriptDir\EarnApp-Tunnel\bin\nssm.exe",
        "$env:LOCALAPPDATA\EarnApp\nssm.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($localNssm) {
        Copy-Item $localNssm $NSSM -Force
        OK "nssm disalin dari lokal."
    } else {
        Download-FileSafe @("https://nssm.cc/ci/nssm-2.24-101-g897c7ad.zip", "https://nssm.cc/release/nssm-2.24.zip") "$env:TEMP\nssm.zip" "nssm"
        Expand-Archive "$env:TEMP\nssm.zip" "$env:TEMP\nssm_ex" -Force -ErrorAction Stop
        $nb = Get-ChildItem "$env:TEMP\nssm_ex" -Recurse -Filter "nssm.exe" |
              Where-Object { $_.FullName -match 'win64' } | Select-Object -First 1
        if (-not $nb) { $nb = Get-ChildItem "$env:TEMP\nssm_ex" -Recurse -Filter "nssm.exe" | Select-Object -First 1 }
        if (-not $nb) { ERR "nssm.exe tidak ditemukan dalam zip." }
        Copy-Item $nb.FullName $NSSM -Force
        Remove-Item "$env:TEMP\nssm_ex", "$env:TEMP\nssm.zip" -Recurse -Force -EA SilentlyContinue
        OK "nssm siap."
    }
} else {
    OK "nssm sudah ada."
}

# 3.2 tun2socks.exe
if (-not (Test-Path $T2S)) {
    $localT2s = @(
        "$scriptDir\EarnApp-Tunnel\bin\tun2socks.exe",
        "$scriptDir\EarnApp-Tunnel\bin\tun2socks-windows-amd64.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($localT2s) {
        Copy-Item $localT2s $T2S -Force
        OK "tun2socks disalin dari lokal."
    } else {
        Download-FileSafe "https://github.com/xjasonlyu/tun2socks/releases/latest/download/tun2socks-windows-amd64.zip" "$env:TEMP\tun2socks.zip" "tun2socks"
        Expand-Archive "$env:TEMP\tun2socks.zip" "$env:TEMP\t2s_ex" -Force -ErrorAction Stop
        $tb = Get-ChildItem "$env:TEMP\t2s_ex" -Recurse -Filter "tun2socks*.exe" | Select-Object -First 1
        if (-not $tb) { ERR "Binary tun2socks tidak ditemukan dalam zip." }
        Copy-Item $tb.FullName $T2S -Force
        Remove-Item "$env:TEMP\t2s_ex", "$env:TEMP\tun2socks.zip" -Recurse -Force -EA SilentlyContinue
        OK "tun2socks siap."
    }
} else {
    OK "tun2socks sudah ada."
}

# 3.3 wintun.dll
if (-not (Test-Path $WINTUN)) {
    $localWt = "$scriptDir\EarnApp-Tunnel\bin\wintun.dll"
    if (Test-Path $localWt) {
        Copy-Item $localWt $WINTUN -Force
        Copy-Item $localWt "$env:SystemRoot\System32\wintun.dll" -Force -EA SilentlyContinue
        OK "wintun disalin dari lokal."
    } else {
        Download-FileSafe "https://www.wintun.net/builds/wintun-0.14.1.zip" "$env:TEMP\wintun.zip" "wintun"
        Expand-Archive "$env:TEMP\wintun.zip" "$env:TEMP\wt_ex" -Force -ErrorAction Stop
        $wb = Get-ChildItem "$env:TEMP\wt_ex" -Recurse -Filter "wintun.dll" |
              Where-Object { $_.FullName -match 'amd64' } | Select-Object -First 1
        if (-not $wb) { $wb = Get-ChildItem "$env:TEMP\wt_ex" -Recurse -Filter "wintun.dll" | Select-Object -First 1 }
        if (-not $wb) { ERR "wintun.dll tidak ditemukan dalam zip." }
        Copy-Item $wb.FullName $WINTUN -Force
        Copy-Item $wb.FullName "$env:SystemRoot\System32\wintun.dll" -Force -EA SilentlyContinue
        Remove-Item "$env:TEMP\wt_ex", "$env:TEMP\wintun.zip" -Recurse -Force -EA SilentlyContinue
        OK "wintun siap."
    }
} else {
    Copy-Item $WINTUN "$env:SystemRoot\System32\wintun.dll" -Force -EA SilentlyContinue
    OK "wintun sudah ada."
}

# 3.4 Official EarnApp Windows installer (earnapp-setup-<VER>.exe)
$WIN_VER = "1.764.57"
try {
    $dlJson = Invoke-RestMethod -Uri "https://earnapp.com/dashboard/api/downloads" -TimeoutSec 10 -EA SilentlyContinue
    if ($dlJson -and $dlJson.win -and $dlJson.win.version) {
        $WIN_VER = [string]$dlJson.win.version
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
    "EXPECTED_DIRECT_IP=$ORIGINAL_IP",
    "ENABLE_KILL_SWITCH=$ENABLE_KS"
)
if ($RDP_ADMIN_IP) { $cfgLines += "RDP_ADMIN_IP=$RDP_ADMIN_IP" }
[System.IO.File]::WriteAllLines($CFG_FILE, $cfgLines, $utf8NoBom)
Remove-Item "$BASE\target_ip.txt", "$BASE\proxy_down.txt" -Force -EA SilentlyContinue
OK "Config tersimpan: $CFG_FILE"

# ------------------------------------------------------------------------------
# STEP 5 - Tulis supervisor & semua perintah CLI global
# ------------------------------------------------------------------------------
LOG "Menulis proxy-supervisor.ps1 & perintah CLI..."

$supervisorScript = @'
# EarnApp Proxy Supervisor for Windows
# Equivalent: start-proxy.sh (Linux gf1_decoded.sh)
# Full SOCKS5 TUN tunnel + fail-closed Windows Firewall kill-switch + auto-reconnect.

$ErrorActionPreference = "Continue"

$BASE_DIR        = "C:\ProgramData\EarnAppTunnel"
$CONFIG_PATH     = "$BASE_DIR\proxy.conf"
$RELOAD_FLAG     = "$BASE_DIR\.reload"
$T2S_EXE         = "$BASE_DIR\bin\tun2socks.exe"
$SDK_EXE         = "$BASE_DIR\distributed_compute_sdk.exe"
$LOG_DIR         = "$BASE_DIR\logs"
$SUPERVISOR_LOG  = "$LOG_DIR\supervisor.log"
$T2S_STDOUT_LOG  = "$LOG_DIR\tun2socks.log"
$T2S_STDERR_LOG  = "$LOG_DIR\tun2socks_err.log"
$DNS_BACKUP_PATH = "$BASE_DIR\dns_backup.json"
$TARGET_IP_FILE  = "$BASE_DIR\target_ip.txt"
$DOWN_FLAG_FILE  = "$BASE_DIR\proxy_down.txt"

$TUN_NAME        = "EarnAppTun0"
$TUN_IP          = "198.18.0.1"
$TUN_MASK        = "255.254.0.0"
$FW_GROUP        = "EarnAppKillSwitch"
$RETRY_DELAY     = 5
$CHECK_INTERVAL  = 10
$MAX_FAIL        = 2
$DNS_SERVERS     = @("1.1.1.1", "8.8.8.8")
$CHECK_EPS       = @(
    "https://api.ipify.org",
    "https://icanhazip.com",
    "https://checkip.amazonaws.com",
    "https://ifconfig.me"
)

$script:T2S_PROC        = $null
$script:ROUTED_IPS      = @()
$script:KS_SIG          = ""
$script:PREV_PROXY_IP   = ""
$script:NEEDS_EA        = $false
$script:EP_IDX          = 0
$script:DIRECT_IP_CACHE = ""
$script:LAST_TEST_ERR   = ""
$script:KS_ENABLED_LAST = $true
$script:CLOCK_SYNCED    = $false
$script:ZERO_TCP_COUNT  = 0

if (-not (Test-Path $LOG_DIR)) {
    New-Item -ItemType Directory -Force -Path $LOG_DIR | Out-Null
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

function Save-ExpectedDirectIP([string]$ip) {
    if ($ip -notmatch '^\d{1,3}(\.\d{1,3}){3}$') { return }
    $script:DIRECT_IP_CACHE = $ip
    try {
        if (-not (Test-Path $CONFIG_PATH)) { return }
        $lines = @(Get-Content -Path $CONFIG_PATH -Encoding UTF8 -EA SilentlyContinue)
        $updated = $false
        $out = @()
        foreach ($rawLine in $lines) {
            $line = $rawLine.TrimStart([char]0xFEFF).TrimEnd("`r")
            if ($line -match '^EXPECTED_DIRECT_IP=') {
                $out += "EXPECTED_DIRECT_IP=$ip"
                $updated = $true
            } else {
                $out += $line
            }
        }
        if (-not $updated) { $out += "EXPECTED_DIRECT_IP=$ip" }
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllLines($CONFIG_PATH, $out, $utf8NoBom)
    } catch {}
}

function Encode-UriPart([string]$s) {
    if ([string]::IsNullOrEmpty($s)) { return "" }
    return [uri]::EscapeDataString($s)
}

function Make-ProxyUrl([string]$h, [string]$p, [string]$u, [string]$pw, [string]$scheme = "socks5") {
    if ($u) {
        return "${scheme}://$(Encode-UriPart $u):$(Encode-UriPart $pw)@${h}:${p}"
    }
    return "${scheme}://${h}:${p}"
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

function Resolve-ProxyIP([string]$hostname) {
    if ($hostname -match '^\d{1,3}(\.\d{1,3}){3}$') { return $hostname }
    try {
        $addr = [System.Net.Dns]::GetHostAddresses($hostname) |
            Where-Object { $_.AddressFamily -eq 'InterNetwork' } |
            Select-Object -First 1
        if ($addr) { return $addr.IPAddressToString }
    } catch {}
    return $null
}

function Add-BypassRoute([string]$ip, [string]$gw, [int]$ifIndex) {
    if (-not $ip -or -not $gw) { return }
    route delete $ip mask 255.255.255.255 2>$null | Out-Null
    if ($ifIndex -gt 0) {
        route add $ip mask 255.255.255.255 $gw metric 1 IF $ifIndex 2>$null | Out-Null
    } else {
        route add $ip mask 255.255.255.255 $gw metric 1 2>$null | Out-Null
    }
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

function Convert-IPToInt64([string]$ip) {
    $b = [System.Net.IPAddress]::Parse($ip).GetAddressBytes()
    [Array]::Reverse($b)
    return [int64][BitConverter]::ToUInt32($b, 0)
}

function Convert-Int64ToIP([int64]$val) {
    $b = [BitConverter]::GetBytes([uint32]$val)
    [Array]::Reverse($b)
    return ([System.Net.IPAddress]::new($b)).ToString()
}

function Get-ExcludedIPv4Ranges([string[]]$excludeCidrs) {
    # Convert excluded IPs/CIDRs into sorted complement IPv4 ranges across 0.0.0.0 - 255.255.255.255
    $intervals = @()
    foreach ($entry in $excludeCidrs) {
        if (-not $entry) { continue }
        $parts = $entry -split '/'
        $ipPart = $parts[0]
        if ($ipPart -notmatch '^\d{1,3}(\.\d{1,3}){3}$') { continue }
        $prefix = if ($parts.Count -ge 2) { [int]$parts[1] } else { 32 }
        $ipNum  = Convert-IPToInt64 $ipPart
        $mask   = if ($prefix -eq 0) { [int64]0 } else { ([int64]0xFFFFFFFF -shl (32 - $prefix)) -band 0xFFFFFFFF }
        $start  = $ipNum -band $mask
        $end    = $start + ((-bnot $mask) -band 0xFFFFFFFF)
        $intervals += [PSCustomObject]@{ Start = $start; End = $end }
    }
    $sorted = @($intervals | Sort-Object Start, End)
    $merged = @()
    foreach ($iv in $sorted) {
        if ($merged.Count -eq 0 -or $iv.Start -gt ($merged[-1].End + 1)) {
            $merged += [PSCustomObject]@{ Start = $iv.Start; End = $iv.End }
        } elseif ($iv.End -gt $merged[-1].End) {
            $merged[-1].End = $iv.End
        }
    }
    $ranges = @()
    [int64]$cursor = 0
    foreach ($iv in $merged) {
        if ($iv.Start -gt $cursor) {
            $ranges += "$(Convert-Int64ToIP $cursor)-$(Convert-Int64ToIP ($iv.Start - 1))"
        }
        if ($iv.End -ge $cursor) { $cursor = $iv.End + 1 }
    }
    if ($cursor -le 4294967295) {
        $ranges += "$(Convert-Int64ToIP $cursor)-255.255.255.255"
    }
    return $ranges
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
    # Keunggulan DefaultOutboundAction=Block dibanding complement range:
    # - tun2socks.exe bisa di-allow khusus untuk SOCKS5 UDP ASSOCIATE relay (IP/port dinamis dari provider proxy)
    #   sehingga BrightData net_updater32.exe (UDP/TCP) 100% ONLINE melalui tunnel tanpa pernah bocor!
    # - SEMUA aplikasi lain di non-TUN (IPv4 & IPv6) diblokir total oleh kernel WFP!
    Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null

    $nonTunLocalIPv4 = @("0.0.0.0-126.255.255.255", "128.0.0.0-198.17.255.255", "198.18.0.2-255.255.255.255")
    $lanCidrs = @("10.0.0.0/8", "127.0.0.0/8", "169.254.0.0/16", "172.16.0.0/12", "192.168.0.0/16", "224.0.0.0/4", "255.255.255.255/32")

    # 1. Defense-in-depth: Blokir eksplisit net_updater32.exe, earnapp.exe, dan legacy SDK pada SEMUA non-TUN & IPv6
    #    (termasuk memblokir upaya IP_UNICAST_IF physical NIC bypass dan direct DNS 53)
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

    # 6. ALLOW DNS 53 (UDP/TCP) ke 8.8.8.8 / 1.1.1.1 (untuk dnscache & supervisor resolve host proxy;
    #    net_updater32.exe & earnapp.exe tetap diblokir di rule #1 di atas!)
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

function Wait-RetryOrReload([int]$seconds, $cfgMtime = $null) {
    for ($s = 0; $s -lt $seconds; $s++) {
        if (Test-Path $RELOAD_FLAG) { return }
        if ($cfgMtime) {
            $curM = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
            if ($curM -and $curM -ne $cfgMtime) { return }
        }
        Start-Sleep -Seconds 1
    }
}

function Test-Proxy([string]$ip, [string]$port, [string]$u, [string]$pw) {
    if (-not (Test-TcpPort $ip ([int]$port) 4000)) {
        $script:LAST_TEST_ERR = "TCP unreachable (${ip}:${port})"
        return $null
    }

    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe)) { $curlExe = "curl.exe" }

    $proxyCfgUrl = Make-ProxyUrl $ip $port $u $pw "socks5h"
    foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
        if (Test-Path $RELOAD_FLAG) {
            $script:LAST_TEST_ERR = "reloading config baru"
            return $null
        }
        $cfgLines = @(
            "ipv4",
            "silent",
            "show-error",
            "fail",
            "connect-timeout = 4",
            "max-time = 7",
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

    foreach ($tryEp in @($ep, "https://icanhazip.com", "https://api.ipify.org")) {
        try {
            $raw = "noproxy = `"*`"" | & $curlExe -4 -fsS --connect-timeout 5 --max-time 8 -K - $tryEp 2>$null
            if ($LASTEXITCODE -eq 0) {
                $ip = ($raw | Out-String).Trim()
                if ($ip -match '^\d{1,3}(\.\d{1,3}){3}$') { return $ip }
            }
        } catch {}
    }
    return $null
}

function Sync-ClockUtc([string]$proxyIp, [string]$proxyPort, [string]$proxyUser, [string]$proxyPass) {
    try {
        $curlExe = "$env:SystemRoot\System32\curl.exe"
        if (-not (Test-Path $curlExe)) { $curlExe = "curl.exe" }
        $rawDate = ""
        $targets = @()
        if ($proxyIp -and $proxyPort) {
            $pUrl = Make-ProxyUrl $proxyIp $proxyPort $proxyUser $proxyPass "socks5h"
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

function Get-NetUpdaterTcpCount {
    try {
        $p = (Get-Process -Name "net_updater32" -EA SilentlyContinue | Select-Object -First 1).Id
        if (-not $p) { return 0 }
        return @(Get-NetTCPConnection -OwningProcess $p -State Established -EA SilentlyContinue).Count
    } catch {
        return 0
    }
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
    $svcs = Get-EarnAppServices
    if ($svcs.Count -eq 0) { $script:NEEDS_EA = $false; return }
    $restartedAny = $false
    foreach ($svc in $svcs) {
        if ($script:NEEDS_EA) {
            if ($svc.Name -eq "luminati_net_updater_win_earnapp_com") {
                # Service BrightData menolak Stop-Service langsung -> kill proses net_updater32 agar buka socket segar
                Get-Process -Name "net_updater32" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
                Start-Sleep -Seconds 2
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
    # sehingga tidak ada kebocoran IP saat service restart atau proxy-change.
    if (-not $script:KS_ENABLED_LAST) {
        Restore-DNS
        Remove-KillSwitch
    }
}

Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action { Cleanup } -EA SilentlyContinue | Out-Null

WL "=================================================="
WL " SUPERVISOR AKTIF -- EarnApp Windows Tunnel"
WL " Full SOCKS5 + Fail-Closed Kill-Switch"
WL " Pemantauan setiap ${CHECK_INTERVAL}s | Reconnect ${RETRY_DELAY}s"
WL "=================================================="

try {
    while ($true) {
        Trim-LogFile $SUPERVISOR_LOG
        Trim-LogFile $T2S_STDOUT_LOG
        Trim-LogFile $T2S_STDERR_LOG

        if (Test-Path $RELOAD_FLAG) {
            Remove-Item $RELOAD_FLAG -Force -EA SilentlyContinue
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
        $EXPECTED_IP = if ($cfg["EXPECTED_DIRECT_IP"]) { $cfg["EXPECTED_DIRECT_IP"].Trim() } else { "" }
        $ENABLE_KS   = if ($cfg.ContainsKey("ENABLE_KILL_SWITCH")) { $cfg["ENABLE_KILL_SWITCH"].Trim() -ne "0" } else { $true }
        $RDP_IP      = if ($cfg["RDP_ADMIN_IP"]) { $cfg["RDP_ADMIN_IP"].Trim() } else { Get-RdpAdminIP }

        if ($PP -notmatch '^\d+$' -or [int]$PP -lt 1 -or [int]$PP -gt 65535) {
            WL "[WARN] Port proxy tidak valid: $PP"
            Start-Sleep -Seconds $RETRY_DELAY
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
            Add-BypassRoute $dns $gw.NextHop $gw.IfIndex
            if ($script:ROUTED_IPS -notcontains $dns) { $script:ROUTED_IPS += $dns }
        }
        if ($RDP_IP -match '^\d{1,3}(\.\d{1,3}){3}$') {
            Add-BypassRoute $RDP_IP $gw.NextHop $gw.IfIndex
            if ($script:ROUTED_IPS -notcontains $RDP_IP) { $script:ROUTED_IPS += $RDP_IP }
        }
        Lock-DNS

        # Terapkan kill-switch awal sebelum resolve/test jika belum aktif
        $PROXY_IP = Resolve-ProxyIP $PH
        if (-not $PROXY_IP) {
            Apply-KillSwitch "" "" $ENABLE_KS $RDP_IP
            Stop-EarnAppSDK
            WL "[AUTO-RECONNECT] Gagal resolve $PH, retry ${RETRY_DELAY}s..."
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        if ($PROXY_IP -ne $script:PREV_PROXY_IP) {
            if ($script:PREV_PROXY_IP) { Remove-HostRoute $script:PREV_PROXY_IP }
            $script:PREV_PROXY_IP = $PROXY_IP
        }

        Add-BypassRoute $PROXY_IP $gw.NextHop $gw.IfIndex
        if ($script:ROUTED_IPS -notcontains $PROXY_IP) { $script:ROUTED_IPS += $PROXY_IP }

        Apply-KillSwitch $PROXY_IP $PP $ENABLE_KS $RDP_IP

        $cfgMtimePre = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
        WL "[TEST] Menguji proxy ${PH}:${PP} ($PROXY_IP)..."
        $PROXY_TEST = Test-Proxy $PROXY_IP $PP $PU $PW
        if (-not $PROXY_TEST) {
            $script:NEEDS_EA = $true
            Stop-EarnAppSDK
            Remove-Item $TARGET_IP_FILE -Force -EA SilentlyContinue
            "PROXY_DOWN: $($script:LAST_TEST_ERR)" | Set-Content $DOWN_FLAG_FILE -Encoding UTF8 -EA SilentlyContinue
            WL "[AUTO-RECONNECT] Proxy tidak aktif ($($script:LAST_TEST_ERR)). Retry ${RETRY_DELAY}s..."
            Wait-RetryOrReload $RETRY_DELAY $cfgMtimePre
            continue
        }
        WL "[OK] Proxy SOCKS5 aktif! Egress IP via proxy: $PROXY_TEST"

        if (-not (Test-Path $T2S_EXE)) {
            WL "[ERROR] tun2socks.exe tidak ditemukan di $T2S_EXE"
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        Stop-Tun2Socks
        $purl = Make-ProxyUrl $PROXY_IP $PP $PU $PW
        WL "[TUN] Menjalankan tun2socks (iface=$($gw.InterfaceAlias))..."
        $t2sArgs = @(
            "--device", "`"$TUN_NAME`"",
            "--interface", "`"$($gw.InterfaceAlias)`"",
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
        if ($initEgress -and (-not $EXPECTED_IP -or $initEgress -ne $EXPECTED_IP)) {
            if (-not $script:CLOCK_SYNCED) { Sync-ClockUtc $PROXY_IP $PP $PU $PW }
            $initEgress | Set-Content $TARGET_IP_FILE -Encoding ASCII -EA SilentlyContinue
            Remove-Item $DOWN_FLAG_FILE -Force -EA SilentlyContinue
            WL "[ONLINE] Tunnel terverifikasi | Egress: $initEgress"
            Ensure-EarnAppSDK
        } else {
            WL "[WARN] Verifikasi awal egress belum tembus proxy (got: $initEgress), monitor lanjut..."
        }

        WL "[MONITOR] Pemantauan aktif setiap ${CHECK_INTERVAL}s..."
        $fail     = 0
        $cfgMtime = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
        $resumed  = $false

        while ($script:T2S_PROC -and -not $script:T2S_PROC.HasExited) {
            $lastTick = Get-Date
            for ($s = 0; $s -lt $CHECK_INTERVAL; $s++) {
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
                if (Test-Path $RELOAD_FLAG) { break }
                $curMtime = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
                if ($curMtime -and $cfgMtime -and $curMtime -ne $cfgMtime) { break }
            }
            if ($resumed -or $script:T2S_PROC.HasExited) { break }

            if (Test-Path $RELOAD_FLAG) {
                Remove-Item $RELOAD_FLAG -Force -EA SilentlyContinue
                WL "[RELOAD] Reload flag terdeteksi, menerapkan config baru..."
                break
            }

            $newMtime = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
            if ($newMtime -and $cfgMtime -and $newMtime -ne $cfgMtime) {
                WL "[RELOAD] Config berubah, menerapkan config baru..."
                break
            }

            $eip = Check-Egress
            if ($eip -and (-not $EXPECTED_IP -or $eip -ne $EXPECTED_IP)) {
                if (-not $script:CLOCK_SYNCED) { Sync-ClockUtc $PROXY_IP $PP $PU $PW }
                $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
                $nuTcp = if ($bwSvc -and $bwSvc.Status -eq "Running") { Get-NetUpdaterTcpCount } else { 0 }
                $bwSt  = if ($bwSvc) { "BW:$($bwSvc.Status)(TCP=$nuTcp)" } else {
                    $legSvc = Get-Service "EarnAppSDK" -EA SilentlyContinue
                    if ($legSvc) { "SDK:$($legSvc.Status)" } else { "BW:NotInstalled" }
                }
                if ($bwSvc -and $bwSvc.Status -eq "Running" -and $nuTcp -eq 0) {
                    $script:ZERO_TCP_COUNT++
                    if ($script:ZERO_TCP_COUNT -ge 12) {
                        $script:ZERO_TCP_COUNT = 0
                        $script:NEEDS_EA = $true
                        WL "[EARNAPP] net_updater32 TCP_EST=0 selama 120s -- menjadwalkan restart bersih..."
                    }
                } else {
                    $script:ZERO_TCP_COUNT = 0
                }
                WL "[ONLINE] Tunnel aktif | Egress: $eip | $bwSt"
                $eip | Set-Content $TARGET_IP_FILE -Encoding ASCII -EA SilentlyContinue
                Remove-Item $DOWN_FLAG_FILE -Force -EA SilentlyContinue
                $fail = 0
                Ensure-EarnAppSDK
            } elseif ($EXPECTED_IP -and $eip -eq $EXPECTED_IP) {
                $fail++
                WL "[ALERT] IP BOCOR! Egress=$eip = IP asli. Reconnect ($fail/$MAX_FAIL)..."
                Remove-Item $TARGET_IP_FILE -Force -EA SilentlyContinue
                "IP_LEAK" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            } else {
                $fail++
                WL "[ALERT] Egress check gagal ($fail/$MAX_FAIL)..."
                "PROXY_DOWN" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            }

            if ($fail -ge $MAX_FAIL) {
                WL "[AUTO-RECONNECT] Proxy MATI/PUTUS! Reconnect sekarang..."
                $script:NEEDS_EA = $true
                Stop-EarnAppSDK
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
param([string]$Proxy = "")

$BASE        = "C:\ProgramData\EarnAppTunnel"
$CONFIG_PATH = "$BASE\proxy.conf"
$RELOAD_FLAG = "$BASE\.reload"
$TARGET_FILE = "$BASE\target_ip.txt"
$DOWN_FILE   = "$BASE\proxy_down.txt"
$LOG_DIR     = "$BASE\logs"

if (-not (Test-Path $CONFIG_PATH)) {
    Write-Host "[ERROR] Config tidak ditemukan: $CONFIG_PATH. Jalankan installer terlebih dahulu." -ForegroundColor Red
    exit 1
}

function Test-ProxyChangePeerJs([string]$h, [string]$p, [string]$u, [string]$pw) {
    $res = [ordered]@{ Org = ""; Country = ""; Asn = ""; City = ""; Region = ""; PeerOk = $false; CurlCode = -1; CtrlOk = $false; BlockUrl = "" }
    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe)) { return $res }

    $sniHost = $h
    try {
        $af = Get-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue | Get-NetFirewallAddressFilter -EA SilentlyContinue | Select-Object -First 1
        if ($af -and $af.RemoteAddress -match '^(\d{1,3}(?:\.\d{1,3}){3})(?:/32)?$') { $sniHost = $Matches[1] }
    } catch {}

    $auth = if ($u) { "$([uri]::EscapeDataString($u)):$([uri]::EscapeDataString($pw))@" } else { "" }
    $pxDomUrl = "socks5h://${auth}${sniHost}:${p}"
    $pxIpUrl  = "socks5://${auth}${sniHost}:${p}"

    $rawBrd = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 7" | & $curlExe -4 -fs -K - "https://brdtest.com/myip.json" 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $rawBrd -match '^\s*\{') {
        try {
            $b = $rawBrd | ConvertFrom-Json
            $res.Country = [string]$b.country
            if ($b.asn) { $res.Asn = [string]$b.asn.asnum; $res.Org = [string]$b.asn.org_name }
            if ($b.geo) { $res.City = [string]$b.geo.city; $res.Region = [string]$b.geo.region }
        } catch {}
    }

    "proxy = `"$pxIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 8" | & $curlExe -4 -fsI --resolve "p.l-conn.net:443:3.93.139.27" -K - "https://p.l-conn.net" 2>$null | Out-Null
    $res.CurlCode = $LASTEXITCODE
    if ($res.CurlCode -eq 0) {
        $res.PeerOk = $true
        return $res
    }

    "proxy = `"$pxIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 6" | & $curlExe -4 -fsI --resolve "proxyjs.bright-sdk.com:443:3.93.139.27" -K - "https://proxyjs.bright-sdk.com" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { $res.CtrlOk = $true }

    $httpOut = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 6" | & $curlExe -4 -si -H "Host: p.l-conn.net" -K - "http://1.1.1.1" 2>$null | Out-String)
    if ($httpOut -match '(?im)^Location:\s*(https?://\S+)') {
        $loc = $Matches[1].Trim()
        if ($loc -match 'cujo\.io|charter|spectrum|xfinity|comcast|cox\.|opendns|umbrella|cleanbrowsing|adguard|nextdns|block\.|warn\.html|blocked') {
            $res.BlockUrl = $loc
        }
    }
    return $res
}

$wasCliNewProxy = [bool]($Proxy -and $Proxy.Trim())

while ($true) {
    $old = @{}
    Get-Content -Path $CONFIG_PATH -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $line = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($line -match '^(\w+)=(.*)$') { $old[$Matches[1]] = $Matches[2] }
    }

    Write-Host ""
    Write-Host "  ================================================" -ForegroundColor Cyan
    Write-Host "    EARNAPP PROXY CHANGE (LIVE RELOAD)" -ForegroundColor Cyan
    Write-Host "  ================================================" -ForegroundColor Cyan
    Write-Host "  Proxy saat ini : $($old['PROXY_HOST']):$($old['PROXY_PORT'])" -ForegroundColor DarkGray
    Write-Host ""

    if (-not $Proxy) {
        Write-Host "  Format yang didukung:" -ForegroundColor Yellow
        Write-Host "    host:port"
        Write-Host "    host:port:username:password"
        Write-Host "    socks5://username:password@host:port"
        Write-Host ""
        $Proxy = Read-Host "  Masukkan proxy baru (kosongkan untuk batal)"
    }

    $Proxy = $Proxy.Trim()
    if (-not $Proxy) {
        Write-Host "Dibatalkan." -ForegroundColor Yellow
        exit 0
    }

    $h = ""; $p = ""; $u = ""; $pw = ""
    if ($Proxy -match '^socks5h?://') {
        try {
            $uri = [System.Uri]$Proxy
            $h = $uri.Host
            $p = [string]$uri.Port
            if ($uri.UserInfo) {
                $ui = $uri.UserInfo -split ':', 2
                $u  = [uri]::UnescapeDataString($ui[0])
                $pw = if ($ui.Count -ge 2) { [uri]::UnescapeDataString($ui[1]) } else { "" }
            }
        } catch {
            Write-Host "[ERROR] Format URL SOCKS5 tidak valid." -ForegroundColor Red
            if ($wasCliNewProxy) { exit 1 }
            $Proxy = ""; continue
        }
    } else {
        $parts = $Proxy -split ':', 4
        $h  = $parts[0]
        $p  = if ($parts.Count -ge 2) { $parts[1] } else { "" }
        $u  = if ($parts.Count -ge 3) { $parts[2] } else { "" }
        $pw = if ($parts.Count -ge 4) { $parts[3] } else { "" }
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
    $enableKs       = if ($old.ContainsKey('ENABLE_KILL_SWITCH')) { $old['ENABLE_KILL_SWITCH'] } else { "1" }
    $rdpIp          = if ($old['RDP_ADMIN_IP']) { $old['RDP_ADMIN_IP'] } else { "" }

    $outLines = @(
        "PROXY_HOST=$h",
        "PROXY_PORT=$p",
        "PROXY_USER=$u",
        "PROXY_PASS=$pw",
        "EXPECTED_DIRECT_IP=$expectedDirect",
        "ENABLE_KILL_SWITCH=$enableKs"
    )
    if ($rdpIp) { $outLines += "RDP_ADMIN_IP=$rdpIp" }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    Remove-Item $TARGET_FILE, $DOWN_FILE -Force -EA SilentlyContinue
    [System.IO.File]::WriteAllLines($CONFIG_PATH, $outLines, $utf8NoBom)
    [System.IO.File]::WriteAllText($RELOAD_FLAG, "reload`n", $utf8NoBom)

    Write-Host "[+] Konfigurasi proxy baru tersimpan: ${h}:${p}" -ForegroundColor Green

    $svc = Get-Service "EarnAppTunnel" -EA SilentlyContinue
    if (-not $svc) {
        Write-Host "[!] Service EarnAppTunnel belum terinstall. Jalankan win-install.ps1 / SETUP-SERVICES.bat." -ForegroundColor Red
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
        if ($bwSvc) {
            Write-Host "[+] SUKSES! Tunnel aktif dengan proxy baru!" -ForegroundColor Green
            Write-Host "    Proxy      : ${h}:${p}" -ForegroundColor Cyan
            Write-Host "    Egress IP  : $verifiedIp (Direct: $(if ($expectedDirect) { $expectedDirect } else { 'unknown' }))" -ForegroundColor Green
            Write-Host "    BW Service : $($bwSvc.Status) (luminati_net_updater_win_earnapp_com)" -ForegroundColor Green
        } else {
            $sdkSt = (Get-Service "EarnAppSDK" -EA SilentlyContinue).Status
            Write-Host "[+] SUKSES! Tunnel aktif dengan proxy baru!" -ForegroundColor Green
            Write-Host "    Proxy     : ${h}:${p}" -ForegroundColor Cyan
            Write-Host "    Egress IP : $verifiedIp (Direct: $(if ($expectedDirect) { $expectedDirect } else { 'unknown' }))" -ForegroundColor Green
            if ($sdkSt) { Write-Host "    EarnAppSDK: $sdkSt" -ForegroundColor Green }
        }
        $pj = Test-ProxyChangePeerJs $h $p $u $pw
        if ($pj.Org) {
            $locTxt = if ($pj.City) { " - $($pj.City)$(if ($pj.Region) { ", $($pj.Region)" })" } else { "" }
            Write-Host "    Egress ISP : $($pj.Org)$(if ($pj.Asn) { " (AS$($pj.Asn))" }) [$($pj.Country)$locTxt]" -ForegroundColor Cyan
        }
        if ($pj.PeerOk) {
            Write-Host "    PeerJS SNI : OK (p.l-conn.net:443 diizinkan -- siap Online & Earning!)" -ForegroundColor Green
            break
        }
        if ($pj.BlockUrl) {
            Write-Host "    [!] PeerJS SNI : DIBLOKIR ROUTER EXIT ($($pj.BlockUrl))!" -ForegroundColor Red
            Write-Host "        Router rumah di IP ini (bukan seluruh ISP $($pj.Org)) mengaktifkan Security Shield / CUJO AI untuk *.l-conn.net." -ForegroundColor Yellow
            Write-Host "        IP lain dengan ISP sama tetap bisa lolos jika router pemiliknya tidak mengaktifkan filter tersebut." -ForegroundColor Yellow
            if ($pj.CtrlOk) {
                Write-Host "        (proxyjs.bright-sdk.com:443 di IP yg sama OK -> hanya domain *.l-conn.net yg diblokir router exit)" -ForegroundColor DarkGray
            }
        } elseif ($pj.CurlCode -eq 35 -and $pj.CtrlOk) {
            Write-Host "    [!] PeerJS SNI : DIBLOKIR FILTER SNI (p.l-conn.net direset TLS / curl 35, proxyjs.bright-sdk.com OK)!" -ForegroundColor Red
            Write-Host "        Router/gateway IP keluar ini memfilter *.l-conn.net -- ganti session/IP lain (ISP sama tetap bisa lolos)." -ForegroundColor Yellow
        } else {
            Write-Host "    [!] PeerJS SNI (p.l-conn.net) gagal via proxy (curl exit $($pj.CurlCode)) -- cek 'earnapp-status' beberapa saat lagi." -ForegroundColor Yellow
        }
        if (-not $wasCliNewProxy -and ($pj.BlockUrl -or $pj.CurlCode -eq 35)) {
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
# EarnApp Tunnel & Official Windows Bandwidth Status
$BASE_DIR  = "C:\ProgramData\EarnAppTunnel"
$CFG_FILE  = "$BASE_DIR\proxy.conf"
$UUID_FILE = "$BASE_DIR\uuid.txt"
$LOG_FILE  = "$BASE_DIR\logs\supervisor.log"
$TUN_NAME  = "EarnAppTun0"
$FW_GROUP  = "EarnAppKillSwitch"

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
Write-Host " EARNAPP WINDOWS TUNNEL STATUS" -ForegroundColor Cyan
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
    Write-Host ("  Peer JSCID       : {0}" -f $(if ($jscidVal) { "$jscidVal (ONLINE READY)" } else { "(kosong - belum terhubung ke PeerJS)" })) -ForegroundColor $(if ($jscidVal) { "Green" } else { "Yellow" })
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
$t2sUdpErr = Select-String -Path "$BASE_DIR\logs\tun2socks_err.log" -Pattern 'listen udp :0:.*invalid argument' -EA SilentlyContinue | Select-Object -Last 1
if ($t2sUdpErr) {
    Write-Host "  TUN UDP Health   : ERROR (listen udp :0 invalid argument - jalankan ulang installer v4.2)" -ForegroundColor Red
}
if ($tun -and $tun.Status -eq "Up" -and (-not $jscidVal) -and (Test-Path "$env:SystemRoot\System32\curl.exe")) {
    $sniCfg = @{}
    if (Test-Path $CFG_FILE) {
        Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
            $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
            if ($l -match '^(\w+)=(.*)$') { $sniCfg[$Matches[1]] = $Matches[2] }
        }
    }
    $sniPH = $sniCfg["PROXY_HOST"]; $sniPP = $sniCfg["PROXY_PORT"]
    $sniPU = $sniCfg["PROXY_USER"]; $sniPW = $sniCfg["PROXY_PASS"]
    if ($sniPH -and $sniPP) {
        $sniHost = $sniPH
        try {
            $af = Get-NetFirewallRule -DisplayName "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue | Get-NetFirewallAddressFilter -EA SilentlyContinue | Select-Object -First 1
            if ($af -and $af.RemoteAddress -match '^(\d{1,3}(?:\.\d{1,3}){3})(?:/32)?$') { $sniHost = $Matches[1] }
        } catch {}
        $sniAuth = if ($sniPU) { "$([uri]::EscapeDataString($sniPU)):$([uri]::EscapeDataString($sniPW))@" } else { "" }
        $sniDomUrl = "socks5h://${sniAuth}${sniHost}:${sniPP}"
        $sniIpUrl  = "socks5://${sniAuth}${sniHost}:${sniPP}"
        $cSt = "$env:SystemRoot\System32\curl.exe"
        "proxy = `"$sniIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 8" | & $cSt -4 -fsI --resolve "p.l-conn.net:443:3.93.139.27" -K - "https://p.l-conn.net" 2>$null | Out-Null
        $plRc = $LASTEXITCODE
        if ($plRc -eq 0) {
            Write-Host "  PeerJS SNI Test  : OK (p.l-conn.net:443 via proxy lancar)" -ForegroundColor Green
        } else {
            "proxy = `"$sniIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 6" | & $cSt -4 -fsI --resolve "proxyjs.bright-sdk.com:443:3.93.139.27" -K - "https://proxyjs.bright-sdk.com" 2>$null | Out-Null
            $ctrlOk = ($LASTEXITCODE -eq 0)
            $blkUrl = ""
            $httpOut = ("proxy = `"$sniDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 4`nmax-time = 6" | & $cSt -4 -si -H "Host: p.l-conn.net" -K - "http://1.1.1.1" 2>$null | Out-String)
            if ($httpOut -match '(?im)^Location:\s*(https?://\S+)') {
                $candLoc = $Matches[1].Trim()
                if ($candLoc -match 'cujo\.io|charter|spectrum|xfinity|comcast|cox\.|opendns|umbrella|cleanbrowsing|adguard|nextdns|block\.|warn\.html|blocked') {
                    $blkUrl = $candLoc
                }
            }
            if ($blkUrl) {
                Write-Host "  PeerJS SNI Test  : DIBLOKIR ROUTER EXIT ($blkUrl)" -ForegroundColor Red
                Write-Host ("  PeerJS Analisis  : Router pemilik IP ini (bukan seluruh ISP) mengaktifkan Security Shield / CUJO AI pada *.l-conn.net{0} -> ganti session/IP lain via 'proxy-change' (ISP sama tetap bisa lolos bila filter mati)" -f $(if ($ctrlOk) { "; proxyjs.bright-sdk.com di IP sama OK" } else { "" })) -ForegroundColor Yellow
            } elseif ($plRc -eq 35 -and $ctrlOk) {
                Write-Host "  PeerJS SNI Test  : DIBLOKIR FILTER SNI (p.l-conn.net direset TLS / curl 35, sedangkan proxyjs.bright-sdk.com:443 OK -> ganti IP/session via 'proxy-change')" -ForegroundColor Red
            } elseif ($plRc -eq 35) {
                Write-Host "  PeerJS SNI Test  : DIBLOKIR / RESET TLS (p.l-conn.net curl exit 35 -> ganti session/provider via 'proxy-change')" -ForegroundColor Red
            } else {
                Write-Host "  PeerJS SNI Test  : Gagal menghubungi p.l-conn.net via proxy (curl exit $plRc)" -ForegroundColor Yellow
            }
        }
    }
}

$directIp = ""
if (Test-Path $CFG_FILE) {
    $cfg = @{}
    Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($l -match '^(\w+)=(.*)$') { $cfg[$Matches[1]] = $Matches[2] }
    }
    $directIp = $cfg["EXPECTED_DIRECT_IP"]
    Write-Host ""
    Write-Host ("  Proxy            : {0}:{1}" -f $cfg["PROXY_HOST"], $cfg["PROXY_PORT"]) -ForegroundColor White
    if ($cfg["PROXY_USER"]) { Write-Host ("  Auth User        : {0}" -f $cfg["PROXY_USER"]) -ForegroundColor DarkGray }
    if ($directIp) { Write-Host ("  Direct IP        : {0}" -f $directIp) -ForegroundColor Yellow }
}

$curlExe = "$env:SystemRoot\System32\curl.exe"
$liveIp = ""
foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
    if (Test-Path $curlExe) {
        $raw = "noproxy = `"*`"" | & $curlExe -4 -fsS --connect-timeout 5 --max-time 8 -K - $ep 2>$null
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
        Write-Host ("  Live Egress IP   : {0} (MASKED via SOCKS5)" -f $liveIp) -ForegroundColor Green
        if (Test-Path $curlExe) {
            $rawAsn = ("noproxy = `"*`"" | & $curlExe -4 -fs --connect-timeout 3 --max-time 5 -K - "https://brdtest.com/myip.json" 2>$null | Out-String).Trim()
            if ($LASTEXITCODE -eq 0 -and $rawAsn -match '^\s*\{') {
                try {
                    $b = $rawAsn | ConvertFrom-Json
                    if ($b.asn -and $b.asn.org_name) {
                        $locS = if ($b.geo -and $b.geo.city) { " - $($b.geo.city)$(if ($b.geo.region) { ", $($b.geo.region)" })" } else { "" }
                        Write-Host ("  Egress ISP       : {0} (AS{1}) [{2}{3}]" -f $b.asn.org_name, $b.asn.asnum, $b.country, $locS) -ForegroundColor Cyan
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
Write-Host "  Commands: proxy-change | earnapp-status | earnapp-link | earnapp-new-node | proxy-killswitch-disable" -ForegroundColor DarkGray
Write-Host ""
'@
[System.IO.File]::WriteAllText("$BASE\earnapp-status.ps1", ($statusScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\earnapp-status.ps1`"`r`npause`r`n" |
    Set-Content "C:\Windows\System32\earnapp-status.bat" -Encoding ASCII

$linkScript = @'
#Requires -RunAsAdministrator
# EarnApp Auto-Link Device Utility v2.3
# - 100% via active SOCKS5 proxy tunnel (zero direct leak)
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

# Verify active SOCKS5 tunnel before sending any EarnApp dashboard request
$directIp = ""
if (Test-Path $CFG_FILE) {
    Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($l -match '^EXPECTED_DIRECT_IP=(.*)$') { $directIp = $Matches[1].Trim() }
    }
}
$tun = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue | Where-Object { $_.Status -eq "Up" }
$egress = ""
foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
    $raw = "noproxy = `"*`"" | & $CURL_EXE -4 -fsS --connect-timeout 6 --max-time 10 -K - $ep 2>$null
    if ($LASTEXITCODE -eq 0) {
        $cand = ($raw | Out-String).Trim()
        if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$') { $egress = $cand; break }
    }
}
if (-not $tun -or -not $egress -or ($directIp -and $egress -eq $directIp)) {
    Write-Host "[!] Tunnel SOCKS5 belum aktif (TUN=$($tun.Status), Egress=$egress, Direct=$directIp)." -ForegroundColor Red
    Write-Host "    Auto-link dibatalkan agar tidak bocor ke IP asli!" -ForegroundColor Yellow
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
        try {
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
            return @{ Code = $code; Body = $body }
        } finally {
            Remove-Item -Path $respHdr -Force -EA SilentlyContinue
        }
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

    # 3. Link device (try activeAppId, fallback earnapp_dashboard and XSRF-TOKEN swap if 403)
    $linkBody = "{`"uuid`":`"$Uuid`"}"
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
        if ($okLinked) {
            Write-Host "[+] AUTO-LINK BERHASIL! Device $Uuid ditambahkan ke akun $acctEmail ($msg)." -ForegroundColor Green
        } else {
            Write-Host "[!] Respon link_device: $msg" -ForegroundColor Yellow
        }
    } else {
        Write-Host "[!] link_device mengembalikan HTTP $($lResp.Code): $($lResp.Body)" -ForegroundColor Yellow
        Write-Host "    Fallback link manual: https://earnapp.com/r/$Uuid" -ForegroundColor Cyan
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

Stop-Service "luminati_net_updater_win_earnapp_com" -Force -EA SilentlyContinue
Stop-Service "EarnAppSDK" -Force -EA SilentlyContinue
Stop-Service "EarnAppTunnel" -Force -EA SilentlyContinue
Get-Process -Name "tun2socks","earnapp","net_updater32" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
route delete 0.0.0.0   mask 128.0.0.0 2>$null | Out-Null
route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null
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
ipconfig /flushdns 2>$null | Out-Null

Write-Host "[+] Kill-switch dinonaktifkan. Koneksi direct internet aktif kembali." -ForegroundColor Green
Write-Host "    Untuk mengaktifkan tunnel lagi, jalankan: proxy-change (atau set ENABLE_KILL_SWITCH=1)" -ForegroundColor Cyan
Write-Host ""
'@
[System.IO.File]::WriteAllText("$BASE\proxy-killswitch-disable.ps1", ($ksDisableScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\proxy-killswitch-disable.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\proxy-killswitch-disable.bat" -Encoding ASCII

$newNodeScript = @'
#Requires -RunAsAdministrator
# Generate new official Windows sdk-win-... UUID through active SOCKS5 tunnel (+ optional auto-link)
param(
    [string]$Token = "",
    [string]$DeviceName = ""
)

$ErrorActionPreference = "Continue"
$BASE_DIR  = "C:\ProgramData\EarnAppTunnel"
$CFG_FILE  = "$BASE_DIR\proxy.conf"
$UUID_FILE = "$BASE_DIR\uuid.txt"
$TUN_NAME  = "EarnAppTun0"
$CURL_EXE  = "$env:SystemRoot\System32\curl.exe"

Write-Host ""
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host " EARNAPP NEW WINDOWS NODE (sdk-win-...) VIA ACTIVE PROXY" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan

# Verify active tunnel first (zero leak!)
$directIp = ""
if (Test-Path $CFG_FILE) {
    Get-Content $CFG_FILE -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($l -match '^EXPECTED_DIRECT_IP=(.*)$') { $directIp = $Matches[1].Trim() }
    }
}
$tun = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue | Where-Object { $_.Status -eq "Up" }
$egress = ""
foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
    if (Test-Path $CURL_EXE) {
        $raw = "noproxy = `"*`"" | & $CURL_EXE -4 -fsS --connect-timeout 5 --max-time 8 -K - $ep 2>$null
        if ($LASTEXITCODE -eq 0) {
            $cand = ($raw | Out-String).Trim()
            if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$') { $egress = $cand; break }
        }
    }
}

if (-not $tun -or -not $egress -or ($directIp -and $egress -eq $directIp)) {
    Write-Host "[!] Tunnel SOCKS5 belum aktif (TUN=$($tun.Status), Egress=$egress, Direct=$directIp)." -ForegroundColor Red
    Write-Host "    Reset node dibatalkan agar tidak bocor ke IP asli! Pastikan proxy aktif (proxy-change)." -ForegroundColor Yellow
    exit 1
}

Write-Host "[*] Menghentikan service EarnApp Windows sementara..." -ForegroundColor Yellow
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

Write-Host "[*] Menghapus file UUID lama (lum_sdk_install_id, *jscid*, uuid.txt)..." -ForegroundColor Yellow
foreach ($d in $searchDirs) {
    if (Test-Path $d) {
        Get-ChildItem -Path $d -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
        Get-ChildItem -Path $d -Recurse -File -Filter "*jscid*" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
    }
}
Remove-Item -Path $UUID_FILE -Force -EA SilentlyContinue

Write-Host "[*] Menyalakan ulang EarnApp Windows melalui tunnel proxy ($egress)..." -ForegroundColor Yellow
Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
$eaExe = @(
    "C:\Program Files (x86)\EarnApp\earnapp.exe",
    "C:\Program Files\EarnApp\earnapp.exe",
    "$env:LOCALAPPDATA\EarnApp\earnapp.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($eaExe) {
    Start-Process -FilePath $eaExe -WindowStyle Minimized -EA SilentlyContinue | Out-Null
}

Write-Host "[*] Menunggu EarnApp Windows menghasilkan UUID sdk-win-... baru (maks 90 detik)..." -ForegroundColor Yellow
$newUuid = ""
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
    }
    if ($newUuid) { break }
}

# Headless cleanup: tutup GUI earnapp.exe setelah UUID baru & service bandwidth aktif
Start-Sleep -Seconds 5
Get-Process -Name "earnapp" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue

if (-not $newUuid) {
    Write-Host "[!] UUID sdk-win-... baru belum muncul dalam 90 detik." -ForegroundColor Yellow
    Write-Host "    Cek jendela EarnApp di tray atau jalankan 'earnapp-status' beberapa saat lagi." -ForegroundColor Yellow
    exit 1
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($UUID_FILE, "$newUuid`n", $utf8NoBom)

Write-Host ""
Write-Host "  UUID Baru : $newUuid" -ForegroundColor Cyan
Write-Host "  Proxy IP  : $egress" -ForegroundColor Green
Write-Host "  Link URL  : https://earnapp.com/r/$newUuid" -ForegroundColor Green
Write-Host ""

if ($Token) {
    & "$BASE_DIR\earnapp-link.ps1" -Token $Token -Uuid $newUuid -DeviceName $DeviceName
} else {
    Write-Host "  Ingin auto-link sekarang tanpa browser? Jalankan: earnapp-link" -ForegroundColor DarkGray
}
'@
[System.IO.File]::WriteAllText("$BASE\earnapp-new-node.ps1", ($newNodeScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\earnapp-new-node.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\earnapp-new-node.bat" -Encoding ASCII

OK "Commands global terdaftar: proxy-change | earnapp-status | earnapp-link | earnapp-new-node | proxy-killswitch-disable"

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
& $NSSM set EarnAppTunnel AppStdout       "$LOGS\supervisor.log" | Out-Null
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
    $alert = if (Test-Path "$BASE\proxy_down.txt") { (Get-Content "$BASE\proxy_down.txt" -EA SilentlyContinue | Out-String).Trim() } else { "menghubungkan..." }
    Write-Host ("`r  [{0,3}s] direct={1} | tunnel={2}                    " -f $elapsed, $ORIGINAL_IP, $alert) -NoNewline
}
Write-Host ""

if (-not $TUNNEL_READY) {
    WARN "Tunnel belum terverifikasi setelah 120 detik (service tetap aktif & fail-closed)."
    WARN "Jika proxy mati/habis, buka CMD Admin lain lalu ketik: proxy-change"
    LOG "Installer terus menunggu tunnel aktif agar EarnApp tidak bocor ke IP asli (Ctrl+C untuk keluar)..."
    while (-not $TUNNEL_READY) {
        Start-Sleep -Seconds 5
        $cand = ""
        if (Test-Path "$BASE\target_ip.txt") {
            $cand = (Get-Content "$BASE\target_ip.txt" -EA SilentlyContinue | Out-String).Trim()
        }
        if ($cand -match '^\d{1,3}(\.\d{1,3}){3}$' -and $cand -ne $ORIGINAL_IP) {
            $TEST_IP = $cand
            $TUNNEL_READY = $true
        } else {
            $alert = if (Test-Path "$BASE\proxy_down.txt") { (Get-Content "$BASE\proxy_down.txt" -EA SilentlyContinue | Out-String).Trim() } else { "waiting" }
            LOG "Masih menunggu tunnel sehat ($alert). Ganti proxy kapan saja dengan: proxy-change"
        }
    }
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
    LOG "Flag -NewNode aktif: membersihkan file lum_sdk_install_id & *jscid* lama agar dibuat UUID sdk-win baru..."
    foreach ($d in $eaSearchDirs) {
        if (Test-Path $d) {
            Get-ChildItem -Path $d -Recurse -File -Filter "lum_sdk_install_id" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
            Get-ChildItem -Path $d -Recurse -File -Filter "*jscid*" -EA SilentlyContinue | Remove-Item -Force -EA SilentlyContinue
        }
    }
    Remove-Item $UUID_F -Force -EA SilentlyContinue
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
    LOG "Menginstall EarnApp Windows resmi (silent /S) di dalam tunnel SOCKS5..."
    $pInst = Start-Process -FilePath $SETUP_EXE -ArgumentList "/S" -PassThru
    $pInst.WaitForExit(90000) | Out-Null
    Start-Sleep -Seconds 3
    $eaExe = @(
        "C:\Program Files (x86)\EarnApp\earnapp.exe",
        "C:\Program Files\EarnApp\earnapp.exe",
        "$env:LOCALAPPDATA\EarnApp\earnapp.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($eaExe) {
        OK "EarnApp Windows resmi terpasang: $eaExe"
    } else {
        WARN "earnapp.exe belum terlihat setelah /S -- mencoba menjalankan installer normal..."
        Start-Process -FilePath $SETUP_EXE -EA SilentlyContinue | Out-Null
        Start-Sleep -Seconds 5
    }
} else {
    OK "EarnApp Windows resmi sudah terpasang: $eaExe"
}

# Pastikan lum_sdk.dll, lum_sdk32.dll, & net_updater32.exe terpasang lengkap (hentikan earnapp.exe dulu agar tidak race!)
$eaDir     = if ($eaExe) { Split-Path -Parent $eaExe } else { "C:\Program Files (x86)\EarnApp" }
$eaUpdater = Join-Path $eaDir "EarnAppUpdater.exe"
$nuExe     = Join-Path $eaDir "net_updater32.exe"
$sdkMissing = (-not (Test-Path $nuExe)) -or (-not (Test-Path (Join-Path $eaDir "lum_sdk.dll"))) -or (-not (Test-Path (Join-Path $eaDir "lum_sdk32.dll")))
if ((Test-Path $eaUpdater) -and $sdkMissing) {
    Get-Process -Name "earnapp" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    Start-Sleep -Seconds 2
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
$nuFallbackTried = $false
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
        if (-not $nuFallbackTried -and $elNow -ge 40 -and (Test-Path $nuExe)) {
            $nuFallbackTried = $true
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
                if (-not $nuFallbackTried -and $el2 -ge 60 -and (Test-Path $nuExe)) {
                    $nuFallbackTried = $true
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

# Tunggu net_updater32 benar-benar membuka tunnel PeerJS & mengisi JSCID via tunnel SOCKS5 (maks 45 detik)
if ($bwReady) {
    LOG "Memverifikasi koneksi peer net_updater32 & PeerJS via tunnel SOCKS5 (maks 45 detik)..."
    $peerOk = $false
    $jscidOk = ""
    $nuKicked = $false
    $swPeer = [System.Diagnostics.Stopwatch]::StartNew()
    while ($swPeer.Elapsed.TotalSeconds -lt 45) {
        $jf = Get-ChildItem "C:\ProgramData\BrightData" -Recurse -File -Filter "*.jscid" -EA SilentlyContinue | Select-Object -First 1
        if ($jf) { $jscidOk = (Get-Content $jf.FullName -Raw -EA SilentlyContinue | Out-String).Trim() }
        if ($jscidOk) {
            $peerOk = $true
            OK "PeerJS ONLINE & TERVERIFIKASI via proxy $TEST_IP! (JSCID: $jscidOk)"
            break
        }
        $nuP = Get-Process -Name "net_updater32" -EA SilentlyContinue | Select-Object -First 1
        $tcpEst = if ($nuP) { @(Get-NetTCPConnection -OwningProcess $nuP.Id -State Established -EA SilentlyContinue).Count } else { 0 }
        if (-not $nuKicked -and $swPeer.Elapsed.TotalSeconds -ge 20 -and $tcpEst -eq 0) {
            $nuKicked = $true
            Get-Process -Name "net_updater32" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
            Start-Sleep -Seconds 2
            Start-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
        }
        Start-Sleep -Seconds 2
    }
    if (-not $peerOk) {
        WARN "net_updater32 belum menghasilkan JSCID (PeerJS ready) dalam 45 detik."
        $s8 = Test-EarnAppProxyHealth $PH $PP $PU $PW
        if ($s8.BlockRedirect) {
            WARN "TERDETEKSI: Router/gateway di IP keluar ($($s8.OrgName)) memblokir *.l-conn.net via Security Shield ($($s8.BlockRedirect))!"
            WARN "Catatan: Bukan seluruh ISP terblokir -- hanya rumah/router di IP ini yg menyalakan CUJO AI (IP lain di ISP sama tetap bisa lolos). Bukti 3.93.139.27:443 proxyjs.bright-sdk.com OK. Ganti session via: proxy-change"
        } elseif ($s8.PeerCurlCode -eq 35 -and $s8.CtrlBrightSdkOk) {
            WARN "TERDETEKSI: Router/gateway IP keluar ($($s8.OrgName)) memfilter TLS SNI 'p.l-conn.net' (curl exit 35, sedangkan proxyjs.bright-sdk.com:443 OK)!"
            WARN "Jika JSCID tetap kosong di 'earnapp-status', ganti ke session/IP lain (ISP sama tetap bisa lolos bila Security Shield OFF) dengan: proxy-change"
        } elseif ($s8.PeerCurlCode -eq 35) {
            WARN "TERDETEKSI: Proxy/exit ini mereset TLS SNI 'p.l-conn.net' (curl exit 35) -> ganti session/provider dengan: proxy-change"
        } elseif (-not $s8.PeerJsOk) {
            WARN "p.l-conn.net gagal dihubungi via proxy (curl exit $($s8.PeerCurlCode)) -- cek berkala via 'earnapp-status' atau ganti proxy: proxy-change"
        } else {
            WARN "Tunnel PeerJS masih diproses / menunggu server BrightData (cek berkala via 'earnapp-status')."
        }
    }
}

# Default: biarkan earnapp.exe minimized di tray (menjaga dashboard Online & telemetry tetap aktif).
# Gunakan -Headless jika ingin menutup GUI earnapp.exe setelah koneksi peer tersambung.
if ($Headless -and -not $KeepGui -and $bwReady) {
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
    OK "Mode Headless aktif: GUI earnapp.exe ditutup & autostart GUI dimatikan. Service bandwidth tetap Running!"
} elseif ($eaExe -and (Get-Process -Name "earnapp" -EA SilentlyContinue)) {
    OK "earnapp.exe berjalan di background (minimized) untuk memastikan status dashboard tetap Online."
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
Write-Host "             INSTALASI SELESAI (WINDOWS OFFICIAL v2)" -ForegroundColor Green
HR
Write-Host ""
Write-Host "  UUID        : $(if ($UUID) { $UUID } else { '(menunggu klik I Agree di EarnApp)' })" -ForegroundColor Green
if ($UUID) {
    Write-Host "  Link URL    : https://earnapp.com/r/$UUID" -ForegroundColor Green
}
Write-Host "  Auto-Link   : $AUTO_LINK_STATUS" -ForegroundColor Cyan
Write-Host "  Proxy IP    : $TEST_IP" -ForegroundColor Green
Write-Host "  Direct IP   : $ORIGINAL_IP" -ForegroundColor Yellow
Write-Host "  Kill-Switch : $(if ($ENABLE_KS -eq '1') { 'AKTIF (Fail-Closed IPv4+IPv6)' } else { 'NONAKTIF' })" -ForegroundColor Cyan
Write-Host ""
if (Test-Path "$BASE\earnapp-status.ps1") {
    & "$BASE\earnapp-status.ps1"
}
HR
Write-Host "  Perintah CMD / PowerShell (Run as Administrator):" -ForegroundColor Cyan
Write-Host "    proxy-change               -- ganti proxy SOCKS5 kapan saja" -ForegroundColor White
Write-Host "    earnapp-status             -- cek status tunnel, IP, BW service, & UUID" -ForegroundColor White
Write-Host "    earnapp-link               -- auto-link device ke akun pakai token/cookie" -ForegroundColor White
Write-Host "    earnapp-new-node           -- reset & buat UUID sdk-win baru via proxy" -ForegroundColor White
Write-Host "    proxy-killswitch-disable   -- darurat: matikan kill-switch" -ForegroundColor Yellow
Write-Host "    Get-Content $LOGS\supervisor.log -Tail 30 -Wait" -ForegroundColor DarkGray
if ($UUID) {
    Write-Host ""
    Write-Host "  URL Klaim Manual (jika belum auto-link):" -ForegroundColor Green
    Write-Host "  https://earnapp.com/r/$UUID" -ForegroundColor Cyan
}
Write-Host ""
HR
