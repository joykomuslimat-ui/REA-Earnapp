@echo off
title EarnApp Lite
cd /d "%~dp0"

REM Try to find Python
where python >nul 2>&1 && goto :run
where py >nul 2>&1 && goto :run_py

echo Python not found. Install from https://python.org
pause
exit /b 1

:run
python app.py
goto :end

:run_py
py app.py

:end
