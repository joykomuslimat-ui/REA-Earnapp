# EarnApp Windows One-Liner Entry Point (v5.5)
# Tanpa param() -- aman dijalankan langsung via curl.exe/iwr ... | iex maupun -File
# Termasuk Self-Healing Dead-Proxy Upgrade (otomatis stop EarnApp 0% leak bila proxy lama mati di balik Kill-Switch)
# ONE-LINER UNIVERSAL (CMD as Administrator):
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $u='https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1'; function dl{ $r=''; try{ $r=curl.exe -4 -fsSL --retry 3 --retry-delay 2 --connect-timeout 10 --max-time 25 --noproxy '*' $u 2>&1 | Out-String; if($LASTEXITCODE -ne 0){ $script:e=$r.Trim(); $r='' } }catch{}; if(-not $r){ try{ $r=(New-Object Net.WebClient).DownloadString($u) }catch{ $script:e=$_.Exception.Message } }; $r }; $s=dl; if(-not $s -and ((Get-NetFirewallRule -Group EarnAppKillSwitch -EA 0) -or (Get-Service EarnAppTunnel -EA 0) -or ((Get-NetFirewallProfile -Profile Public -EA 0).DefaultOutboundAction -eq 'Block'))){ Write-Host '[*] Tunnel/Kill-Switch lama menghalangi update: stop EarnApp (tanpa leak) & buka akses...' -ForegroundColor Yellow; sc.exe config luminati_net_updater_win_earnapp_com start= demand >$null 2>&1; 'luminati_net_updater_win_earnapp_com','EarnAppSDK','EarnAppTunnel'|ForEach-Object{Stop-Service $_ -Force -EA 0}; Stop-Process -Name earnapp,net_updater32,distributed_compute_sdk,tun2socks -Force -EA 0; route delete 0.0.0.0 mask 128.0.0.0 >$null 2>&1; route delete 128.0.0.0 mask 128.0.0.0 >$null 2>&1; route delete 1.1.1.1 >$null 2>&1; route delete 8.8.8.8 >$null 2>&1; Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA 0; Remove-NetFirewallRule -Group EarnAppKillSwitch -EA 0; Get-NetAdapter -EA 0|Where-Object{$_.Status -eq 'Up' -and $_.Name -ne 'EarnAppTun0'}|ForEach-Object{Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses -EA 0}; ipconfig /flushdns >$null 2>&1; Start-Sleep 2; $s=dl }; if($s){ iex $s } else { Write-Host ('[!] Gagal unduh installer: ' + $script:e) -ForegroundColor Red }"

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host ""
    Write-Host "  [!] Jalankan CMD / PowerShell sebagai Administrator!" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Cara:" -ForegroundColor Yellow
    Write-Host "  1. Klik kanan Start -> Terminal (Admin) / Command Prompt (Admin)"
    Write-Host "  2. Jalankan ulang command one-liner ini"
    Write-Host ""
    exit 1
}

function Release-DeadKillSwitchForUpgrade {
    Write-Host "    [*] Proxy lama di balik Kill-Switch tidak merespons -- menghentikan EarnApp dulu (0% IP leak) lalu membuka jalur unduh installer..." -ForegroundColor Yellow
    if (Get-Service "luminati_net_updater_win_earnapp_com" -EA SilentlyContinue) {
        Set-Service "luminati_net_updater_win_earnapp_com" -StartupType Manual -EA SilentlyContinue
    }
    foreach ($sv in @("luminati_net_updater_win_earnapp_com", "EarnAppSDK", "EarnAppTunnel", "EarnAppTun2Socks", "EarnAppSupervisor")) {
        Stop-Service $sv -Force -EA SilentlyContinue
    }
    Get-Process -Name "earnapp","net_updater32","distributed_compute_sdk","dcmp_genai","tun2socks" -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
    try {
        $pxFw = Get-NetFirewallRule -Name "EarnApp-KS-Allow-Proxy-TCP" -EA SilentlyContinue | Get-NetFirewallAddressFilter -EA SilentlyContinue
        foreach ($ra in @($pxFw.RemoteAddress)) {
            if ($ra -and ([string]$ra) -match '^\d{1,3}(\.\d{1,3}){3}$') {
                route delete ([string]$ra) 2>$null | Out-Null
            }
        }
    } catch {}
    route delete 0.0.0.0   mask 128.0.0.0 2>$null | Out-Null
    route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null
    route delete 1.1.1.1 2>$null | Out-Null
    route delete 8.8.8.8 2>$null | Out-Null
    Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA SilentlyContinue
    Remove-NetFirewallRule -Group "EarnAppKillSwitch" -EA SilentlyContinue | Out-Null
    $dnsBk = "C:\ProgramData\EarnAppTunnel\dns_backup.json"
    if (Test-Path $dnsBk) {
        try {
            $items = Get-Content $dnsBk -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($it in @($items)) {
                if ($it.IsDhcp) {
                    Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ResetServerAddresses -EA SilentlyContinue
                } elseif ($it.Servers) {
                    Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ServerAddresses @($it.Servers) -EA SilentlyContinue
                }
            }
            Remove-Item $dnsBk -Force -EA SilentlyContinue
        } catch {}
    }
    ipconfig /flushdns 2>$null | Out-Null
    Start-Sleep -Seconds 2
}

