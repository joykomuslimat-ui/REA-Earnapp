#!/usr/bin/env python3
r"""
Generate C:\ProgramData\EarnAppTunnel\proxy-supervisor.ps1 cleanly (UTF-8 no BOM, LF).
Windows equivalent of start-proxy.sh (gf1_decoded.sh) with full fail-closed kill-switch.
"""
import os
import subprocess
import sys

OUT = r"C:\ProgramData\EarnAppTunnel\proxy-supervisor.ps1"

SUPERVISOR_SCRIPT = r"""# EarnApp Proxy Supervisor for Windows
# Equivalent: start-proxy.sh (Linux gf1_decoded.sh)
# Full SOCKS5 TUN tunnel + fail-closed Windows Firewall kill-switch + auto-reconnect.

$ErrorActionPreference = "Continue"

$BASE_DIR        = "C:\ProgramData\EarnAppTunnel"
$CONFIG_PATH     = "$BASE_DIR\proxy.conf"
$RELOAD_FLAG     = "$BASE_DIR\.reload"
$ALT_RELOAD_FLAG = "$BASE_DIR\reload.flag"
$T2S_EXE         = "$BASE_DIR\bin\tun2socks.exe"
$SDK_EXE         = "$BASE_DIR\distributed_compute_sdk.exe"
$LOG_DIR         = "$BASE_DIR\logs"
$SUPERVISOR_LOG  = "$LOG_DIR\supervisor.log"
$T2S_STDOUT_LOG  = "$LOG_DIR\tun2socks.log"
$T2S_STDERR_LOG  = "$LOG_DIR\tun2socks_err.log"
$DNS_BACKUP_PATH = "$BASE_DIR\dns_backup.json"
$TARGET_IP_FILE  = "$BASE_DIR\target_ip.txt"
$DOWN_FLAG_FILE  = "$BASE_DIR\proxy_down.txt"
$PEER_ALERT_FILE = "$BASE_DIR\peer_alert.txt"
$BLOCK_STATE_FILE = "$BASE_DIR\ip_block_state.txt"
$LINK_CACHE_FILE  = "$BASE_DIR\last_linked.txt"
$TELEMETRY_FILE   = "$BASE_DIR\telemetry.json"
$EGRESS_META_FILE = "$BASE_DIR\egress_meta.json"

$TUN_NAME        = "EarnAppTun0"
$TUN_IP          = "198.18.0.1"
$TUN_MASK        = "255.254.0.0"
$FW_GROUP        = "EarnAppKillSwitch"
$RETRY_DELAY     = 5
$CHECK_INTERVAL  = 10
$STABLE_INTERVAL = 25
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

function Test-Proxy([string]$ip, [string]$port, [string]$u, [string]$pw) {
    if (-not (Test-TcpPort $ip ([int]$port) 4000)) {
        $script:LAST_TEST_ERR = "TCP unreachable (${ip}:${port})"
        return $null
    }

    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe)) { $curlExe = "curl.exe" }

    $proxyCfgUrl = Make-ProxyUrl $ip $port $u $pw "socks5h"
    foreach ($ep in @("https://api.ipify.org", "https://icanhazip.com", "https://checkip.amazonaws.com")) {
        if (Test-ReloadPending) {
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

function Test-PeerJsReachable([string]$proxyIp, [string]$proxyPort, [string]$u, [string]$pw) {
    $res = @{ Ok = $false; Rc = -1; BlockUrl = ""; ProbeIp = "" }
    $curlExe = "$env:SystemRoot\System32\curl.exe"
    if (-not (Test-Path $curlExe) -or -not $proxyIp -or -not $proxyPort) { return $res }
    $pxIpUrl  = Make-ProxyUrl $proxyIp $proxyPort $u $pw "socks5"
    $pxDomUrl = Make-ProxyUrl $proxyIp $proxyPort $u $pw "socks5h"
    $peerIps  = @("3.33.193.183", "15.197.193.114", "3.93.139.27")
    $tlsResetHits = 0
    foreach ($pip in $peerIps) {
        "proxy = `"$pxIpUrl`"`nnoproxy = `"`"`nconnect-timeout = 8`nmax-time = 14" | & $curlExe -4 -fsI --resolve "p.l-conn.net:443:$pip" -K - "https://p.l-conn.net" 2>$null | Out-Null
        $res.Rc = $LASTEXITCODE
        $res.ProbeIp = $pip
        if ($res.Rc -eq 0) {
            $res.Ok = $true
            return $res
        }
        if ($res.Rc -eq 35) {
            $tlsResetHits++
            if ($tlsResetHits -ge 2) { break }
        }
    }
    $httpOut = ("proxy = `"$pxDomUrl`"`nnoproxy = `"`"`nconnect-timeout = 6`nmax-time = 10" | & $curlExe -4 -si -H "Host: p.l-conn.net" -K - "http://1.1.1.1" 2>$null | Out-String)
    if ($httpOut -match '(?im)^Location:\s*(https?://\S+)') {
        $loc = $Matches[1].Trim()
        if ($loc -match 'cujo\.io|charter|spectrum|xfinity|comcast|cox\.|telus|rogers|shaw\.ca|videotron|sky\.com|vodafone|bt\.com|ee\.co\.uk|t-mobile|f-secure|plume|bitdefender|mcafee|netgear|armor|opendns|umbrella|cleanbrowsing|adguard|nextdns|fortiguard|block\.|warn\.html|blocked') {
            $res.BlockUrl = $loc
        }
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
        }
    } catch {}
    if (Test-Path "$BASE_DIR\uuid.txt") {
        $u = (Get-Content "$BASE_DIR\uuid.txt" -Raw -EA SilentlyContinue | Out-String).Trim()
        if ($u -match '^sdk-(win|node)-[0-9a-fA-F]{32}$') { return $u.ToLower() }
    }
    return ""
}

function Update-EgressMetaCache([string]$curIp) {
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

function Publish-GuestInfoTelemetry([string]$curIp, [string]$curBlkState, [string]$jscidVal, [int]$nuTcp, [string]$proxyLabel, [bool]$fetchStats) {
    try {
        $vmtd = @(
            "C:\Program Files\VMware\VMware Tools\vmtoolsd.exe",
            "C:\Program Files (x86)\VMware\VMware Tools\vmtoolsd.exe"
        ) | Where-Object { Test-Path $_ } | Select-Object -First 1

        $curUuid = Find-LocalUuid
        $meta    = Update-EgressMetaCache $curIp
        $bwSvcNow = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
        $bwStateStr = if ($bwSvcNow) { [string]$bwSvcNow.Status } else { "NotInstalled" }
        $osInf = Get-CimInstance Win32_OperatingSystem -EA SilentlyContinue
        $ramFreeMb  = if ($osInf) { [int][Math]::Round($osInf.FreePhysicalMemory / 1024, 0) } else { 0 }
        $ramTotalMb = if ($osInf) { [int][Math]::Round($osInf.TotalVisibleMemorySize / 1024, 0) } else { 0 }
        $cDrv = Get-PSDrive C -EA SilentlyContinue
        $diskFreeGb = if ($cDrv) { [Math]::Round($cDrv.Free / 1GB, 2) } else { 0 }
        $peerAlertStr = if (Test-Path $PEER_ALERT_FILE) { (Get-Content $PEER_ALERT_FILE -Raw -EA SilentlyContinue | Out-String).Trim() } else { "" }

        $linkedStr = "UNKNOWN"
        $cachedLkVal = ""
        if ($curUuid -and (Test-Path $LINK_CACHE_FILE)) {
            $cachedRaw = (Get-Content $LINK_CACHE_FILE -Raw -EA SilentlyContinue | Out-String).Trim()
            if ($cachedRaw -like "$curUuid|*") {
                $cachedLkVal = $cachedRaw.Substring($curUuid.Length + 1)
                $linkedStr = $cachedLkVal
            }
        }
        $earnedVal = $null
        $bwMbVal   = $null
        $rateVal   = $null

        $curlExe = "$env:SystemRoot\System32\curl.exe"
        if ($curUuid -and $fetchStats -and (Test-Path $curlExe)) {
            $archTag = if ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
            $qs = "uuid=$curUuid&appid=win_earnapp.com&version=1.764.57&arch=$archTag"
            $baseCfg = "noproxy = `"*`"`nuser-agent = `"earnapp/1.764.57`"`nconnect-timeout = 5`nmax-time = 8"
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
            v            = "5.1"
            ts           = [int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
            arch         = $(if ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" })
            proxy        = $proxyLabel
            egress_ip    = $curIp
            isp          = $meta.isp
            asn          = $meta.asn
            country      = $meta.country
            ip_status    = $curBlkState
            jscid_ready  = [bool]($jscidVal -ne "")
            peer_alert   = $peerAlertStr
            tcp_est      = $nuTcp
            tunnel       = "Running"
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
        Trim-LogFile "$LOG_DIR\supervisor_stdout.log"
        Trim-LogFile $T2S_STDOUT_LOG
        Trim-LogFile $T2S_STDERR_LOG

        if (Test-ReloadPending) {
            Clear-ReloadFlags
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
        $initBlkLabel = "CHECKING"
        if ($initEgress -and (-not $EXPECTED_IP -or $initEgress -ne $EXPECTED_IP)) {
            if (-not $script:CLOCK_SYNCED) { Sync-ClockUtc $PROXY_IP $PP $PU $PW }
            $initEgress | Set-Content $TARGET_IP_FILE -Encoding ASCII -EA SilentlyContinue
            Remove-Item $DOWN_FLAG_FILE, $PEER_ALERT_FILE -Force -EA SilentlyContinue
            if (Test-Path $BLOCK_STATE_FILE) {
                $prevBlk = (Get-Content $BLOCK_STATE_FILE -Raw -EA SilentlyContinue | Out-String).Trim()
                if ($prevBlk -match "^(CLEAN|BLOCKED)\|$([regex]::Escape($initEgress))\|") { $initBlkLabel = $Matches[1] }
            }
            WL "[ONLINE] Tunnel terverifikasi | Egress: $initEgress"
            Ensure-EarnAppSDK
            Publish-GuestInfoTelemetry $initEgress $initBlkLabel (Get-BrightDataJscid) (Get-NetUpdaterTcpCount) "${PH}:${PP}" $true
        } else {
            WL "[WARN] Verifikasi awal egress belum tembus proxy (got: $initEgress), monitor lanjut..."
        }

        WL "[MONITOR] Pemantauan adaptif ${CHECK_INTERVAL}s/${STABLE_INTERVAL}s (Smart Self-Heal IP + JSCID + Block-Watch aktif)..."
        $fail             = 0
        $cfgMtime         = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
        $resumed          = $false
        $lastGoodEgress   = $initEgress
        $zeroTcpSec       = 0
        $jscidStallSec    = 0
        $jscidBackoffSec  = 180
        $lastBlockCheckAt = (Get-Date).AddSeconds(-999)
        $BLOCK_CHECK_SEC  = 120
        $wasIpBlocked     = ($initBlkLabel -eq "BLOCKED")
        $blkCheckedOnce   = ($initBlkLabel -ne "CHECKING")
        $wasJscidHealthy  = [bool](Get-BrightDataJscid)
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
                WL "[RELOAD] Reload flag terdeteksi, menerapkan config baru..."
                break
            }

            $newMtime = (Get-Item $CONFIG_PATH -EA SilentlyContinue).LastWriteTimeUtc
            if ($newMtime -and $cfgMtime -and $newMtime -ne $cfgMtime) {
                WL "[RELOAD] Config berubah, menerapkan config baru..."
                break
            }

            $tickDt = [int][Math]::Max(1, [Math]::Round(((Get-Date) - $loopStart).TotalSeconds, 0))
            $eip = Check-Egress
            if ($eip -and (-not $EXPECTED_IP -or $eip -ne $EXPECTED_IP)) {
                $forceTelemetry = $false
                # Smart Self-Heal #1: Upstream Egress IP rotation detection
                if ($lastGoodEgress -and $eip -ne $lastGoodEgress) {
                    WL "[SELF-HEAL] Egress IP upstream berubah ($lastGoodEgress -> $eip) -- re-sync jam & restart bersih net_updater32!"
                    $script:CLOCK_SYNCED = $false
                    $script:NEEDS_EA     = $true
                    $wasIpBlocked        = $false
                    $blkCheckedOnce      = $false
                    $zeroTcpSec          = 0
                    $jscidStallSec       = 0
                    $jscidBackoffSec     = 180
                    $lastBlockCheckAt    = (Get-Date).AddSeconds(-999)
                    $forceTelemetry      = $true
                    Remove-Item $PEER_ALERT_FILE, $EGRESS_META_FILE -Force -EA SilentlyContinue
                }
                $lastGoodEgress = $eip

                if (-not $script:CLOCK_SYNCED) { Sync-ClockUtc $PROXY_IP $PP $PU $PW }

                $bwSvc = Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue
                $nuTcp = if ($bwSvc -and $bwSvc.Status -eq "Running") { Get-NetUpdaterTcpCount } else { 0 }
                $jscidNow = if ($bwSvc -and $bwSvc.Status -eq "Running") { Get-BrightDataJscid } else { "" }
                # Multi-exit safe: jika JSCID ada & TCP_EST > 0, jangan false-positive restart walau IP ipify != prefix JSCID
                $jscidHealthy = [bool]($jscidNow -and ($nuTcp -gt 0 -or (-not ($jscidNow -match '^(\d{1,3}(?:\.\d{1,3}){3})-' -and $Matches[1] -ne $eip))))
                if ($jscidHealthy -ne $wasJscidHealthy) {
                    $wasJscidHealthy = $jscidHealthy
                    $forceTelemetry  = $true
                    if ($jscidHealthy) {
                        WL "[ONLINE-READY] PeerJS JSCID aktif pada IP $eip ($jscidNow) -- memperbarui GuestInfo telemetry instan!"
                    }
                }
                $peerTag = if ($jscidHealthy) { "JSCID:OK" } else { "JSCID:WAIT" }
                $bwSt  = if ($bwSvc) { "BW:$($bwSvc.Status)(TCP=$nuTcp,$peerTag)" } else {
                    $legSvc = Get-Service "EarnAppSDK" -EA SilentlyContinue
                    if ($legSvc) { "SDK:$($legSvc.Status)" } else { "BW:NotInstalled" }
                }

                # Smart Self-Heal #2: JSCID empty/stale-IP watchdog + TCP_EST=0 watchdog (berbasis detik + CUJO backoff)
                if ($bwSvc -and $bwSvc.Status -eq "Running") {
                    if ($jscidHealthy) {
                        $jscidStallSec   = 0
                        $jscidBackoffSec = 180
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
                            $pj = Test-PeerJsReachable $PROXY_IP $PP $PU $PW
                            if ($pj.Ok) {
                                Remove-Item $PEER_ALERT_FILE -Force -EA SilentlyContinue
                                $script:NEEDS_EA = $true
                                $jscidBackoffSec = [Math]::Min($jscidBackoffSec * 2, 900)
                                WL "[SELF-HEAL] Peer JSCID belum siap pada IP $eip tetapi p.l-conn.net OK ($($pj.ProbeIp)) -- me-restart bersih net_updater32 (next backoff ${jscidBackoffSec}s)..."
                            } elseif ($pj.BlockUrl -or $pj.Rc -eq 35) {
                                $alertMsg = if ($pj.BlockUrl) { "BLOCKED_ROUTER_SHIELD|$eip|$($pj.BlockUrl)" } else { "BLOCKED_PEERJS_SNI|$eip|curl($($pj.Rc))" }
                                $alertMsg | Set-Content $PEER_ALERT_FILE -Encoding ASCII -EA SilentlyContinue
                                $jscidBackoffSec = [Math]::Min($jscidBackoffSec * 3, 1800)
                                $forceTelemetry  = $true
                                WL "[PEER-ALERT] JSCID kosong karena p.l-conn.net diblokir pada IP $eip ($alertMsg). Ganti session via 'proxy-change' atau tunggu rotasi IP."
                            } else {
                                $jscidBackoffSec = [Math]::Min($jscidBackoffSec * 2, 900)
                                WL "[SELF-HEAL] Probe p.l-conn.net timeout/lambat (curl $($pj.Rc)) pada IP $eip -- bukan blokir CUJO, cek ulang dalam ${jscidBackoffSec}s."
                            }
                        }
                    }
                } else {
                    $zeroTcpSec    = 0
                    $jscidStallSec = 0
                }

                # Smart Self-Heal #3: Check client.earnapp.com/is_ip_blocked every ~120s (zero-cookie, fallback lum_sdk_install_id)
                if (((Get-Date) - $lastBlockCheckAt).TotalSeconds -ge $BLOCK_CHECK_SEC) {
                    $lastBlockCheckAt = Get-Date
                    $curlChk = "$env:SystemRoot\System32\curl.exe"
                    $curUuid = Find-LocalUuid
                    if ($curUuid -and (Test-Path $curlChk)) {
                        $archTag = if ([Environment]::Is64BitOperatingSystem) { "x64" } else { "x86" }
                        $rawBlk = ("noproxy = `"*`"`nuser-agent = `"earnapp/1.764.57`"`nconnect-timeout = 5`nmax-time = 8" | & $curlChk -4 -fsS -K - "https://client.earnapp.com/is_ip_blocked?uuid=$curUuid&version=1.764.57&arch=$archTag&appid=win_earnapp.com" 2>$null | Out-String).Trim()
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

                # Adaptive polling: hemat kuota proxy saat tunnel + JSCID + TCP sudah stabil
                $curSleepSec = if ($jscidHealthy -and $nuTcp -gt 0 -and (-not $wasIpBlocked)) { $STABLE_INTERVAL } else { $CHECK_INTERVAL }

                $elapsedTel = ((Get-Date) - $lastTelemetryAt).TotalSeconds
                if ($forceTelemetry -or $elapsedTel -ge $TELEMETRY_SEC) {
                    $blkLabel = if (-not $blkCheckedOnce) { "CHECKING" } elseif ($wasIpBlocked) { "BLOCKED" } else { "CLEAN" }
                    Publish-GuestInfoTelemetry $eip $blkLabel $jscidNow $nuTcp "${PH}:${PP}" $true
                    $lastTelemetryAt = Get-Date
                }
            } elseif ($EXPECTED_IP -and $eip -eq $EXPECTED_IP) {
                $fail++
                $curSleepSec = $CHECK_INTERVAL
                WL "[ALERT] IP BOCOR! Egress=$eip = IP asli. Reconnect ($fail/$MAX_FAIL)..."
                Remove-Item $TARGET_IP_FILE -Force -EA SilentlyContinue
                "IP_LEAK" | Set-Content $DOWN_FLAG_FILE -Encoding ASCII -EA SilentlyContinue
            } else {
                $fail++
                $curSleepSec = $CHECK_INTERVAL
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
"""

def main():
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(SUPERVISOR_SCRIPT)
    print(f"[+] Written: {OUT} ({os.path.getsize(OUT):,} bytes)")

    ps_check = r"""
    $f = 'C:\ProgramData\EarnAppTunnel\proxy-supervisor.ps1'
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($f, [ref]$null, [ref]$errors) | Out-Null
    if ($errors.Count -gt 0) {
        $errors | ForEach-Object { Write-Output "ERROR Line $($_.Extent.StartLineNumber): $($_.Message)" }
        exit 1
    } else {
        Write-Output "SYNTAX OK"
    }
    """
    res = subprocess.run(["powershell", "-NoProfile", "-Command", ps_check], capture_output=True, text=True)
    print(res.stdout.strip())
    if res.returncode != 0:
        print("STDERR:", res.stderr.strip())
        sys.exit(1)

if __name__ == "__main__":
    main()
