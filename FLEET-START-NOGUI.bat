@echo off
title REA-EarnApp Multi-VM NOGUI Fleet Launcher (v5.6)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0fleet-manager.ps1" %*
pause
