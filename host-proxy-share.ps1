# REA-EarnApp Host Local Proxy Share Helper (v5.5)
# Membantu membuka akses port proxy desktop di PC Host (LokiProxy Desktop, 922S5, PIA S5, dll.)
# untuk VM VMware secara AMAN (hanya subnet LAN/VMware RFC1918, tidak pernah terekspos ke internet).
param(
    [switch]$StatusOnly
)

$ErrorActionPreference = "Continue"
$ProgressPreference    = "SilentlyContinue"
$APP_VER               = "v5.5"
$FW_RULE_TCP           = "REA-EarnApp-HostProxy-LAN-TCP"
$FW_RULE_UDP           = "REA-EarnApp-HostProxy-LAN-UDP"
$FW_GROUP              = "REAEarnAppHostProxy"
$PRIVATE_SCOPES        = @("LocalSubnet", "192.168.0.0/16", "10.0.0.0/8", "172.16.0.0/12")

try { $Host.UI.RawUI.WindowTitle = "REA-EarnApp Host Local Proxy Share Helper ($APP_VER)" } catch {}

function Test-IsAdmin {
    try {
        return ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { return $false }
}

function Test-ValidIpv4([string]$ip) {
    if (-not $ip -or $ip -notmatch '^\d{1,3}(\.\d{1,3}){3}$') { return $false }
    $parsedIp = $null
    if (-not [System.Net.IPAddress]::TryParse($ip, [ref]$parsedIp)) { return $false }
    return ($parsedIp.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork)
}

function Get-HostAdapterSummary {
    $vmnet = @()
    $lan   = @()
    try {
        $ips = @(Get-NetIPAddress -AddressFamily IPv4 -EA SilentlyContinue | Where-Object {
            $_.IPAddress -notmatch '^127\.' -and
            $_.IPAddress -notmatch '^169\.254\.' -and
            $_.InterfaceAlias -ne 'EarnAppTun0'
        })
        foreach ($ip in $ips) {
            $adp = Get-NetAdapter -InterfaceIndex ([int]$ip.InterfaceIndex) -EA SilentlyContinue
            if (-not $adp -or $adp.Status -ne 'Up') { continue }
            $entry = [pscustomobject]@{
                Name         = $adp.Name
                Description  = $adp.InterfaceDescription
                IP           = $ip.IPAddress
                PrefixLength = [int]$ip.PrefixLength
            }
            if ($adp.Name -match 'VMnet' -or $adp.InterfaceDescription -match 'VMware') {
                $vmnet += $entry
            } else {
                $lan += $entry
            }
        }
    } catch {}
    return @{ Vmnet = $vmnet; Lan = $lan }
}

function Get-CandidateProxyListeners {
    $skipProcs = @("System", "Idle", "svchost", "lsass", "services", "wininit", "spoolsv", "MsMpEng", "SearchIndexer", "vmware-hostd", "vmware-authd", "vmnat", "vmnetdhcp", "sqlservr", "SystemSettings")
    $dedup = [ordered]@{}
    try {
        $procMap = @{}
        Get-Process -EA SilentlyContinue | ForEach-Object { $procMap[[int]$_.Id] = $_.ProcessName }
        $conns = @(Get-NetTCPConnection -State Listen -EA SilentlyContinue | Where-Object {
            $_.LocalPort -ge 1080 -and $_.LocalPort -le 65535 -and $_.LocalAddress -notmatch '^fe80:'
        } | Sort-Object LocalPort, LocalAddress)
        foreach ($c in $conns) {
            $pidNum = [int]$c.OwningProcess
            if ($pidNum -le 4) { continue }
            $pName = if ($procMap.ContainsKey($pidNum)) { $procMap[$pidNum] } else { "PID-$pidNum" }
            if ($skipProcs -contains $pName) { continue }

            $addrRaw = [string]$c.LocalAddress
            $isLoop  = ($addrRaw -match '^127\.' -or $addrRaw -eq '::1')
            $dispAddr = if ($addrRaw -eq '::') { "0.0.0.0/[::]" } elseif ($addrRaw -eq '::1') { "[::1]" } else { $addrRaw }
            $vmReady = (-not $isLoop)
            $key = "$pidNum|$($c.LocalPort)"

            if (-not $dedup.Contains($key)) {
                $dedup[$key] = [pscustomobject]@{
                    Address = $dispAddr
                    Port    = [int]$c.LocalPort
                    Process = $pName
                    PID     = $pidNum
                    VmReady = $vmReady
                }
            } else {
                $existing = $dedup[$key]
                if ($vmReady -and (-not $existing.VmReady)) {
                    $existing.Address = $dispAddr
                    $existing.VmReady = $true
                } elseif ($addrRaw -eq '0.0.0.0' -and $existing.Address -eq '0.0.0.0/[::]') {
                    $existing.Address = '0.0.0.0'
                }
            }
        }
    } catch {}
    return @($dedup.Values)
}

function Get-PortProxyV4Rules {
    $rules = @()
    try {
        $raw = & netsh interface portproxy show v4tov4 2>$null
        foreach ($ln in @($raw)) {
            if ($ln -match '^\s*(\S+)\s+(\d+)\s+(\S+)\s+(\d+)\s*$') {
                $rules += [pscustomobject]@{
                    ListenAddr  = $Matches[1]
                    ListenPort  = [int]$Matches[2]
                    ConnectAddr = $Matches[3]
                    ConnectPort = [int]$Matches[4]
                }
            }
        }
    } catch {}
    return $rules
}

function Expand-PortSpec([string]$spec, [int]$maxPorts = 100) {
    $s = if ($spec) { ($spec -replace '\s+', '').Trim() } else { "" }
    if (-not $s) { return @{ Ok = $false; Ports = @(); Normalized = ""; Error = "Port tidak boleh kosong." } }
    $tokens = @($s -split ',' | Where-Object { $_ })
    $ports  = New-Object 'System.Collections.Generic.List[int]'
    $norm   = @()
    foreach ($tk in $tokens) {
        if ($tk -match '^(\d+)$') {
            $p = [int]$Matches[1]
            if ($p -lt 1 -or $p -gt 65535) { return @{ Ok = $false; Ports = @(); Normalized = ""; Error = "Port di luar jangkauan (1-65535): $tk" } }
            $ports.Add($p)
            $norm += "$p"
        } elseif ($tk -match '^(\d+)-(\d+)$') {
            $a = [int]$Matches[1]; $b = [int]$Matches[2]
            if ($a -lt 1 -or $b -gt 65535 -or $a -gt $b) { return @{ Ok = $false; Ports = @(); Normalized = ""; Error = "Rentang port tidak valid: $tk" } }
            $norm += "${a}-${b}"
            if (($b - $a + 1) -le $maxPorts) {
                for ($x = $a; $x -le $b; $x++) { $ports.Add($x) }
            } else {
                # Valid untuk Firewall range, tapi terlalu besar untuk portproxy loop
                $ports.Add(-1)
            }
        } else {
            return @{ Ok = $false; Ports = @(); Normalized = ""; Error = "Format port tidak valid: $tk (contoh: 60001 atau 60000-60100)" }
        }
    }
    return @{ Ok = $true; Ports = @($ports | Select-Object -Unique); Normalized = ($norm -join ","); RawTokens = $norm; Error = "" }
}

function Show-HostProxyStatus {
    $isAdm = Test-IsAdmin
    $net   = Get-HostAdapterSummary
    $fwTcp = Get-NetFirewallRule -DisplayName $FW_RULE_TCP -EA SilentlyContinue | Select-Object -First 1
    $ppRul = @(Get-PortProxyV4Rules)
    $listn = @(Get-CandidateProxyListeners)

    Write-Host ""
    Write-Host "======================================================================" -ForegroundColor Cyan
    Write-Host "  REA-EARNAPP HOST LOCAL PROXY SHARE HELPER ($APP_VER)" -ForegroundColor Cyan
    Write-Host "  Buka Proxy Desktop PC Host (LokiProxy/922S5/PIA) ke VMware Secara Aman" -ForegroundColor DarkGray
    Write-Host "======================================================================" -ForegroundColor Cyan
    Write-Host ("  Hak Akses : {0}" -f $(if ($isAdm) { "Administrator (Siap ubah Firewall & PortProxy)" } else { "User Biasa (Mode Baca Saja -- Run as Admin untuk ubah rule)" })) -ForegroundColor $(if ($isAdm) { "Green" } else { "Yellow" })
    Write-Host ""

    Write-Host "  [1] IP PC Host untuk Dimasukkan ke VM (BUKAN 127.0.0.1!):" -ForegroundColor Cyan
    $recIp = ""
    if ($net.Vmnet.Count -gt 0) {
        foreach ($v in $net.Vmnet) {
            $tag = if ($v.Name -match 'VMnet8') { "  <-- REKOMENDASI UTAMA (NAT, IP tetap stabil)" } else { "  (VMware Host Adapter)" }
            if (-not $recIp -and $v.Name -match 'VMnet8') { $recIp = $v.IP }
            Write-Host ("      - {0,-31} : {1}/{2}{3}" -f $v.Name, $v.IP, $v.PrefixLength, $tag) -ForegroundColor Green
        }
    } else {
        Write-Host "      - (Adapter VMware VMnet8 belum terdeteksi aktif)" -ForegroundColor DarkGray
    }
    if ($net.Lan.Count -gt 0) {
        foreach ($l in $net.Lan) {
            if (-not $recIp) { $recIp = $l.IP }
            Write-Host ("      - {0,-31} : {1}/{2}  (LAN / Wi-Fi PC Host)" -f $l.Name, $l.IP, $l.PrefixLength) -ForegroundColor White
        }
    }
    if ($recIp) {
        Write-Host ""
        Write-Host "      Contoh isi proxy di VM:" -ForegroundColor DarkCyan
        Write-Host "        VM1 = ${recIp}:60001   |   VM2 = ${recIp}:60002   (tanpa user/pass!)" -ForegroundColor White
    }

    Write-Host ""
    Write-Host "  [2] Status Firewall PC Host (Rule Khusus LAN/VMware):" -ForegroundColor Cyan
    if ($fwTcp) {
        $pf = $fwTcp | Get-NetFirewallPortFilter -EA SilentlyContinue | Select-Object -First 1
        $portsTxt = if ($pf) { ($pf.LocalPort -join ",") } else { "-" }
        Write-Host ("      - AKTIF : {0} | Port: {1} | Scope: LAN & VMware SAJA" -f $FW_RULE_TCP, $portsTxt) -ForegroundColor Green
    } else {
        Write-Host "      - BELUM ADA rule $FW_RULE_TCP (pilih menu [1] untuk membuka port ke VM)" -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "  [3] Status Bridge PortProxy (127.0.0.1 -> IP Host):" -ForegroundColor Cyan
    if ($ppRul.Count -gt 0) {
        $showCnt = [Math]::Min($ppRul.Count, 12)
        for ($i = 0; $i -lt $showCnt; $i++) {
            $r = $ppRul[$i]
            Write-Host ("      - {0}:{1}  -->  {2}:{3}" -f $r.ListenAddr, $r.ListenPort, $r.ConnectAddr, $r.ConnectPort) -ForegroundColor Green
        }
        if ($ppRul.Count -gt $showCnt) {
            Write-Host ("      ... dan {0} rule lainnya." -f ($ppRul.Count - $showCnt)) -ForegroundColor DarkGray
        }
    } else {
        Write-Host "      - Tidak ada rule portproxy aktif (tidak perlu jika app proxy sudah listen di 0.0.0.0)." -ForegroundColor DarkGray
    }

    Write-Host ""
    Write-Host "  [4] Port TCP Listening Non-Sistem di PC Host (port >= 1080, IPv4 & Dual-Stack, maks 15):" -ForegroundColor Cyan
    if ($listn.Count -gt 0) {
        $maxShow = [Math]::Min($listn.Count, 15)
        for ($i = 0; $i -lt $maxShow; $i++) {
            $it = $listn[$i]
            $stTxt = if ($it.VmReady) { "[SIAP VM]" } else { "[LOOPBACK SAJA - butuh menu [2] / ubah app ke 0.0.0.0]" }
            $stCol = if ($it.VmReady) { "Green" } else { "Yellow" }
            Write-Host ("      - {0,-15}:{1,-5}  ({2,-18})  {3}" -f $it.Address, $it.Port, $it.Process, $stTxt) -ForegroundColor $stCol
        }
        if ($listn.Count -gt $maxShow) {
            Write-Host ("      ... total {0} port listening terdeteksi." -f $listn.Count) -ForegroundColor DarkGray
        }
    } else {
        Write-Host "      - Belum ada app proxy desktop listening terdeteksi (buka LokiProxy Desktop / app proxy dulu)." -ForegroundColor DarkGray
    }
    Write-Host "======================================================================" -ForegroundColor Cyan
    return $recIp
}

function Apply-HostFirewallRule([string[]]$portTokens) {
    Remove-NetFirewallRule -DisplayName $FW_RULE_TCP -EA SilentlyContinue | Out-Null
    Remove-NetFirewallRule -DisplayName $FW_RULE_UDP -EA SilentlyContinue | Out-Null
    New-NetFirewallRule -DisplayName $FW_RULE_TCP -Group $FW_GROUP `
        -Direction Inbound -Action Allow -Protocol TCP -LocalPort $portTokens `
        -RemoteAddress $PRIVATE_SCOPES -Profile Domain,Private,Public -ErrorAction Stop | Out-Null
    New-NetFirewallRule -DisplayName $FW_RULE_UDP -Group $FW_GROUP `
        -Direction Inbound -Action Allow -Protocol UDP -LocalPort $portTokens `
        -RemoteAddress $PRIVATE_SCOPES -Profile Domain,Private,Public -ErrorAction Stop | Out-Null
}

if ($StatusOnly) {
    Show-HostProxyStatus | Out-Null
    exit 0
}

while ($true) {
    $recIp = Show-HostProxyStatus
    Write-Host ""
    Write-Host "  MENU:" -ForegroundColor Cyan
    Write-Host "    [1] Buka Firewall PC Host untuk Port Proxy (LAN/VMware SAJA -- default 60000-60100)" -ForegroundColor Green
    Write-Host "    [2] Buat Bridge PortProxy (untuk app proxy yang terkunci di 127.0.0.1 saja)" -ForegroundColor Yellow
    Write-Host "    [3] Refresh Status & Scan Port Listening" -ForegroundColor White
    Write-Host "    [4] Hapus Rule Firewall & PortProxy Bridge (Bersihkan Semuanya)" -ForegroundColor Red
    Write-Host "    [Q] Keluar" -ForegroundColor DarkGray
    Write-Host ""
    $ch = (Read-Host "  Pilih menu [1-4 / Q]").Trim().ToUpper()

    if ($ch -eq "Q" -or -not $ch) {
        Write-Host "  Keluar dari Host Proxy Share Helper." -ForegroundColor Cyan
        break
    } elseif ($ch -eq "3") {
        continue
    } elseif ($ch -eq "1") {
        if (-not (Test-IsAdmin)) {
            Write-Host "  [!] Butuh Administrator! Klik kanan HOST-PROXY-SHARE.bat -> Run as Administrator." -ForegroundColor Red
            Start-Sleep -Seconds 2
            continue
        }
        $pIn = (Read-Host "  Masukkan port atau rentang port [Enter = 60000-60100]").Trim()
        if (-not $pIn) { $pIn = "60000-60100" }
        $parsed = Expand-PortSpec $pIn 10000
        if (-not $parsed.Ok) {
            Write-Host "  [ERROR] $($parsed.Error)" -ForegroundColor Red
            Start-Sleep -Seconds 2
            continue
        }
        try {
            Apply-HostFirewallRule $parsed.RawTokens
            Write-Host "  [+] SUKSES! Firewall PC Host terbuka untuk port $($parsed.Normalized) (TCP+UDP, KHUSUS LAN/VMware)." -ForegroundColor Green
            Write-Host "      Trafik dari internet publik tetap 100% diblokir." -ForegroundColor DarkGray
        } catch {
            Write-Host "  [ERROR] Gagal membuat rule Firewall: $_" -ForegroundColor Red
        }
        Start-Sleep -Seconds 2
    } elseif ($ch -eq "2") {
        if (-not (Test-IsAdmin)) {
            Write-Host "  [!] Butuh Administrator! Klik kanan HOST-PROXY-SHARE.bat -> Run as Administrator." -ForegroundColor Red
            Start-Sleep -Seconds 2
            continue
        }
        $defAddr = if ($recIp) { $recIp } else { "0.0.0.0" }
        $lAddr = (Read-Host "  IP Listen di PC Host [Enter = $defAddr]").Trim()
        if (-not $lAddr) { $lAddr = $defAddr }
        if ($lAddr -ne "0.0.0.0" -and (-not (Test-ValidIpv4 $lAddr))) {
            Write-Host "  [ERROR] IPv4 Listen tidak valid: $lAddr" -ForegroundColor Red
            Start-Sleep -Seconds 2
            continue
        }
        $pIn = (Read-Host "  Port atau rentang (maks 100 port, contoh: 60001 atau 60001-60010)").Trim()
        $parsed = Expand-PortSpec $pIn 100
        if (-not $parsed.Ok -or ($parsed.Ports -contains -1)) {
            Write-Host "  [ERROR] $(if ($parsed.Error) { $parsed.Error } else { 'Rentang portproxy maksimal 100 port per batch agar cepat.' })" -ForegroundColor Red
            Start-Sleep -Seconds 2
            continue
        }
        # Pastikan layanan IP Helper (iphlpsvc) berjalan (wajib untuk netsh portproxy!)
        $iph = Get-Service "iphlpsvc" -EA SilentlyContinue
        if ($iph) {
            if ($iph.StartType -eq "Disabled") { Set-Service "iphlpsvc" -StartupType Automatic -EA SilentlyContinue }
            if ($iph.Status -ne "Running") { Start-Service "iphlpsvc" -EA SilentlyContinue }
        }
        $okCnt = 0
        foreach ($pt in $parsed.Ports) {
            & netsh interface portproxy delete v4tov4 listenaddress=$lAddr listenport=$pt 2>$null | Out-Null
            & netsh interface portproxy add v4tov4 listenaddress=$lAddr listenport=$pt connectaddress=127.0.0.1 connectport=$pt 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { $okCnt++ }
        }
        Write-Host "  [+] $okCnt port bridge aktif: ${lAddr}:$($parsed.Normalized) --> 127.0.0.1:$($parsed.Normalized)" -ForegroundColor Green
        $openFw = (Read-Host "  Sekalian buka Firewall PC Host (khusus LAN/VMware) untuk port $($parsed.Normalized)? [Y/n]").Trim()
        if ($openFw -notmatch '^[Nn]') {
            try {
                Apply-HostFirewallRule $parsed.RawTokens
                Write-Host "  [+] Rule Firewall LAN/VMware diperbarui untuk port $($parsed.Normalized)." -ForegroundColor Green
            } catch {
                Write-Host "  [WARN] Gagal update Firewall: $_" -ForegroundColor Yellow
            }
        }
        Start-Sleep -Seconds 2
    } elseif ($ch -eq "4") {
        if (-not (Test-IsAdmin)) {
            Write-Host "  [!] Butuh Administrator! Klik kanan HOST-PROXY-SHARE.bat -> Run as Administrator." -ForegroundColor Red
            Start-Sleep -Seconds 2
            continue
        }
        $cf = (Read-Host "  Hapus rule Firewall $FW_GROUP & semua portproxy menuju 127.0.0.1? (y/N)").Trim()
        if ($cf -match '^[Yy]$') {
            Remove-NetFirewallRule -Group $FW_GROUP -EA SilentlyContinue | Out-Null
            Remove-NetFirewallRule -DisplayName $FW_RULE_TCP -EA SilentlyContinue | Out-Null
            Remove-NetFirewallRule -DisplayName $FW_RULE_UDP -EA SilentlyContinue | Out-Null
            $delCnt = 0
            foreach ($r in (Get-PortProxyV4Rules)) {
                if ($r.ConnectAddr -eq "127.0.0.1") {
                    & netsh interface portproxy delete v4tov4 listenaddress=$($r.ListenAddr) listenport=$($r.ListenPort) 2>$null | Out-Null
                    $delCnt++
                }
            }
            Write-Host "  [+] Dibersihkan: Rule Firewall dihapus & $delCnt portproxy bridge dihapus." -ForegroundColor Green
            Start-Sleep -Seconds 2
        }
    }
}
