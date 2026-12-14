@echo off
title EarnApp Tunnel Uninstaller
color 0C

echo.
echo  [!] Ini akan MENGHAPUS semua EarnApp Tunnel services, firewall rules, dan routing
echo.

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Butuh Administrator!
    pause & exit /b 1
)

set /p CONFIRM="  Yakin? (y/n): "
if /i not "%CONFIRM%"=="y" ( echo Dibatalkan. & pause & exit /b 0 )

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$n = Join-Path $env:ProgramData 'EarnAppTunnel'; $nssm = Join-Path $n 'bin\nssm.exe'; " ^
  "foreach ($s in @('EarnAppTunnel','EarnAppTun2Socks','EarnAppSDK','EarnAppSupervisor')) { " ^
  "  Stop-Service $s -Force -EA SilentlyContinue; " ^
  "  if (Test-Path $nssm) { & $nssm remove $s confirm 2>$null | Out-Null }; " ^
  "  sc.exe delete $s 2>$null | Out-Null " ^
  "}; " ^
  "Stop-Service 'luminati_net_updater_win_earnapp_com' -Force -EA SilentlyContinue; " ^
  "Get-Process -Name 'tun2socks','distributed_compute_sdk','earnapp','net_updater32' -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue; " ^
  "Get-CimInstance Win32_Process -Filter \"Name = 'powershell.exe'\" -EA SilentlyContinue | Where-Object { $_.CommandLine -match 'proxy-supervisor\.ps1|tunnel-supervisor\.ps1|supervisor\.ps1' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -EA SilentlyContinue }; " ^
  "route delete 0.0.0.0 mask 128.0.0.0 2>$null | Out-Null; " ^
  "route delete 128.0.0.0 mask 128.0.0.0 2>$null | Out-Null; " ^
  "Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA SilentlyContinue; " ^
  "Remove-NetFirewallRule -Group 'EarnAppKillSwitch' -EA SilentlyContinue | Out-Null; " ^
  "Get-NetFirewallRule -EA SilentlyContinue | Where-Object { $_.DisplayName -match 'EarnApp' } | Remove-NetFirewallRule -EA SilentlyContinue | Out-Null; " ^
  "$bk = Join-Path $n 'dns_backup.json'; " ^
  "if (Test-Path $bk) { try { $items = Get-Content $bk -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($it in @($items)) { if ($it.IsDhcp) { Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ResetServerAddresses -EA SilentlyContinue } elseif ($it.Servers) { Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ServerAddresses @($it.Servers) -EA SilentlyContinue }; if ($it.Name -and ($null -eq $it.Ipv6Enabled -or $it.Ipv6Enabled)) { Enable-NetAdapterBinding -Name $it.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null } }; Remove-Item $bk -Force -EA SilentlyContinue } catch {} } else { Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne 'EarnAppTun0' } | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses -EA SilentlyContinue; Enable-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null } }; " ^
  "ipconfig /flushdns 2>$null | Out-Null; " ^
  "Remove-Item 'C:\Windows\System32\proxy-change.bat' -Force -EA SilentlyContinue; " ^
  "Remove-Item 'C:\Windows\System32\earnapp-status.bat' -Force -EA SilentlyContinue; " ^
  "Remove-Item 'C:\Windows\System32\earnapp-link.bat' -Force -EA SilentlyContinue; " ^
  "Remove-Item 'C:\Windows\System32\earnapp-new-node.bat' -Force -EA SilentlyContinue; " ^
  "Remove-Item 'C:\Windows\System32\proxy-killswitch-disable.bat' -Force -EA SilentlyContinue; " ^
  "Remove-Item 'C:\Windows\System32\wintun.dll' -Force -EA SilentlyContinue; " ^
  "Write-Host '[+] Uninstall selesai' -ForegroundColor Green"

echo.
echo  [+] Selesai.
pause
