@echo off
title REA-EarnApp Multi-VM Fleet Monitor (v5.1)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0vm-monitor.ps1" %*
pause
