@echo off
:: ============================================================
::  EARNAPP EMERGENCY STOP (v5.6)
::  Matikan semua: TUN tunnel, proxy supervisor, EarnApp SDK
::  + hapus rute /32 & kill switch firewall + bersihkan SmartSNI hosts
::  + restore DNS & routing normal
::  Double-click as Administrator
:: ============================================================

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Butuh Administrator. Klik kanan ^> Run as Administrator
    pause
    exit /b 1
)

echo.
echo ============================================================
echo   EARNAPP EMERGENCY STOP (v5.6)
echo ============================================================
echo.

:: --- 1. Stop semua services ---
echo [1/6] Menghentikan services...
sc config luminati_net_updater_win_earnapp_com start= demand >nul 2>&1
sc stop luminati_net_updater_win_earnapp_com >nul 2>&1
sc stop EarnAppTunnel     >nul 2>&1
sc stop EarnAppTun2Socks  >nul 2>&1
sc stop EarnAppSDK        >nul 2>&1
sc stop EarnAppSupervisor >nul 2>&1
timeout /t 2 /nobreak >nul
echo     [OK] Services stopped.

:: --- 2. Kill proses tun2socks, SDK, dan supervisor PowerShell saja ---
echo [2/6] Menghentikan tun2socks, SDK, dan supervisor...
taskkill /F /IM tun2socks.exe               >nul 2>&1
taskkill /F /IM distributed_compute_sdk.exe >nul 2>&1
taskkill /F /IM dcmp_genai.exe              >nul 2>&1
taskkill /F /IM earnapp.exe                 >nul 2>&1
taskkill /F /IM net_updater32.exe           >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Get-CimInstance Win32_Process -Filter \"Name = 'powershell.exe'\" -EA SilentlyContinue | Where-Object { $_.CommandLine -match 'proxy-supervisor\.ps1|tunnel-supervisor\.ps1|supervisor\.ps1|route-supervisor\.ps1' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -EA SilentlyContinue }"
echo     [OK] Proses dihentikan (PowerShell lain tidak disentuh).

:: --- 3. Hapus rute /32 proxy & Windows Firewall kill switch rules ---
echo [3/6] Menghapus rute /32 proxy ^& firewall kill switch...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "try { $af = Get-NetFirewallRule -Name 'EarnApp-KS-Allow-Proxy-TCP' -EA SilentlyContinue | Get-NetFirewallAddressFilter -EA SilentlyContinue; foreach ($ra in @($af.RemoteAddress)) { if ($ra -and ([string]$ra) -match '^\d{1,3}(\.\d{1,3}){3}$') { route delete ([string]$ra) 2>$null | Out-Null } } } catch {}; $cf = 'C:\ProgramData\EarnAppTunnel\proxy.conf'; if (Test-Path $cf) { Get-Content $cf -EA SilentlyContinue | ForEach-Object { if ($_ -match '^PROXY_HOST=(\d{1,3}(?:\.\d{1,3}){3})\s*$') { route delete $Matches[1] 2>$null | Out-Null } } }; Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA SilentlyContinue; Remove-NetFirewallRule -Group 'EarnAppKillSwitch' -EA SilentlyContinue | Out-Null; Get-NetFirewallRule -EA SilentlyContinue | Where-Object { $_.DisplayName -match 'EarnApp' } | Remove-NetFirewallRule -EA SilentlyContinue | Out-Null"
echo     [OK] Rute /32 proxy & Firewall rules dihapus.

:: --- 4. Hapus TUN routes & SmartSNI hosts entry ---
echo [4/6] Menghapus TUN routing ^& entry SmartSNI hosts...
route delete 0.0.0.0   mask 128.0.0.0 >nul 2>&1
route delete 128.0.0.0 mask 128.0.0.0 >nul 2>&1
route delete 1.1.1.1 >nul 2>&1
route delete 8.8.8.8 >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$hf = \"$env:SystemRoot\System32\drivers\etc\hosts\"; if (Test-Path $hf) { try { $hl = @(Get-Content -Path $hf -Encoding UTF8 -EA SilentlyContinue); if ($hl | Where-Object { $_ -match '# EarnAppTunnel-SmartSNI' }) { $cl = @($hl | Where-Object { $_ -notmatch '# EarnAppTunnel-SmartSNI' }); $fi = Get-Item $hf -Force -EA SilentlyContinue; if ($fi -and ($fi.Attributes -band [System.IO.FileAttributes]::ReadOnly)) { $fi.Attributes = ($fi.Attributes -bxor [System.IO.FileAttributes]::ReadOnly) }; [System.IO.File]::WriteAllLines($hf, $cl, (New-Object System.Text.UTF8Encoding($false))) } } catch {} }; Remove-Item 'C:\ProgramData\EarnAppTunnel\proxy_down.txt','C:\ProgramData\EarnAppTunnel\peer_alert.txt','C:\ProgramData\EarnAppTunnel\smartsni_state.txt','C:\ProgramData\EarnAppTunnel\.maintenance' -Force -EA SilentlyContinue"
echo     [OK] TUN routes & SmartSNI hosts dibersihkan.

:: --- 5. Restore DNS ke kondisi semula / DHCP ---
echo [5/6] Restore DNS...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$bk = 'C:\ProgramData\EarnAppTunnel\dns_backup.json'; if (Test-Path $bk) { try { $items = Get-Content $bk -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($it in @($items)) { if ($it.IsDhcp) { Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ResetServerAddresses -EA SilentlyContinue } elseif ($it.Servers) { Set-DnsClientServerAddress -InterfaceIndex ([int]$it.IfIndex) -ServerAddresses @($it.Servers) -EA SilentlyContinue }; if ($it.Name -and ($null -eq $it.Ipv6Enabled -or $it.Ipv6Enabled)) { Enable-NetAdapterBinding -Name $it.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null } }; Remove-Item $bk -Force -EA SilentlyContinue } catch {} } else { Get-NetAdapter -EA SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Name -ne 'EarnAppTun0' } | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses -EA SilentlyContinue; Enable-NetAdapterBinding -Name $_.Name -ComponentID ms_tcpip6 -Confirm:$false -EA SilentlyContinue | Out-Null } }"
echo     [OK] DNS di-restore.

:: --- 6. Flush DNS cache & test koneksi ---
echo [6/6] Flush DNS cache & test koneksi...
ipconfig /flushdns >nul 2>&1
echo     [OK] DNS cache flushed.

echo.
echo ============================================================
echo   SELESAI - Internet direct sudah aktif kembali
echo ============================================================
echo.
curl.exe -4 -s -m 5 --noproxy "*" https://api.ipify.org > "%TEMP%\ea_ip.txt" 2>nul
if %errorlevel% == 0 (
    set /p DIRECT_NOW=<"%TEMP%\ea_ip.txt"
    call echo   [OK] Internet OK - Direct IP: %%DIRECT_NOW%%
) else (
    ping -n 1 8.8.8.8 >nul 2>&1
    if %errorlevel% == 0 (
        echo   [OK] Ping 8.8.8.8 OK - koneksi direct aktif!
    ) else (
        echo   [!] Koneksi gagal - tunggu beberapa detik atau jalankan: ipconfig /release ^&^& ipconfig /renew
    )
)
del "%TEMP%\ea_ip.txt" >nul 2>&1

echo.
echo   Untuk start ulang tunnel: ketik 'proxy-change' / 'ea-console' atau jalankan ulang one-liner installer
echo.
pause
