#Requires -RunAsAdministrator
# ==============================================================================
#  EarnApp + SOCKS5 Proxy Tunnel Installer for Windows
#  Full Windows equivalent of gf1_decoded.sh (Linux)
#  - Full SOCKS5 TUN tunnel (tun2socks + WinTun)
#  - Fail-closed Windows Firewall Kill-Switch (IPv4 + IPv6, RDP/LAN safe)
#  - Auto-download EarnApp SDK (works on fresh Windows PC / VPS)
#  - Auto-register new EarnApp SDK node THROUGH verified proxy tunnel
#  - Live proxy switching anytime via: proxy-change
# ==============================================================================
param(
    [string]$ProxyInput = "",
    [switch]$ForceReconfigure,
    [switch]$NewNode,
    [switch]$NoKillSwitch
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
Write-Host "  EARNAPP + FULL SOCKS5 PROXY INSTALLER FOR WINDOWS" -ForegroundColor Cyan
Write-Host "  Auto-Reconnect | Fail-Closed Kill-Switch | Auto-Register SDK" -ForegroundColor DarkGray
HR
Write-Host ""

$BASE     = "C:\ProgramData\EarnAppTunnel"
$BIN      = "$BASE\bin"
$LOGS     = "$BASE\logs"
$SDATA    = "$env:LOCALAPPDATA\EarnApp\data"
$CFG_FILE = "$BASE\proxy.conf"
$UUID_F   = "$BASE\uuid.txt"
$NSSM     = "$BIN\nssm.exe"
$T2S      = "$BIN\tun2socks.exe"
$WINTUN   = "$BIN\wintun.dll"
$SDK      = "$BASE\distributed_compute_sdk.exe"
$PS_EXE   = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$TUN_NAME = "EarnAppTun0"
$FW_GROUP = "EarnAppKillSwitch"

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

foreach ($d in @($BASE, $BIN, $LOGS, $SDATA)) {
    New-Item -ItemType Directory -Force -Path $d | Out-Null
}

# ------------------------------------------------------------------------------
# STEP 1 - Proxy input / load saved config
# ------------------------------------------------------------------------------
LOG "Memuat konfigurasi proxy SOCKS5..."
$PH = ""; $PP = ""; $PU = ""; $PW = ""
$ENABLE_KS = if ($NoKillSwitch) { "0" } else { "1" }
$cfgLoaded = $false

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
    $ProxyInput = $ProxyInput.Trim()
    if ($ProxyInput -match '^socks5h?://') {
        $uri = [System.Uri]$ProxyInput
        $PH = $uri.Host
        $PP = [string]$uri.Port
        if ($uri.UserInfo) {
            $ui = $uri.UserInfo -split ':', 2
            $PU = [uri]::UnescapeDataString($ui[0])
            $PW = if ($ui.Count -ge 2) { [uri]::UnescapeDataString($ui[1]) } else { "" }
        }
    } else {
        $parts = $ProxyInput -split ':', 4
        $PH = $parts[0]
        $PP = if ($parts.Count -ge 2) { $parts[1] } else { "" }
        $PU = if ($parts.Count -ge 3) { $parts[2] } else { "" }
        $PW = if ($parts.Count -ge 4) { $parts[3] } else { "" }
    }
}

if (-not $PH -or $PH -notmatch '^[A-Za-z0-9.\-]+$' -or $PH.StartsWith('.') -or $PH.EndsWith('.')) {
    ERR "Host proxy tidak valid. Gunakan IPv4 atau nama domain."
}
if ($PP -notmatch '^\d+$' -or [int]$PP -lt 1 -or [int]$PP -gt 65535) {
    ERR "Port proxy harus angka 1-65535."
}
if (($PU -and -not $PW) -or (-not $PU -and $PW)) {
    ERR "Username dan password harus diisi berpasangan."
}

Write-Host ""
Write-Host "Konfigurasi proxy:" -ForegroundColor Cyan
Write-Host "  Host        : $PH"
Write-Host "  Port        : $PP"
if ($PU) { Write-Host "  Auth        : ${PU}:********" }
Write-Host "  Kill-Switch : $(if ($ENABLE_KS -eq '1') { 'ENABLED (Fail-Closed Full IPv4+IPv6)' } else { 'DISABLED' })"
HR

# ------------------------------------------------------------------------------
# STEP 2 - Stop tunnel lama & ambil IP asli (baseline) + RDP admin IP
# ------------------------------------------------------------------------------
LOG "Menghentikan tunnel lama sementara agar baseline IP & download lancar..."
foreach ($s in @("EarnAppTunnel", "EarnAppTun2Socks", "EarnAppSDK", "EarnAppSupervisor")) {
    Stop-Service $s -Force -EA SilentlyContinue
}
Get-Process -Name "tun2socks", "distributed_compute_sdk" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null
Get-NetFirewallRule -EA SilentlyContinue | Where-Object { $_.DisplayName -match 'EarnApp' } | Remove-NetFirewallRule -EA SilentlyContinue | Out-Null
route delete 0.0.0.0   mask 128.0.0.0 2>$null | Out-Null
route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null
Start-Sleep -Seconds 2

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
# STEP 3 - Siapkan binaries (NSSM, tun2socks, wintun, EarnApp SDK)
# ------------------------------------------------------------------------------
LOG "Memeriksa & menyiapkan binaries (direct sebelum kill-switch)..."

