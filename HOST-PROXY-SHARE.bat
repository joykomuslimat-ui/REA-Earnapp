@echo off
title REA-EarnApp Host Local Proxy Share Helper (v5.4)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0host-proxy-share.ps1" %*
pause
