@echo off
:: ============================================================
::  EARNAPP SETUP SERVICES
::  Jalankan sebagai Administrator untuk:
::  - Repair global command wrappers (proxy-change, earnapp-status)
::  - Install EarnAppTunnel (supervisor) via NSSM
::  - Install EarnAppSDK via NSSM
::  - Start kedua services
:: ============================================================

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Butuh Administrator. Klik kanan ^> Run as Administrator
    pause
    exit /b 1
)

set BASE=C:\ProgramData\EarnAppTunnel
set BIN=%BASE%\bin
set LOGS=%BASE%\logs
set NSSM=%BIN%\nssm.exe
set SDK=%BASE%\distributed_compute_sdk.exe
set PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe
set SDATA=%LOCALAPPDATA%\EarnApp\data
set SUPERVISOR=%BASE%\proxy-supervisor.ps1

echo.
echo ============================================================
echo   EARNAPP SETUP SERVICES
echo ============================================================
echo.

:: Baca UUID
set UUID=
if exist "%BASE%\uuid.txt" (
    for /f "usebackq tokens=*" %%a in ("%BASE%\uuid.txt") do set UUID=%%a
)
if "%UUID%"=="" (
    echo [!] uuid.txt tidak ditemukan di %BASE%
    echo [!] Jalankan win-install.ps1 terlebih dahulu
    pause
    exit /b 1
)
echo [*] UUID: %UUID%

:: Pastikan supervisor script ada
if not exist "%SUPERVISOR%" (
    if exist "%~dp0write_supervisor.py" (
        echo [*] Membuat proxy-supervisor.ps1 via write_supervisor.py...
        python "%~dp0write_supervisor.py"
    )
)
if not exist "%SUPERVISOR%" (
    echo [!] proxy-supervisor.ps1 tidak ditemukan: %SUPERVISOR%
    pause
    exit /b 1
)
echo [+] proxy-supervisor.ps1 OK

if not exist "%NSSM%" (
    echo [!] nssm.exe tidak ditemukan: %NSSM%
    pause
    exit /b 1
)
echo [+] nssm.exe OK

if not exist "%SDK%" (
    if exist "%~dp0extracted\distributed_compute_sdk.exe" (
        copy /Y "%~dp0extracted\distributed_compute_sdk.exe" "%SDK%" >nul
    )
)
if not exist "%SDK%" (
    echo [!] SDK tidak ditemukan: %SDK%
    pause
    exit /b 1
)
echo [+] SDK OK

if not exist "%LOGS%" mkdir "%LOGS%"
if not exist "%SDATA%" mkdir "%SDATA%"

:: --- Repair global .bat wrappers ---
echo [*] Memperbaiki global commands (proxy-change, earnapp-status, earnapp-new-node, proxy-killswitch-disable)...
(
    echo @echo off
    echo powershell -NoProfile -ExecutionPolicy Bypass -File "%BASE%\proxy-change.ps1" %%*
) > "%SystemRoot%\System32\proxy-change.bat"
(
    echo @echo off
    echo powershell -NoProfile -ExecutionPolicy Bypass -File "%BASE%\earnapp-status.ps1"
    echo pause
) > "%SystemRoot%\System32\earnapp-status.bat"
(
    echo @echo off
    echo powershell -NoProfile -ExecutionPolicy Bypass -File "%BASE%\earnapp-new-node.ps1" %%*
) > "%SystemRoot%\System32\earnapp-new-node.bat"
(
    echo @echo off
    echo powershell -NoProfile -ExecutionPolicy Bypass -File "%BASE%\proxy-killswitch-disable.ps1" %%*
) > "%SystemRoot%\System32\proxy-killswitch-disable.bat"
echo [+] Global commands OK

:: --- Stop dan hapus services lama ---
echo.
echo [1/4] Menghapus services lama...
sc stop EarnAppTunnel     >nul 2>&1
sc stop EarnAppTun2Socks  >nul 2>&1
sc stop EarnAppSDK        >nul 2>&1
sc stop EarnAppSupervisor >nul 2>&1
timeout /t 2 /nobreak >nul
"%NSSM%" remove EarnAppTunnel     confirm >nul 2>&1
"%NSSM%" remove EarnAppTun2Socks  confirm >nul 2>&1
"%NSSM%" remove EarnAppSDK        confirm >nul 2>&1
"%NSSM%" remove EarnAppSupervisor confirm >nul 2>&1
sc delete EarnAppTunnel     >nul 2>&1
sc delete EarnAppTun2Socks  >nul 2>&1
sc delete EarnAppSDK        >nul 2>&1
sc delete EarnAppSupervisor >nul 2>&1
timeout /t 2 /nobreak >nul
echo [+] Services lama dihapus.

