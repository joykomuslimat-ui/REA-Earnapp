@echo off
title REA-EarnApp Fleet Control Web Dashboard (v5.7)
where python >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Python 3 tidak ditemukan di PC ini! Install dari https://www.python.org/downloads/
    pause
    exit /b 1
)
python "%~dp0fleet-web.py" %*
pause
