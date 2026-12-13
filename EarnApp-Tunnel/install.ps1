#Requires -RunAsAdministrator
################################################################################
#  EarnApp Windows Tunnel Installer
#  Delegates to ..\win-install.ps1 (canonical installer)
################################################################################
param(
    [string]$ProxyInput = "",
    [switch]$ForceReconfigure,
    [switch]$NewNode,
    [switch]$NoKillSwitch
)

$ErrorActionPreference = "Stop"
$parentInstaller = Join-Path (Split-Path -Parent $PSScriptRoot) "win-install.ps1"

if (-not (Test-Path $parentInstaller)) {
    Write-Host "[!] Installer utama tidak ditemukan: $parentInstaller" -ForegroundColor Red
    exit 1
}

$fwd = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $parentInstaller)
if ($ProxyInput)       { $fwd += @("-ProxyInput", $ProxyInput) }
if ($ForceReconfigure) { $fwd += "-ForceReconfigure" }
if ($NewNode)          { $fwd += "-NewNode" }
if ($NoKillSwitch)     { $fwd += "-NoKillSwitch" }

& "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @fwd
exit $LASTEXITCODE
