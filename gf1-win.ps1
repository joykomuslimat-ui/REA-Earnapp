# EarnApp Windows One-Liner Entry Point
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
    Write-Host "[*] Mengunduh installer..." -ForegroundColor Yellow
    $wc = New-Object System.Net.WebClient
    $wc.Headers.Add("Cache-Control", "no-cache")
    $cb = [long]([DateTime]::UtcNow - [datetime]'1970-01-01').TotalSeconds
    $content = $wc.DownloadString("https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/win-install.ps1?cb=$cb")
    [System.IO.File]::WriteAllText($tmp, $content, $utf8NoBom)
    Write-Host "[*] Menjalankan installer..." -ForegroundColor Yellow
    $fwd = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $tmp)
    if ($args -and $args.Count -gt 0) { $fwd += $args }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
    exit $LASTEXITCODE
} finally {
    Remove-Item $tmp -Force -EA SilentlyContinue
}