:: --- Install EarnAppTunnel (proxy supervisor) ---
echo.
echo [2/4] Menginstall EarnAppTunnel service...
"%NSSM%" install EarnAppTunnel "%PS%"
"%NSSM%" set EarnAppTunnel Application     "%PS%"
"%NSSM%" set EarnAppTunnel AppParameters   "-NoProfile -ExecutionPolicy Bypass -File \"%SUPERVISOR%\""
"%NSSM%" set EarnAppTunnel DisplayName     "EarnApp Tunnel Supervisor"
"%NSSM%" set EarnAppTunnel Description     "SOCKS5 TUN tunnel dengan auto-reconnect dan kill switch"
"%NSSM%" set EarnAppTunnel Start           SERVICE_AUTO_START
"%NSSM%" set EarnAppTunnel AppDirectory    "%BASE%"
"%NSSM%" set EarnAppTunnel AppStdout       "%LOGS%\supervisor.log"
"%NSSM%" set EarnAppTunnel AppStderr       "%LOGS%\supervisor_err.log"
"%NSSM%" set EarnAppTunnel AppRotateFiles  1
"%NSSM%" set EarnAppTunnel AppRotateBytes  10485760
"%NSSM%" set EarnAppTunnel AppExit         Default Restart
"%NSSM%" set EarnAppTunnel AppRestartDelay 5000
echo [+] EarnAppTunnel installed.

:: --- Install EarnAppSDK ---
echo.
echo [3/4] Menginstall EarnAppSDK service...
"%NSSM%" install EarnAppSDK "%SDK%"
"%NSSM%" set EarnAppSDK Application         "%SDK%"
"%NSSM%" set EarnAppSDK AppParameters       "--uuid %UUID% --data-dir \"%SDATA%\""
"%NSSM%" set EarnAppSDK DisplayName         "EarnApp SDK"
"%NSSM%" set EarnAppSDK Start               SERVICE_AUTO_START
"%NSSM%" set EarnAppSDK AppDirectory        "%SDATA%"
"%NSSM%" set EarnAppSDK AppStdout           "%LOGS%\sdk.log"
"%NSSM%" set EarnAppSDK AppStderr           "%LOGS%\sdk_err.log"
"%NSSM%" set EarnAppSDK AppRotateFiles      1
"%NSSM%" set EarnAppSDK AppRotateBytes      10485760
"%NSSM%" set EarnAppSDK AppExit             Default Restart
"%NSSM%" set EarnAppSDK AppRestartDelay     10000
"%NSSM%" set EarnAppSDK AppEnvironmentExtra "DCMP_GPU_BOOTSTRAP=0"
echo [+] EarnAppSDK installed.

:: --- Start services ---
echo.
echo [4/4] Menjalankan EarnAppTunnel...
"%NSSM%" start EarnAppTunnel
timeout /t 8 /nobreak >nul

:: --- Verifikasi ---
echo.
echo ============================================================
echo   HASIL
echo ============================================================
sc query EarnAppTunnel | findstr /i "STATE"
sc query EarnAppSDK    | findstr /i "STATE"
echo.
echo [*] UUID   : %UUID%
echo [*] Log    : %LOGS%\supervisor.log
echo.
echo   Catatan: EarnAppSDK akan otomatis dijalankan oleh supervisor
echo            begitu proxy terverifikasi aktif dan tunnel UP.
echo.
echo   Commands:
echo     proxy-change             -- ganti proxy SOCKS5 kapan saja
echo     earnapp-status           -- cek status tunnel & SDK
echo     earnapp-new-node         -- buat & daftar UUID node baru via proxy
echo     proxy-killswitch-disable -- darurat: matikan kill-switch
echo     EMERGENCY-STOP.bat       -- matikan semua & pulihkan direct internet
echo.
pause