$tmp = "$env:TEMP\earnapp-install-$([System.Guid]::NewGuid().ToString('N').Substring(0,8)).ps1"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$isCheckOnly = [bool]($args -and ($args | Where-Object { $_ -match '^(?i)-CheckOnly$' }))
$ksUnlocked = $false

try {
    Write-Host "[*] Mengunduh installer v5.5..." -ForegroundColor Yellow
    $cb = [long]([DateTime]::UtcNow - [datetime]'1970-01-01').TotalSeconds
    $url = "https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/win-install.ps1?cb=$cb"
    $downloaded = $false
    $lastErr = ""

    for ($try = 1; $try -le 4; $try++) {
        $cExe = "$env:SystemRoot\System32\curl.exe"
        if (Test-Path $cExe) {
            & $cExe -4 -fsSL --noproxy "*" --connect-timeout 10 --max-time 30 $url -o $tmp 2>$null
            if ($LASTEXITCODE -eq 0 -and (Test-Path $tmp) -and (Get-Item $tmp).Length -gt 10000) {
                $downloaded = $true
                break
            }
            $lastErr = "curl exit $LASTEXITCODE"
        }
        try {
            $wc = New-Object System.Net.WebClient
            $wc.Headers.Add("Cache-Control", "no-cache")
            $content = $wc.DownloadString($url)
            if ($content -and $content.Length -gt 10000 -and $content -match 'EARNAPP WINDOWS') {
                [System.IO.File]::WriteAllText($tmp, $content, $utf8NoBom)
                $downloaded = $true
                break
            }
        } catch {
            $lastErr = $_.Exception.Message
        }

        if (-not $ksUnlocked -and (-not $isCheckOnly) -and $try -ge 2) {
            $ksRules = @(Get-NetFirewallRule -Group "EarnAppKillSwitch" -EA SilentlyContinue)
            if ($ksRules.Count -gt 0) {
                $ksUnlocked = $true
                Release-DeadKillSwitchForUpgrade
                continue
            }
        }

        if ($try -lt 4) {
            Write-Host "    [retry $try/4] Gagal unduh installer, mencoba ulang..." -ForegroundColor DarkGray
            Start-Sleep -Seconds 2
        }
    }

    if (-not $downloaded) {
        Write-Host ""
        Write-Host "[X] Gagal mengunduh win-install.ps1 dari GitHub: $lastErr" -ForegroundColor Red
        $ksRules = @(Get-NetFirewallRule -Group "EarnAppKillSwitch" -EA SilentlyContinue)
        if ($ksRules.Count -gt 0) {
            Write-Host "[!] Terdeteksi Kill-Switch Fail-Closed sedang aktif di VM ini." -ForegroundColor Yellow
            Write-Host "    Ganti proxy via 'proxy-change' atau matikan kill-switch via 'proxy-killswitch-disable', lalu ulangi." -ForegroundColor Cyan
        }
        exit 1
    }

    Write-Host "[*] Menjalankan installer v5.5..." -ForegroundColor Yellow
    $fwd = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $tmp)
    if ($args -and $args.Count -gt 0) { $fwd += $args }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
    exit $LASTEXITCODE
} finally {
    Remove-Item $tmp -Force -EA SilentlyContinue
}
