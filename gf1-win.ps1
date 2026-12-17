# EarnApp Windows One-Liner Entry Point (v5.2)
# Tanpa param() -- aman dijalankan langsung via iwr ... | iex maupun -File
# ONE-LINER (CMD as Administrator):
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | iex"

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

$tmp = "$env:TEMP\earnapp-install-$([System.Guid]::NewGuid().ToString('N').Substring(0,8)).ps1"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
try {
    Write-Host "[*] Mengunduh installer v5.2..." -ForegroundColor Yellow
    $cb = [long]([DateTime]::UtcNow - [datetime]'1970-01-01').TotalSeconds
    $url = "https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/win-install.ps1?cb=$cb"
    $downloaded = $false
    $lastErr = ""

    for ($try = 1; $try -le 3; $try++) {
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
        if ($try -lt 3) {
            Write-Host "    [retry $try/3] Gagal unduh installer, mencoba ulang..." -ForegroundColor DarkGray
            Start-Sleep -Seconds 2
        }
    }

    if (-not $downloaded) {
        Write-Host ""
        Write-Host "[X] Gagal mengunduh win-install.ps1 dari GitHub: $lastErr" -ForegroundColor Red
        $ksRules = @(Get-NetFirewallRule -Group "EarnAppKillSwitch" -EA SilentlyContinue)
        if ($ksRules.Count -gt 0) {
            Write-Host "[!] Terdeteksi Kill-Switch Fail-Closed sedang aktif di VM ini." -ForegroundColor Yellow
            Write-Host "    Jika proxy sebelumnya mati/habis, ganti proxy dulu via 'proxy-change'" -ForegroundColor Cyan
            Write-Host "    atau matikan kill-switch sementara via 'proxy-killswitch-disable', lalu ulangi one-liner." -ForegroundColor Cyan
        }
        exit 1
    }

    Write-Host "[*] Menjalankan installer v5.2..." -ForegroundColor Yellow
    $fwd = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $tmp)
    if ($args -and $args.Count -gt 0) { $fwd += $args }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
    exit $LASTEXITCODE
} finally {
    Remove-Item $tmp -Force -EA SilentlyContinue
}
