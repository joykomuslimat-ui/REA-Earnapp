#!/usr/bin/env python3
"""
Build gf1-win.ps1 — Self-contained Windows One-Liner Installer (ZERO Python required on target!).
Uses native .NET GZipStream + Base64 decoding built into every Windows PowerShell 5.1+.

Usage: python build_gf1_win.py [--verify]
"""
import base64
import gzip
import os
import subprocess
import sys
import textwrap

PAYLOAD_FILE = r"e:\Project\REA-Earnapp\win-install.ps1"
OUTPUT_FILE  = r"e:\Project\REA-Earnapp\gf1-win.ps1"

with open(PAYLOAD_FILE, "rb") as f:
    raw = f.read()
print(f"[*] Payload   : {len(raw):,} bytes")

compressed = gzip.compress(raw, compresslevel=9, mtime=0)
print(f"[*] GZip(9)   : {len(compressed):,} bytes ({len(compressed)*100//len(raw)}%)")

b64 = base64.b64encode(compressed).decode("ascii")
print(f"[*] Base64    : {len(b64):,} chars")

dotted = ".".join(b64[i:i+16] for i in range(0, len(b64), 16))
lines  = textwrap.wrap(dotted, width=90)
payload_block = "\n".join(lines)
print(f"[*] Lines     : {len(lines)}")

wrapper = r'''# EarnApp Windows One-Liner Installer -- Self-Contained (Zero Python Required)
# Windows equivalent of gf1.txt (Linux)
#
# ONE-LINER (CMD as Administrator):
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | iex"
#
# Local CMD (as Administrator):
#   powershell -NoProfile -ExecutionPolicy Bypass -File "e:\Project\REA-Earnapp\gf1-win.ps1"

param(
    [string]$ProxyInput = "",
    [string]$EarnAppToken = "",
    [string]$AuthMethod = "",
    [string]$DeviceName = "",
    [switch]$ForceReconfigure,
    [switch]$NewNode,
    [switch]$NoKillSwitch,
    [switch]$KeepGui,
    [switch]$Headless
)

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host ""
    Write-Host "  [!] Jalankan CMD / PowerShell sebagai Administrator!" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Cara:" -ForegroundColor Yellow
    Write-Host "  1. Klik kanan Start -> Terminal (Admin) / Command Prompt (Admin)"
    Write-Host "  2. Jalankan ulang command one-liner ini"
    Write-Host ""
    if ($Host.Name -eq 'ConsoleHost') { Read-Host "Tekan Enter untuk keluar" }
    exit 1
}

$ErrorActionPreference = "Stop"
Write-Host ""
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "  EARNAPP WINDOWS ONE-LINER INSTALLER (ZERO DEPENDENCY)" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "[*] Mendekode payload (native .NET GZip + Base64)..." -ForegroundColor Yellow

$PAYLOAD = @'
__PAYLOAD_LINES__
'@

$uid = [System.Guid]::NewGuid().ToString('N').Substring(0, 8)
$tmp = "$env:TEMP\earnapp-win-$uid.ps1"

try {
    $clean = $PAYLOAD -replace '[\.\s]', ''
    $bytes = [System.Convert]::FromBase64String($clean)
    $msIn  = New-Object System.IO.MemoryStream(, $bytes)
    $gz    = New-Object System.IO.Compression.GZipStream($msIn, [System.IO.Compression.CompressionMode]::Decompress)
    $msOut = New-Object System.IO.MemoryStream
    $gz.CopyTo($msOut)
    $gz.Dispose()
    $msIn.Dispose()
    $decoded = $msOut.ToArray()
    $msOut.Dispose()
    [System.IO.File]::WriteAllBytes($tmp, $decoded)
    Write-Host "[+] Decoded: $($decoded.Length) bytes" -ForegroundColor Green
} catch {
    Write-Host "[!] Decode gagal: $_" -ForegroundColor Red
    Remove-Item $tmp -Force -EA SilentlyContinue
    exit 1
}

Write-Host "[*] Menjalankan installer..." -ForegroundColor Yellow
Write-Host ""

$ErrorActionPreference = "Continue"
try {
    $fwd = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $tmp)
    if ($ProxyInput)       { $fwd += @("-ProxyInput", $ProxyInput) }
    if ($EarnAppToken)     { $fwd += @("-EarnAppToken", $EarnAppToken) }
    if ($AuthMethod)       { $fwd += @("-AuthMethod", $AuthMethod) }
    if ($DeviceName)       { $fwd += @("-DeviceName", $DeviceName) }
    if ($ForceReconfigure) { $fwd += "-ForceReconfigure" }
    if ($NewNode)          { $fwd += "-NewNode" }
    if ($NoKillSwitch)     { $fwd += "-NoKillSwitch" }
    if ($KeepGui)          { $fwd += "-KeepGui" }
    if ($Headless)         { $fwd += "-Headless" }
    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
    exit $LASTEXITCODE
} finally {
    Remove-Item $tmp -Force -EA SilentlyContinue
}
'''

wrapper = wrapper.replace("__PAYLOAD_LINES__", payload_block)

with open(OUTPUT_FILE, "w", encoding="utf-8", newline="\n") as f:
    f.write(wrapper)

size = os.path.getsize(OUTPUT_FILE)
print(f"[+] Output    : {OUTPUT_FILE}")
print(f"[+] Size      : {size:,} bytes")

if "--verify" in sys.argv:
    print("[*] Verifying decode roundtrip...")
    with open(OUTPUT_FILE, "r", encoding="utf-8") as f:
        content = f.read()
    start = content.find("$PAYLOAD = @'\n") + len("$PAYLOAD = @'\n")
    end   = content.find("\n'@\n", start)
    pl    = content[start:end]
    clean = pl.replace(".", "").replace("\n", "").replace("\r", "").replace(" ", "")
    out   = gzip.decompress(base64.b64decode(clean))
    if out != raw:
        print(f"[!] MISMATCH! original={len(raw)} decoded={len(out)}")
        sys.exit(1)
    print("[+] Verify OK! Decoded == original payload.")

    ps_check = (
        f"$e=$null; [System.Management.Automation.Language.Parser]::ParseFile('{OUTPUT_FILE}',[ref]$null,[ref]$e)|Out-Null; "
        "if($e.Count -gt 0){$e|%{Write-Output \"L$($_.Extent.StartLineNumber): $($_.Message)\"}; exit 1} else {Write-Output 'SYNTAX OK'}"
    )
    res = subprocess.run(["powershell", "-NoProfile", "-Command", ps_check], capture_output=True, text=True)
    print(f"[*] PowerShell AST: {res.stdout.strip()}")
    if res.returncode != 0:
        sys.exit(1)