function Download-FileSafe([string]$url, [string]$dest, [string]$name) {
    if (Test-Path $dest) { OK "$name sudah ada di cache."; return }
    LOG "Downloading $name ..."
    try {
        if (Test-Path $curlExe) {
            & $curlExe -fL --retry 3 --connect-timeout 15 --max-time 240 -sS $url -o $dest
            if ($LASTEXITCODE -ne 0) { throw "curl exit $LASTEXITCODE" }
        } else {
            Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -TimeoutSec 240 -ErrorAction Stop
        }
        OK "$name downloaded."
    } catch {
        Remove-Item $dest -Force -EA SilentlyContinue
        ERR "Gagal download ${name}: $_"
    }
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
        Download-FileSafe "https://nssm.cc/ci/nssm-2.24-101-g897c7ad.zip" "$env:TEMP\nssm.zip" "nssm"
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

# 3.4 Deteksi versi EarnApp Windows terbaru (untuk registrasi API & auto-download SDK)
$WIN_VER = "1.764.57"
try {
    $dlJson = Invoke-RestMethod -Uri "https://earnapp.com/dashboard/api/downloads" -TimeoutSec 10 -EA SilentlyContinue
    if ($dlJson -and $dlJson.win -and $dlJson.win.version) {
        $WIN_VER = [string]$dlJson.win.version
    }
} catch {}
OK "Versi EarnApp Windows: $WIN_VER"

# 3.5 EarnApp SDK (pakai lokal jika ada, atau auto-download + extract dari CDN resmi BrightData)
$sdkCandidate = @(
    "$scriptDir\extracted\distributed_compute_sdk.exe",
    "$scriptDir\EarnApp-Service\distributed_compute_sdk.exe",
    "e:\Project\REA-Earnapp\extracted\distributed_compute_sdk.exe",
    $SDK
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($sdkCandidate -and $sdkCandidate -ne $SDK) {
    Copy-Item $sdkCandidate $SDK -Force
    OK "SDK disalin dari lokal: $([Math]::Round((Get-Item $SDK).Length / 1MB, 1)) MB"
} elseif (Test-Path $SDK) {
    OK "SDK sudah ada: $([Math]::Round((Get-Item $SDK).Length / 1MB, 1)) MB"
} else {
    LOG "SDK tidak ditemukan lokal -- mengunduh EarnApp Windows installer resmi ($WIN_VER)..."
    $setupExe = "$env:TEMP\earnapp-setup-$WIN_VER.exe"
    $downloadedSetup = $false
    foreach ($verTry in @($WIN_VER, "1.764.57", "1.761.692")) {
        try {
            $urlTry = "https://brightdata.com/static/earnapp-setup-$verTry.exe"
            Download-FileSafe $urlTry $setupExe "earnapp-setup-$verTry.exe"
            if ((Test-Path $setupExe) -and (Get-Item $setupExe).Length -gt 5000000) {
                $WIN_VER = $verTry
                $downloadedSetup = $true
                break
            }
            Remove-Item $setupExe -Force -EA SilentlyContinue
        } catch {}
    }
    if (-not $downloadedSetup) { ERR "Gagal mengunduh EarnApp installer resmi dari BrightData CDN." }

    # Cari 7z.exe lokal atau siapkan 7z portable di TEMP untuk extract NSIS
    $sevenZ = @(
        "C:\Program Files\7-Zip\7z.exe",
        "C:\Program Files (x86)\7-Zip\7z.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1

    $temp7zDir = "$env:TEMP\ea_7z_portable"
    if (-not $sevenZ) {
        LOG "Menyiapkan 7-Zip portable untuk mengekstrak distributed_compute_sdk.exe..."
        New-Item -ItemType Directory -Force -Path $temp7zDir | Out-Null
        $sevenZr = "$temp7zDir\7zr.exe"
        $sevenZPkg = "$temp7zDir\7z2301-x64.exe"
        Download-FileSafe "https://www.7-zip.org/a/7zr.exe" $sevenZr "7zr.exe"
        Download-FileSafe "https://www.7-zip.org/a/7z2301-x64.exe" $sevenZPkg "7z2301-x64.exe"
        & $sevenZr x $sevenZPkg "-o$temp7zDir" 7z.exe 7z.dll -y 2>&1 | Out-Null
        $sevenZ = "$temp7zDir\7z.exe"
    }
    if (-not (Test-Path $sevenZ)) { ERR "7z.exe tidak tersedia untuk ekstraksi SDK." }

    $exDir = "$env:TEMP\ea_sdk_extract"
    Remove-Item $exDir -Recurse -Force -EA SilentlyContinue
    New-Item -ItemType Directory -Force -Path $exDir | Out-Null
    LOG "Mengekstrak distributed_compute_sdk.exe dari installer..."
    & $sevenZ x $setupExe "-o$exDir" distributed_compute_sdk.exe -y 2>&1 | Out-Null
    $extractedSdk = Get-ChildItem $exDir -Recurse -Filter "distributed_compute_sdk.exe" | Select-Object -First 1
    if (-not $extractedSdk) { ERR "distributed_compute_sdk.exe tidak ditemukan di dalam installer." }
    Copy-Item $extractedSdk.FullName $SDK -Force
    Remove-Item $exDir, $setupExe, $temp7zDir -Recurse -Force -EA SilentlyContinue
    OK "SDK berhasil diekstrak: $([Math]::Round((Get-Item $SDK).Length / 1MB, 1)) MB"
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
$DNS_SERVERS     = @("8.8.8.8", "1.1.1.1")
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
            $items += @{
                IfIndex = [int]$_.ifIndex
                Name    = $_.Name
                IsDhcp  = [string]::IsNullOrWhiteSpace($staticNs)
                Servers = $curDns
            }
        }
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        $json = ConvertTo-Json -InputObject @($items) -Depth 4
        [System.IO.File]::WriteAllText($DNS_BACKUP_PATH, $json, $utf8NoBom)
    } catch {}
}

function Lock-DNS {
    Save-DnsBackup
    Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne $TUN_NAME } | ForEach-Object {
        Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses $DNS_SERVERS -EA SilentlyContinue
    }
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
            $script:KS_SIG = "disabled"
            WL "[KILLSWITCH] Nonaktif (ENABLE_KILL_SWITCH=0)."
        }
        return
    }

    $sig = "${proxyIP}:${proxyPort}|rdp=$rdpAdminIp"
    if ($sig -eq $script:KS_SIG) { return }

    Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null

    # NOTE: In Windows Firewall, Block rules ALWAYS override Allow rules.
    # We use exact complement IP/port exclusion ranges so:
    # - Traffic originating from EarnAppTun0 (198.18.0.1) and loopback (127.0.0.0/8) is NEVER blocked
    # - Traffic to local LAN (RFC1918/link-local), DHCP (67-68), DNS (8.8.8.8/1.1.1.1:53),
    #   RDP (local port 3389 / RDP admin IP), and PROXY_IP:PROXY_PORT is NEVER blocked
    # - ALL other direct IPv4 and ALL global IPv6 outbound traffic is BLOCKED fail-closed!
    $nonTunLocalIPv4 = @("0.0.0.0-126.255.255.255", "128.0.0.0-198.17.255.255", "198.18.0.2-255.255.255.255")
    $globalIPv6      = @("::2-fe7f:ffff:ffff:ffff:ffff:ffff:ffff:ffff", "fec0::-ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff")
    $nonDnsRemote    = Get-ExcludedIPv4Ranges $DNS_SERVERS
    $lanAndInfra     = @("10.0.0.0/8", "127.0.0.0/8", "169.254.0.0/16", "172.16.0.0/12", "192.168.0.0/16", "224.0.0.0/4", "255.255.255.255/32")
    if ($rdpAdminIp -match '^\d{1,3}(\.\d{1,3}){3}$') { $lanAndInfra += "$rdpAdminIp/32" }

    # 1. Strict SDK-level lock (even on LAN/RDP ports, SDK only uses EarnAppTun0 or DNS 53)
    New-NetFirewallRule -DisplayName "EarnApp-KS-SDK-TCP" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Program $SDK_EXE -Protocol TCP `
        -LocalAddress $nonTunLocalIPv4 -EA SilentlyContinue | Out-Null

    New-NetFirewallRule -DisplayName "EarnApp-KS-SDK-UDP" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Program $SDK_EXE -Protocol UDP `
        -RemotePort @("1-52", "54-65535") `
        -LocalAddress $nonTunLocalIPv4 -EA SilentlyContinue | Out-Null

    New-NetFirewallRule -DisplayName "EarnApp-KS-SDK-UDP53" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Program $SDK_EXE -Protocol UDP `
        -RemotePort "53" -RemoteAddress $nonDnsRemote `
        -LocalAddress $nonTunLocalIPv4 -EA SilentlyContinue | Out-Null

    New-NetFirewallRule -DisplayName "EarnApp-KS-SDK-IPv6" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Program $SDK_EXE `
        -RemoteAddress @("::2-ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff") -EA SilentlyContinue | Out-Null

    # 2. Full system-wide fail-closed kill-switch (IPv4 + IPv6)
    $sysTcpExcl = @($lanAndInfra + $DNS_SERVERS)
    if ($proxyIP -match '^\d{1,3}(\.\d{1,3}){3}$') { $sysTcpExcl += "$proxyIP/32" }

    # Block all non-TUN outbound TCP except LAN, DNS IPs, Proxy IP, and local RDP sport 3389
    New-NetFirewallRule -DisplayName "EarnApp-KS-SYS-TCP" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Protocol TCP `
        -LocalAddress $nonTunLocalIPv4 -LocalPort @("1-3388", "3390-65535") `
        -RemoteAddress (Get-ExcludedIPv4Ranges $sysTcpExcl) -EA SilentlyContinue | Out-Null

    # Restrict DNS IPs on TCP to port 53 only
    New-NetFirewallRule -DisplayName "EarnApp-KS-SYS-DnsTcpPorts" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Protocol TCP `
        -LocalAddress $nonTunLocalIPv4 `
        -RemoteAddress $DNS_SERVERS -RemotePort @("1-52", "54-65535") -EA SilentlyContinue | Out-Null

    # Restrict Proxy IP on TCP to PROXY_PORT only
    if ($proxyIP -match '^\d{1,3}(\.\d{1,3}){3}$' -and $proxyPort -match '^\d+$') {
        $p = [int]$proxyPort
        $ports = @()
        if ($p -gt 1)     { $ports += "1-$($p - 1)" }
        if ($p -lt 65535) { $ports += "$($p + 1)-65535" }
        if ($ports.Count -gt 0) {
            New-NetFirewallRule -DisplayName "EarnApp-KS-SYS-ProxyPorts" -Group $FW_GROUP `
                -Direction Outbound -Action Block -Protocol TCP `
                -LocalAddress $nonTunLocalIPv4 `
                -RemoteAddress $proxyIP -RemotePort $ports -EA SilentlyContinue | Out-Null
        }
    }

    # Block non-TUN outbound UDP (allows DNS 53 to 8.8.8.8/1.1.1.1, DHCP 67-68, and LAN)
    New-NetFirewallRule -DisplayName "EarnApp-KS-SYS-UDP" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Protocol UDP `
        -LocalAddress $nonTunLocalIPv4 -RemotePort @("1-52", "54-66", "69-65535") `
        -RemoteAddress (Get-ExcludedIPv4Ranges $lanAndInfra) -EA SilentlyContinue | Out-Null

    $dnsAndLan = @($lanAndInfra + $DNS_SERVERS)
    New-NetFirewallRule -DisplayName "EarnApp-KS-SYS-UDP53" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Protocol UDP `
        -LocalAddress $nonTunLocalIPv4 -RemotePort "53" `
        -RemoteAddress (Get-ExcludedIPv4Ranges $dnsAndLan) -EA SilentlyContinue | Out-Null

    # Block non-TUN ICMPv4 to public internet
    New-NetFirewallRule -DisplayName "EarnApp-KS-SYS-ICMP" -Group $FW_GROUP `
        -Direction Outbound -Action Block -Protocol ICMPv4 `
        -LocalAddress $nonTunLocalIPv4 `
        -RemoteAddress (Get-ExcludedIPv4Ranges $lanAndInfra) -EA SilentlyContinue | Out-Null

    # Block all global/routable IPv6 outbound (zero IPv6 leak)
    New-NetFirewallRule -DisplayName "EarnApp-KS-SYS-IPv6" -Group $FW_GROUP `
        -Direction Outbound -Action Block `
        -RemoteAddress $globalIPv6 -EA SilentlyContinue | Out-Null

    $script:KS_SIG = $sig
    WL "[KILLSWITCH] Fail-closed AKTIF (full IPv4+IPv6). Hanya TUN + proxy ${proxyIP}:${proxyPort} + DNS/LAN yang diizinkan."
}

function Remove-KillSwitch {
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

function Test-Proxy([string]$ip, [string]$port, [string]$u, [string]$pw) {
    if (-not (Test-TcpPort $ip ([int]$port) 4000)) {
        $script:LAST_TEST_ERR = "TCP unreachable (${ip}:${port})"
        return $null
    }

    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe)) { $curlExe = "curl.exe" }

    $proxyCfgUrl = Make-ProxyUrl $ip $port $u $pw "socks5h"
    foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
        $cfgLines = @(
            "ipv4",
            "silent",
            "show-error",
            "fail",
            "connect-timeout = 6",
            "max-time = 10",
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
            $script:LAST_TEST_ERR = "curl($rc): $out"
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

function Stop-Tun2Socks {
    if ($script:T2S_PROC -and -not $script:T2S_PROC.HasExited) {
        try { $script:T2S_PROC.Kill(); $script:T2S_PROC.WaitForExit(5000) | Out-Null } catch {}
    }
    Get-Process -Name "tun2socks" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    $script:T2S_PROC = $null
}

function Stop-EarnAppSDK {
    $svc = Get-Service "EarnAppSDK" -EA SilentlyContinue
    if ($svc -and $svc.Status -ne "Stopped") {
        Stop-Service "EarnAppSDK" -Force -EA SilentlyContinue
        WL "[EARNAPP] EarnAppSDK dihentikan (tunnel belum aktif)."
    }
}

function Ensure-EarnAppSDK {
    $svc = Get-Service "EarnAppSDK" -EA SilentlyContinue
    if (-not $svc) { return }
    if ($script:NEEDS_EA) {
        if ($svc.Status -eq "Running") {
            Restart-Service "EarnAppSDK" -Force -EA SilentlyContinue
        } else {
            Start-Service "EarnAppSDK" -EA SilentlyContinue
        }
        $script:NEEDS_EA = $false
        WL "[EARNAPP] EarnAppSDK di-restart via tunnel."
    } elseif ($svc.Status -ne "Running") {
        Start-Service "EarnAppSDK" -EA SilentlyContinue
        WL "[EARNAPP] EarnAppSDK dijalankan."
    }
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

        WL "[TEST] Menguji proxy ${PH}:${PP} ($PROXY_IP)..."
        $PROXY_TEST = Test-Proxy $PROXY_IP $PP $PU $PW
        if (-not $PROXY_TEST) {
            $script:NEEDS_EA = $true
            Stop-EarnAppSDK
            Remove-Item $TARGET_IP_FILE -Force -EA SilentlyContinue
            "PROXY_DOWN: $($script:LAST_TEST_ERR)" | Set-Content $DOWN_FLAG_FILE -Encoding UTF8 -EA SilentlyContinue
            WL "[AUTO-RECONNECT] Proxy tidak aktif ($($script:LAST_TEST_ERR)). Retry ${RETRY_DELAY}s..."
            Start-Sleep -Seconds $RETRY_DELAY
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

        Set-NetIPInterface -InterfaceIndex $tunIfIndex -InterfaceMetric 5 -EA SilentlyContinue
        Set-DnsClientServerAddress -InterfaceIndex $tunIfIndex -ServerAddresses $DNS_SERVERS -EA SilentlyContinue

        if (-not (Set-TunRoutes $tunIfIndex)) {
            WL "[WARN] Gagal pasang TUN routes 0/1+128/1, retry..."
            Clear-TunRoutes
            Stop-Tun2Socks
            Start-Sleep -Seconds $RETRY_DELAY
            continue
        }

        WL "[TUN] Adapter $TUN_NAME up (if=$tunIfIndex) | IP=$TUN_IP | Routes 0/1+128/1 -> tun"

        Start-Sleep -Seconds 2
        $initEgress = Check-Egress
        if ($initEgress -and (-not $EXPECTED_IP -or $initEgress -ne $EXPECTED_IP)) {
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

        while ($script:T2S_PROC -and -not $script:T2S_PROC.HasExited) {
            for ($s = 0; $s -lt $CHECK_INTERVAL; $s++) {
                Start-Sleep -Seconds 1
                if ($script:T2S_PROC.HasExited) { break }
                if (Test-Path $RELOAD_FLAG) { break }
                $curMtime = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
                if ($curMtime -and $cfgMtime -and $curMtime -ne $cfgMtime) { break }
            }
            if ($script:T2S_PROC.HasExited) { break }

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
                $sdkSt = (Get-Service "EarnAppSDK" -EA SilentlyContinue).Status
                WL "[ONLINE] Tunnel aktif | Egress: $eip | SDK: $sdkSt"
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
        Start-Sleep -Seconds $RETRY_DELAY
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
        exit 1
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
    exit 1
}
if ($p -notmatch '^\d+$' -or [int]$p -lt 1 -or [int]$p -gt 65535) {
    Write-Host "[ERROR] Port harus angka 1-65535: $p" -ForegroundColor Red
    exit 1
}
if (($u -and -not $pw) -or (-not $u -and $pw)) {
    Write-Host "[ERROR] Username dan password harus diisi berpasangan." -ForegroundColor Red
    exit 1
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
    $sdkSt = (Get-Service "EarnAppSDK" -EA SilentlyContinue).Status
    Write-Host "[+] SUKSES! Tunnel aktif dengan proxy baru!" -ForegroundColor Green
    Write-Host "    Proxy     : ${h}:${p}" -ForegroundColor Cyan
    Write-Host "    Egress IP : $verifiedIp (Direct: $(if ($expectedDirect) { $expectedDirect } else { 'unknown' }))" -ForegroundColor Green
    Write-Host "    EarnAppSDK: $sdkSt" -ForegroundColor Green
} else {
    Write-Host "[!] Proxy baru belum terverifikasi dalam 35 detik." -ForegroundColor Yellow
    if ($lastAlert) { Write-Host "    Status: $lastAlert" -ForegroundColor Red }
    Write-Host "    Supervisor tetap auto-retry di background." -ForegroundColor Yellow
    Write-Host "    Jika proxy mati/habis, jalankan lagi: proxy-change" -ForegroundColor Cyan
}
Write-Host "    Live log: Get-Content `"$LOG_DIR\supervisor.log`" -Tail 20 -Wait" -ForegroundColor DarkGray
Write-Host ""
'@

[System.IO.File]::WriteAllText("$BASE\proxy-change.ps1", ($proxyChangeScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\proxy-change.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\proxy-change.bat" -Encoding ASCII

$statusScript = @'
$BASE        = "C:\ProgramData\EarnAppTunnel"
$CONFIG_PATH = "$BASE\proxy.conf"
$LOG_DIR     = "$BASE\logs"
$TUN_NAME    = "EarnAppTun0"

$cfg = @{}
if (Test-Path $CONFIG_PATH) {
    Get-Content -Path $CONFIG_PATH -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $line = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($line -match '^(\w+)=(.*)$') { $cfg[$Matches[1]] = $Matches[2] }
    }
}

Write-Host ""
Write-Host ("=" * 58) -ForegroundColor Cyan
Write-Host "  EARNAPP TUNNEL STATUS" -ForegroundColor Cyan
Write-Host ("=" * 58) -ForegroundColor Cyan

foreach ($svcName in @("EarnAppTunnel", "EarnAppSDK")) {
    $s   = Get-Service $svcName -EA SilentlyContinue
    $st  = if ($s) { [string]$s.Status } else { "NOT INSTALLED" }
    $col = if ($st -eq "Running") { "Green" } else { "Red" }
    Write-Host ("  {0,-16}: {1}" -f $svcName, $st) -ForegroundColor $col
}

$t2s = Get-Process -Name "tun2socks" -EA SilentlyContinue | Select-Object -First 1
if ($t2s) {
    Write-Host ("  {0,-16}: PID {1} | {2} MB" -f "tun2socks", $t2s.Id, [Math]::Round($t2s.WorkingSet64 / 1MB, 1)) -ForegroundColor Green
} else {
    Write-Host ("  {0,-16}: Stopped" -f "tun2socks") -ForegroundColor Yellow
}

$sdk = Get-Process -Name "distributed_compute_sdk" -EA SilentlyContinue | Select-Object -First 1
if ($sdk) {
    Write-Host ("  {0,-16}: PID {1} | {2} MB" -f "SDK Process", $sdk.Id, [Math]::Round($sdk.WorkingSet64 / 1MB, 1)) -ForegroundColor Green
} else {
    Write-Host ("  {0,-16}: Stopped" -f "SDK Process") -ForegroundColor Yellow
}

$tun = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue
$tunIp = if ($tun) { (Get-NetIPAddress -InterfaceIndex $tun.ifIndex -AddressFamily IPv4 -EA SilentlyContinue | Select-Object -First 1).IPAddress } else { "" }
if ($tun -and $tun.Status -eq "Up") {
    Write-Host ("  {0,-16}: Up ({1})" -f "TUN Adapter", $(if ($tunIp) { $tunIp } else { "no IP" })) -ForegroundColor Green
} elseif ($tun) {
    Write-Host ("  {0,-16}: $($tun.Status)" -f "TUN Adapter") -ForegroundColor Yellow
} else {
    Write-Host ("  {0,-16}: DOWN" -f "TUN Adapter") -ForegroundColor Red
}

$ksRules = @(Get-NetFirewallRule -Group "EarnAppKillSwitch" -EA SilentlyContinue)
$ksLabel = if ($ksRules.Count -gt 0) { "ACTIVE Fail-Closed ($($ksRules.Count) rules)" } else { "INACTIVE" }
Write-Host ("  {0,-16}: {1}" -f "Kill-Switch", $ksLabel) -ForegroundColor $(if ($ksRules.Count -gt 0) { "Green" } else { "Yellow" })

Write-Host ""
if ($cfg["PROXY_HOST"]) {
    Write-Host ("  {0,-16}: {1}:{2}" -f "Proxy", $cfg["PROXY_HOST"], $cfg["PROXY_PORT"]) -ForegroundColor Cyan
    if ($cfg["PROXY_USER"]) { Write-Host ("  {0,-16}: {1}" -f "Auth User", $cfg["PROXY_USER"]) -ForegroundColor Cyan }
}
$directIp = if ($cfg["EXPECTED_DIRECT_IP"]) { $cfg["EXPECTED_DIRECT_IP"] } else { "unknown" }
Write-Host ("  {0,-16}: {1}" -f "Direct IP", $directIp) -ForegroundColor Yellow

$tgtIp = if (Test-Path "$BASE\target_ip.txt") { (Get-Content "$BASE\target_ip.txt" -EA SilentlyContinue | Out-String).Trim() } else { "" }
$liveIp = ""
$curlExe = "$env:SystemRoot\System32\curl.exe"
if (Test-Path $curlExe) {
    $raw = "noproxy = `"*`"" | & $curlExe -4 -fsS --connect-timeout 3 --max-time 5 -K - "https://api.ipify.org" 2>$null
    if ($LASTEXITCODE -eq 0) { $liveIp = ($raw | Out-String).Trim() }
}
if ($liveIp) {
    $masked = ($directIp -ne "unknown" -and $liveIp -ne $directIp -and $tun)
    $col = if ($masked) { "Green" } elseif ($liveIp -eq $directIp) { "Yellow" } else { "Cyan" }
    $note = if ($masked) { " (MASKED via SOCKS5)" } elseif ($liveIp -eq $directIp) { " (DIRECT - not tunneled)" } else { "" }
    Write-Host ("  {0,-16}: {1}{2}" -f "Live Egress IP", $liveIp, $note) -ForegroundColor $col
} elseif ($tgtIp) {
    Write-Host ("  {0,-16}: {1} (cached)" -f "Tunnel IP", $tgtIp) -ForegroundColor Cyan
} else {
    Write-Host ("  {0,-16}: blocked/offline (kill-switch)" -f "Live Egress IP") -ForegroundColor Yellow
}

if (Test-Path "$BASE\proxy_down.txt") {
    $downReason = (Get-Content "$BASE\proxy_down.txt" -EA SilentlyContinue | Out-String).Trim()
    Write-Host "  [!] Tunnel Alert  : $downReason" -ForegroundColor Red
}

$uuid = if (Test-Path "$BASE\uuid.txt") { (Get-Content "$BASE\uuid.txt" -EA SilentlyContinue | Out-String).Trim() } else { "unknown" }
Write-Host ""
Write-Host ("  {0,-16}: {1}" -f "UUID", $uuid) -ForegroundColor Cyan
Write-Host ("  {0,-16}: https://earnapp.com/r/{1}" -f "Register URL", $uuid) -ForegroundColor Green

if (Test-Path "$LOG_DIR\supervisor.log") {
    Write-Host ""
    Write-Host "  --- Supervisor Log (last 6) ---" -ForegroundColor DarkGray
    Get-Content "$LOG_DIR\supervisor.log" -Tail 6 -EA SilentlyContinue | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
}

Write-Host ""
Write-Host "  Commands: proxy-change | earnapp-status | earnapp-new-node | proxy-killswitch-disable" -ForegroundColor DarkGray
Write-Host ""
'@

[System.IO.File]::WriteAllText("$BASE\earnapp-status.ps1", ($statusScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\earnapp-status.ps1`"`r`npause`r`n" |
    Set-Content "C:\Windows\System32\earnapp-status.bat" -Encoding ASCII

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

Stop-Service "EarnAppSDK" -Force -EA SilentlyContinue
Stop-Service "EarnAppTunnel" -Force -EA SilentlyContinue
Get-Process -Name "tun2socks" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
route delete 0.0.0.0   mask 128.0.0.0 2>$null | Out-Null
route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null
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
        }
        Remove-Item $DNS_BACKUP_PATH -Force -EA SilentlyContinue
    } catch {}
} else {
    Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne 'EarnAppTun0' } | ForEach-Object {
        Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses -EA SilentlyContinue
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
# Generate & register a brand-new EarnApp SDK node UUID THROUGH the active SOCKS5 tunnel

$BASE        = "C:\ProgramData\EarnAppTunnel"
$CONFIG_PATH = "$BASE\proxy.conf"
$UUID_FILE   = "$BASE\uuid.txt"
$NSSM        = "$BASE\bin\nssm.exe"
$SDATA       = "$env:LOCALAPPDATA\EarnApp\data"
$TUN_NAME    = "EarnAppTun0"

$cfg = @{}
if (Test-Path $CONFIG_PATH) {
    Get-Content -Path $CONFIG_PATH -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {
        $line = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
        if ($line -match '^(\w+)=(.*)$') { $cfg[$Matches[1]] = $Matches[2] }
    }
}
$directIp = if ($cfg['EXPECTED_DIRECT_IP']) { $cfg['EXPECTED_DIRECT_IP'].Trim() } else { "" }

# Verify tunnel is active before registering new node (zero direct IP leak!)
$tun = Get-NetAdapter -Name $TUN_NAME -EA SilentlyContinue
$curlExe = "$env:SystemRoot\System32\curl.exe"
$egress = ""
if (Test-Path $curlExe) {
    $raw = "noproxy = `"*`"" | & $curlExe -4 -fsS --connect-timeout 5 --max-time 8 -K - "https://api.ipify.org" 2>$null
    if ($LASTEXITCODE -eq 0) { $egress = ($raw | Out-String).Trim() }
}

if (-not $tun -or -not $egress -or ($directIp -and $egress -eq $directIp)) {
    Write-Host "[!] Tunnel SOCKS5 belum aktif (TUN=$($tun.Status), Egress=$egress, Direct=$directIp)." -ForegroundColor Red
    Write-Host "    Registrasi dibatalkan agar tidak bocor ke IP asli! Pastikan proxy aktif (proxy-change)." -ForegroundColor Yellow
    exit 1
}

$newUuid = "sdk-node-" + [System.Guid]::NewGuid().ToString("N")
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($UUID_FILE, "$newUuid`n", $utf8NoBom)
Write-Host "[+] UUID baru dibuat: $newUuid" -ForegroundColor Green

# Register via EarnApp API through active proxy tunnel
$sha = [System.Security.Cryptography.SHA1]::Create()
$serial = (($sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($newUuid)) | ForEach-Object { $_.ToString("x2") }) -join "")
$ver = "1.764.57"
$url = "https://client.earnapp.com/install_device?uuid=$newUuid&version=$ver&arch=x64&appid=node_earnapp.com&os=windows"
$body = "{`"serial`":`"$serial`"}"

Write-Host "[*] Mendaftarkan node baru ke EarnApp API melalui proxy ($egress)..." -ForegroundColor Yellow
try {
    $resp = Invoke-WebRequest -Uri $url -Method POST -Body $body `
        -ContentType "application/json" -Headers @{ "User-Agent" = "axios/0.32.0" } `
        -UseBasicParsing -TimeoutSec 20
    Write-Host "[+] Registrasi API berhasil (HTTP $($resp.StatusCode))" -ForegroundColor Green
} catch {
    Write-Host "[!] Info registrasi API: $($_.Exception.Message)" -ForegroundColor Yellow
}

if (Test-Path $NSSM) {
    Stop-Service "EarnAppSDK" -Force -EA SilentlyContinue
    & $NSSM set EarnAppSDK AppParameters "--uuid $newUuid --data-dir `"$SDATA`"" | Out-Null
    Start-Service "EarnAppSDK" -EA SilentlyContinue
    Write-Host "[+] Service EarnAppSDK diperbarui & dijalankan dengan UUID baru." -ForegroundColor Green
}

Write-Host ""
Write-Host "  UUID Baru : $newUuid" -ForegroundColor Cyan
Write-Host "  Proxy IP  : $egress" -ForegroundColor Green
Write-Host "  Link URL  : https://earnapp.com/r/$newUuid" -ForegroundColor Green
Write-Host ""
'@

[System.IO.File]::WriteAllText("$BASE\earnapp-new-node.ps1", ($newNodeScript -replace "`r`n", "`n"), $utf8NoBom)
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$BASE\earnapp-new-node.ps1`" %*`r`n" |
    Set-Content "C:\Windows\System32\earnapp-new-node.bat" -Encoding ASCII

OK "Commands global terdaftar: proxy-change | earnapp-status | earnapp-new-node | proxy-killswitch-disable"

# ------------------------------------------------------------------------------
# STEP 6 - Install & jalankan EarnAppTunnel service (sebelum registrasi & SDK)
# ------------------------------------------------------------------------------
LOG "Membersihkan services lama..."
foreach ($s in @("EarnAppTunnel", "EarnAppTun2Socks", "EarnAppSDK", "EarnAppSupervisor")) {
    Stop-Service $s -Force -EA SilentlyContinue
    & $NSSM remove $s confirm 2>$null | Out-Null
    sc.exe delete $s 2>$null | Out-Null
}
Start-Sleep -Seconds 2

LOG "Menginstall EarnAppTunnel service (proxy supervisor + kill-switch)..."
& $NSSM install EarnAppTunnel "$PS_EXE"
& $NSSM set EarnAppTunnel Application     "$PS_EXE"
& $NSSM set EarnAppTunnel AppParameters   "-NoProfile -ExecutionPolicy Bypass -File `"$BASE\proxy-supervisor.ps1`""
& $NSSM set EarnAppTunnel DisplayName     "EarnApp Tunnel Supervisor"
& $NSSM set EarnAppTunnel Description     "Full SOCKS5 TUN tunnel dengan auto-reconnect & fail-closed kill switch"
& $NSSM set EarnAppTunnel Start           SERVICE_AUTO_START
& $NSSM set EarnAppTunnel AppDirectory    "$BASE"
& $NSSM set EarnAppTunnel AppStdout       "$LOGS\supervisor.log"
& $NSSM set EarnAppTunnel AppStderr       "$LOGS\supervisor_err.log"
& $NSSM set EarnAppTunnel AppRotateFiles  1
& $NSSM set EarnAppTunnel AppRotateBytes  10485760
& $NSSM set EarnAppTunnel AppExit         Default Restart
& $NSSM set EarnAppTunnel AppRestartDelay 5000
OK "EarnAppTunnel service installed."

LOG "Menjalankan EarnAppTunnel..."
& $NSSM start EarnAppTunnel

# ------------------------------------------------------------------------------
# STEP 7 - Tunggu tunnel aktif & terverifikasi (ZERO LEAK sebelum registrasi SDK)
# ------------------------------------------------------------------------------
LOG "Menunggu tunnel SOCKS5 aktif & terverifikasi (polling maks 120 detik)..."
$TUNNEL_READY = $false
$TEST_IP      = ""
$deadline     = (Get-Date).AddSeconds(120)
$startAt      = Get-Date

while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2
    $elapsed = [int]((Get-Date) - $startAt).TotalSeconds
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
    LOG "Installer terus menunggu tunnel aktif agar pendaftaran SDK node tidak bocor ke IP asli (Ctrl+C untuk keluar)..."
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

# ------------------------------------------------------------------------------
# STEP 8 - Buat UUID & Daftarkan SDK Node Baru ke EarnApp API (VIA PROXY!)
# ------------------------------------------------------------------------------
if ((Test-Path $UUID_F) -and -not $NewNode) {
    $UUID = (Get-Content $UUID_F -EA SilentlyContinue | Out-String).Trim()
    OK "UUID existing: $UUID (pakai perintah 'earnapp-new-node' jika ingin buat node baru)"
} else {
    $UUID = "sdk-node-" + [System.Guid]::NewGuid().ToString("N")
    [System.IO.File]::WriteAllText($UUID_F, "$UUID`n", $utf8NoBom)
    OK "UUID node baru dibuat: $UUID"
}

LOG "Mendaftarkan perangkat SDK node ke EarnApp API melalui proxy ($TEST_IP)..."
try {
    $sha = [System.Security.Cryptography.SHA1]::Create()
    $serial = (($sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($UUID)) | ForEach-Object { $_.ToString("x2") }) -join "")
    $regUrl = "https://client.earnapp.com/install_device?uuid=$UUID&version=$WIN_VER&arch=x64&appid=node_earnapp.com&os=windows"
    $regBody = "{`"serial`":`"$serial`"}"
    $regResp = Invoke-WebRequest -Uri $regUrl -Method POST -Body $regBody `
        -ContentType "application/json" -Headers @{ "User-Agent" = "axios/0.32.0" } `
        -UseBasicParsing -TimeoutSec 25 -ErrorAction Stop
    OK "Registrasi EarnApp API berhasil (HTTP $($regResp.StatusCode))."
} catch {
    WARN "Registrasi API notice (mungkin sudah terdaftar): $($_.Exception.Message)"
}

# ------------------------------------------------------------------------------
# STEP 9 - Install & Start EarnAppSDK Service
# ------------------------------------------------------------------------------
LOG "Menginstall EarnAppSDK service..."
& $NSSM install EarnAppSDK "$SDK"
& $NSSM set EarnAppSDK Application          "$SDK"
& $NSSM set EarnAppSDK AppParameters        "--uuid $UUID --data-dir `"$SDATA`""
& $NSSM set EarnAppSDK DisplayName          "EarnApp SDK"
& $NSSM set EarnAppSDK Description          "EarnApp distributed compute SDK (tunneled via SOCKS5)"
& $NSSM set EarnAppSDK Start                SERVICE_AUTO_START
& $NSSM set EarnAppSDK AppDirectory         "$SDATA"
& $NSSM set EarnAppSDK AppStdout            "$LOGS\sdk.log"
& $NSSM set EarnAppSDK AppStderr            "$LOGS\sdk_err.log"
& $NSSM set EarnAppSDK AppRotateFiles       1
& $NSSM set EarnAppSDK AppRotateBytes       10485760
& $NSSM set EarnAppSDK AppExit              Default Restart
& $NSSM set EarnAppSDK AppRestartDelay      10000
& $NSSM set EarnAppSDK AppEnvironmentExtra  "DCMP_GPU_BOOTSTRAP=0"
OK "EarnAppSDK service installed."

LOG "Menjalankan EarnAppSDK melalui tunnel SOCKS5..."
& $NSSM start EarnAppSDK
Start-Sleep -Seconds 5

# ------------------------------------------------------------------------------
# STEP 10 - Ringkasan Akhir
# ------------------------------------------------------------------------------
Write-Host ""
HR
Write-Host "             INSTALASI SELESAI" -ForegroundColor Green
HR
Write-Host ""
Write-Host "  UUID        : $UUID" -ForegroundColor Green
Write-Host "  Link URL    : https://earnapp.com/r/$UUID" -ForegroundColor Green
Write-Host "  Proxy IP    : $TEST_IP" -ForegroundColor Green
Write-Host "  Direct IP   : $ORIGINAL_IP" -ForegroundColor Yellow
Write-Host "  Kill-Switch : $(if ($ENABLE_KS -eq '1') { 'AKTIF (Fail-Closed IPv4+IPv6)' } else { 'NONAKTIF' })" -ForegroundColor Cyan
Write-Host ""
Get-Service "EarnAppTunnel", "EarnAppSDK" -EA SilentlyContinue |
    Select-Object Name, Status | Format-Table -AutoSize
HR
Write-Host "  Perintah CMD / PowerShell (Run as Administrator):" -ForegroundColor Cyan
Write-Host "    proxy-change               -- ganti proxy SOCKS5 kapan saja" -ForegroundColor White
Write-Host "    earnapp-status             -- cek status tunnel, IP, & SDK" -ForegroundColor White
Write-Host "    earnapp-new-node           -- buat & daftar UUID node baru" -ForegroundColor White
Write-Host "    proxy-killswitch-disable   -- darurat: matikan kill-switch" -ForegroundColor Yellow
Write-Host "    Get-Content $LOGS\supervisor.log -Tail 30 -Wait" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  Buka URL ini di browser untuk menghubungkan akun EarnApp:" -ForegroundColor Green
Write-Host "  https://earnapp.com/r/$UUID" -ForegroundColor Cyan
Write-Host ""
HR
