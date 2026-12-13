@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (echo Butuh Admin & pause & exit /b 1)

set BASE=C:\ProgramData\EarnAppTunnel
set NSSM=%BASE%\bin\nssm.exe
set PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe
set SUPER=%BASE%\proxy-supervisor.ps1
set LOGS=%BASE%\logs

echo.
echo ============================================================
echo   FIX EARNAPP TUNNEL SERVICE
echo ============================================================

if not exist "%SUPER%" (
    if exist "%~dp0write_supervisor.py" python "%~dp0write_supervisor.py"
)

echo [1] Menghapus service lama...
sc stop EarnAppTunnel >nul 2>&1
timeout /t 2 /nobreak >nul
"%NSSM%" remove EarnAppTunnel confirm >nul 2>&1
sc delete EarnAppTunnel >nul 2>&1
timeout /t 2 /nobreak >nul
echo [+] Done.

echo [2] Memperbaiki global command wrappers...
(
    echo @echo off
    echo powershell -NoProfile -ExecutionPolicy Bypass -File "%BASE%\proxy-change.ps1" %%*
) > "%SystemRoot%\System32\proxy-change.bat"
(
    echo @echo off
    echo powershell -NoProfile -ExecutionPolicy Bypass -File "%BASE%\earnapp-status.ps1"
    echo pause
) > "%SystemRoot%\System32\earnapp-status.bat"

echo [3] Install EarnAppTunnel...
"%NSSM%" install EarnAppTunnel "%PS%"
"%NSSM%" set EarnAppTunnel Application     "%PS%"
"%NSSM%" set EarnAppTunnel AppParameters   "-NoProfile -ExecutionPolicy Bypass -File \"%SUPER%\""
"%NSSM%" set EarnAppTunnel DisplayName     "EarnApp Tunnel Supervisor"
"%NSSM%" set EarnAppTunnel Description     "SOCKS5 TUN tunnel auto-reconnect"
"%NSSM%" set EarnAppTunnel Start           SERVICE_AUTO_START
"%NSSM%" set EarnAppTunnel AppDirectory    "%BASE%"
"%NSSM%" set EarnAppTunnel AppStdout       "%LOGS%\supervisor.log"
"%NSSM%" set EarnAppTunnel AppStderr       "%LOGS%\supervisor_err.log"
"%NSSM%" set EarnAppTunnel AppRotateFiles  1
"%NSSM%" set EarnAppTunnel AppRotateBytes  10485760
"%NSSM%" set EarnAppTunnel AppExit         Default Restart
"%NSSM%" set EarnAppTunnel AppRestartDelay 5000
echo [+] EarnAppTunnel installed.

echo [4] Start EarnAppTunnel...
"%NSSM%" start EarnAppTunnel
timeout /t 8 /nobreak >nul

echo [5] Status:
sc query EarnAppTunnel | findstr /i "STATE"
echo.

echo [6] tun2socks process:
tasklist 2>nul | findstr /i "tun2socks"
if errorlevel 1 echo   (belum aktif - cek log supervisor untuk status proxy)

echo.
echo [7] Supervisor log terbaru:
powershell -NoProfile -Command "Get-Content '%LOGS%\supervisor.log' -Tail 12 -EA SilentlyContinue"
echo.
pause
