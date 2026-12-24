#!/usr/bin/env python3
r"""
Generate C:\ProgramData\EarnAppTunnel\proxy-supervisor.ps1 cleanly (UTF-8 no BOM, LF).
Windows equivalent of start-proxy.sh (gf1_decoded.sh) with full fail-closed kill-switch,
dynamic SmartSNI anti-xFi/anti-CUJO bypass, stale-JSCID hygiene, and VMware GuestInfo telemetry.
"""
import os
import subprocess
import sys

OUT = r"C:\ProgramData\EarnAppTunnel\proxy-supervisor.ps1"

SUPERVISOR_SCRIPT = r"""# EarnApp Proxy Supervisor for Windows (v5.6)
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
