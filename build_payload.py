#!/usr/bin/env python3
"""
Build gf1-win-payload.ps1 — Mirrors gf1-win.ps1 (native .NET GZip + Base64, zero Python required).
"""
import shutil
import subprocess
import sys

res = subprocess.run([sys.executable, r"e:\Project\REA-Earnapp\build_gf1_win.py"] + sys.argv[1:])
if res.returncode != 0:
    sys.exit(res.returncode)

shutil.copyfile(r"e:\Project\REA-Earnapp\gf1-win.ps1", r"e:\Project\REA-Earnapp\gf1-win-payload.ps1")
print(r"[+] Synced: e:\Project\REA-Earnapp\gf1-win-payload.ps1")
