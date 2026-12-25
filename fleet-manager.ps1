# REA-EarnApp Host Multi-VM Fleet Launcher & Optimizer (v5.6)
# Menyalakan VM VMware secara NOGUI (background tanpa 15 tab layar) dengan jeda bertahap
# agar HDD tidak terkena boot-storm, lengkap dengan RAM Safety Guard, soft shutdown, & Defender exclusion.
param(
    [string]$VmRoot = "E:\Virtual Machine",
    [int]$DelaySec = 25,
    [int]$MinFreeRamMb = 1200,
    [switch]$StatusOnly
)

$ErrorActionPreference = "Continue"
$ProgressPreference    = "SilentlyContinue"
$APP_VER               = "v5.7.2"

try { $Host.UI.RawUI.WindowTitle = "REA-EarnApp Multi-VM NOGUI Fleet Launcher ($APP_VER)" } catch {}

function Test-IsAdmin {
    try {
        return ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { return $false }
}

function Get-HostRamStatsMb {
    $res = @{ FreeMb = 0; TotalMb = 0; UsedPct = 0 }
    try {
        if (-not ("EaHostMemHelper" -as [type])) {
            Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class EaHostMemHelper {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
    public struct MEMORYSTATUSEX {
        public uint dwLength;
        public uint dwMemoryLoad;
        public ulong ullTotalPhys;
        public ulong ullAvailPhys;
        public ulong ullTotalPageFile;
        public ulong ullAvailPageFile;
        public ulong ullTotalVirtual;
        public ulong ullAvailVirtual;
        public ulong ullAvailExtendedVirtual;
    }
    [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool GlobalMemoryStatusEx(ref MEMORYSTATUSEX lpBuffer);
    public static ulong[] GetPhysMb() {
        MEMORYSTATUSEX m = new MEMORYSTATUSEX();
        m.dwLength = (uint)Marshal.SizeOf(typeof(MEMORYSTATUSEX));
        if (GlobalMemoryStatusEx(ref m)) {
            return new ulong[] { m.ullAvailPhys / 1048576UL, m.ullTotalPhys / 1048576UL, (ulong)m.dwMemoryLoad };
        }
        return new ulong[] { 0UL, 0UL, 0UL };
    }
}
"@ -ErrorAction Stop
        }
        $m = [EaHostMemHelper]::GetPhysMb()
        $res.FreeMb  = [int]$m[0]
        $res.TotalMb = [int]$m[1]
        $res.UsedPct = [int]$m[2]
    } catch {}
    return $res
}

function Find-VmrunExe {
    $cands = @(
        "C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe",
        "C:\Program Files\VMware\VMware Workstation\vmrun.exe",
        "C:\Program Files (x86)\VMware\VMware VIX\vmrun.exe",
        "C:\Program Files\VMware\VMware VIX\vmrun.exe"
    )
    foreach ($rk in @(
        "HKLM:\SOFTWARE\WOW6432Node\VMware, Inc.\VMware Workstation",
        "HKLM:\SOFTWARE\VMware, Inc.\VMware Workstation",
        "HKLM:\SOFTWARE\WOW6432Node\VMware, Inc.\VMware Player",
        "HKLM:\SOFTWARE\VMware, Inc.\VMware Player"
    )) {
        try {
            $ip = (Get-ItemProperty -Path $rk -Name "InstallPath" -EA SilentlyContinue).InstallPath
            if ($ip) { $cands += (Join-Path $ip "vmrun.exe") }
        } catch {}
    }
    foreach ($p in $cands) {
        if ($p -and (Test-Path $p)) { return $p }
    }
    $cmd = Get-Command "vmrun.exe" -EA SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return ""
}

function Get-NaturalSortKey([string]$name) {
    if (-not $name) { return "" }
    return ([regex]::Replace($name.ToLowerInvariant(), '\d+', { param($m) $m.Value.PadLeft(10, '0') }))
}

function Expand-IndexSelection([string]$spec, [int]$maxIdx) {
    $s = if ($spec) { ($spec -replace '\s+', '').Trim().ToUpper() } else { "" }
    if (-not $s) { return @() }
    $list = New-Object 'System.Collections.Generic.List[int]'
    foreach ($tk in ($s -split ',' | Where-Object { $_ })) {
        if ($tk -match '^(\d+)$') {
            $n = [int]$Matches[1]
            if ($n -ge 1 -and $n -le $maxIdx) { $list.Add($n) }
        } elseif ($tk -match '^(\d+)-(\d+)$') {
            $a = [int]$Matches[1]; $b = [int]$Matches[2]
            if ($a -le $b) {
                for ($x = $a; $x -le $b; $x++) {
                    if ($x -ge 1 -and $x -le $maxIdx) { $list.Add($x) }
                }
            }
        }
    }
    return @($list | Select-Object -Unique | Sort-Object)
}

function Get-VmInventory([string]$rootDir, [string]$vmrunExe) {
    $runSet = @{}
    if ($vmrunExe) {
        $out = & $vmrunExe list 2>$null
        foreach ($ln in @($out)) {
            if ($ln -and $ln -notmatch '^Total running VMs:' -and $ln -match '\.vmx\s*$') {
                $runSet[[System.IO.Path]::GetFullPath($ln.Trim()).ToLowerInvariant()] = $true
            }
        }
    }
    if (-not (Test-Path $rootDir)) { return @() }
    $files = @(Get-ChildItem -Path $rootDir -Recurse -File -Filter "*.vmx" -EA SilentlyContinue)
    $items = @()
    foreach ($f in $files) {
        $full = [System.IO.Path]::GetFullPath($f.FullName)
        $txt = ""
        try {
            $fs = [System.IO.File]::Open($full, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
            try {
                $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8, $true)
                $txt = $sr.ReadToEnd()
            } finally { $fs.Dispose() }
        } catch {}
        $dn   = if ($txt -match '(?m)^\s*displayName\s*=\s*"([^"]+)"\s*$') { $Matches[1].Trim() } else { $f.BaseName }
        $mem  = if ($txt -match '(?m)^\s*memsize\s*=\s*"(\d+)"\s*$') { [int]$Matches[1] } else { 0 }
        $diet = ($txt -match '(?m)^\s*mainMem\.useNamedFile\s*=\s*"FALSE"\s*$')
        $isRun  = $runSet.ContainsKey($full.ToLowerInvariant())
        $isSusp = (@(Get-ChildItem -Path $f.DirectoryName -File -Filter "*.vmss" -EA SilentlyContinue).Count -gt 0)
        $isSkipDef = ($dn -match '(?i)rusak|broken|corrupt|backup|template')
        $items += [pscustomobject]@{
            Index          = 0
            Name           = $dn
            VmxPath        = $full
            RamMb          = $mem
            DietOk         = $diet
            Running        = $isRun
            Suspended      = $isSusp
            ExcludeDefault = $isSkipDef
            SortKey        = (Get-NaturalSortKey $dn)
        }
    }
    $sorted = @($items | Sort-Object SortKey, VmxPath)
    for ($i = 0; $i -lt $sorted.Count; $i++) { $sorted[$i].Index = $i + 1 }
    return ,$sorted
}

function Invoke-VmrunAction([string]$vmrunExe, [string[]]$argsList) {
    & $vmrunExe -T ws @argsList 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { return $true }
    & $vmrunExe -T player @argsList 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}

function Show-FleetInventory($vms, [string]$vmrunExe) {
    $ram = Get-HostRamStatsMb
    $runCnt  = @($vms | Where-Object { $_.Running }).Count
    $offCnt  = @($vms | Where-Object { -not $_.Running }).Count
    $noDiet  = @($vms | Where-Object { -not $_.DietOk }).Count
    $totRunRam = ($vms | Where-Object { $_.Running } | Measure-Object -Property RamMb -Sum).Sum
    if ($null -eq $totRunRam) { $totRunRam = 0 }

    Write-Host ""
    Write-Host "==============================================================================" -ForegroundColor Cyan
    Write-Host "  REA-EARNAPP MULTI-VM NOGUI FLEET LAUNCHER ($APP_VER)" -ForegroundColor Cyan
    Write-Host "  Start Bertahap Tanpa Tab Layar (Anti HDD Freeze) + RAM Safety Guard" -ForegroundColor DarkGray
    Write-Host "==============================================================================" -ForegroundColor Cyan
    $ramCol = if ($ram.FreeMb -lt $MinFreeRamMb) { "Red" } elseif ($ram.FreeMb -lt 2500) { "Yellow" } else { "Green" }
    Write-Host ("  Host RAM  : Free {0:N1} GB / {1:N1} GB ({2}% terpakai) | Running VMs: {3}/{4} (Alloc {5:N1} GB)" -f ($ram.FreeMb/1024), ($ram.TotalMb/1024), $ram.UsedPct, $runCnt, $vms.Count, ($totRunRam/1024)) -ForegroundColor $ramCol
    Write-Host ("  VM Folder : {0} | vmrun: {1}" -f $VmRoot, $(if ($vmrunExe) { "OK" } else { "TIDAK DITEMUKAN" })) -ForegroundColor DarkGray
    if ($noDiet -gt 0) {
        Write-Host ("  [!] Ada {0} VM yang BELUM DIET (.vmem aktif di HDD) -- matikan dulu lalu jalankan DIET-VMX.bat!" -f $noDiet) -ForegroundColor Yellow
    }
    Write-Host "------------------------------------------------------------------------------" -ForegroundColor DarkCyan
    Write-Host ("  {0,-4} {1,-18} {2,-10} {3,-8} {4,-12} {5}" -f "NO", "VM NAME", "STATE", "RAM", "VMX DIET", "CATATAN") -ForegroundColor Yellow
    Write-Host "------------------------------------------------------------------------------" -ForegroundColor DarkCyan
    foreach ($v in $vms) {
        $stTxt = if ($v.Running) { "RUNNING" } elseif ($v.Suspended) { "SUSPENDED" } else { "STOPPED" }
        $stCol = if ($v.Running) { "Green" } elseif ($v.Suspended) { "Yellow" } else { "DarkGray" }
        $dTxt  = if ($v.DietOk) { "DIET OK" } else { "BELUM DIET!" }
        $dCol  = if ($v.DietOk) { "Green" } else { "Red" }
        $note  = if ($v.ExcludeDefault) { "[skip default]" } else { "" }
        Write-Host ("  {0,-4} {1,-18} " -f $v.Index, $v.Name) -ForegroundColor White -NoNewline
        Write-Host ("{0,-10} " -f $stTxt) -ForegroundColor $stCol -NoNewline
        Write-Host ("{0,-8} " -f "$($v.RamMb)M") -ForegroundColor Cyan -NoNewline
        Write-Host ("{0,-12} " -f $dTxt) -ForegroundColor $dCol -NoNewline
        Write-Host $note -ForegroundColor DarkGray
    }
    Write-Host "==============================================================================" -ForegroundColor Cyan
}

$vmrunExe = Find-VmrunExe
if ($StatusOnly) {
    $vms = Get-VmInventory $VmRoot $vmrunExe
    Show-FleetInventory $vms $vmrunExe
    exit 0
}

if (-not $vmrunExe) {
    Write-Host "[ERROR] vmrun.exe tidak ditemukan. Pastikan VMware Workstation/Player terinstall." -ForegroundColor Red
    exit 1
}

while ($true) {
    $vms = Get-VmInventory $VmRoot $vmrunExe
    Show-FleetInventory $vms $vmrunExe
    Write-Host ""
    Write-Host "  MENU:" -ForegroundColor Cyan
    Write-Host "    [1] Start VM Bertahap (Mode NOGUI / Background -- Hemat CPU & Tanpa Tab Layar)" -ForegroundColor Green
    Write-Host "    [2] Stop VM Bertahap (Shut Down Guest Halus -- soft)" -ForegroundColor Yellow
    Write-Host "    [3] Buka 1 VM Tertentu ke Layar GUI (vmrun start gui)" -ForegroundColor White
    Write-Host "    [4] Cek Status Earning & Online Semua VM (VM-MONITOR sekali jalan)" -ForegroundColor Cyan
    Write-Host "    [5] Tambah Folder VM ke Windows Defender Exclusion di PC Host (Admin)" -ForegroundColor Green
    Write-Host "    [R] Refresh Daftar | [Q] Keluar" -ForegroundColor DarkGray
    Write-Host ""
    $ch = (Read-Host "  Pilih menu [1-5 / R / Q]").Trim().ToUpper()

    if ($ch -eq "Q" -or -not $ch) {
        Write-Host "  Keluar dari Fleet Launcher." -ForegroundColor Cyan
        break
    } elseif ($ch -eq "R") {
        continue
    } elseif ($ch -eq "1") {
        $stopped = @($vms | Where-Object { -not $_.Running })
        if ($stopped.Count -eq 0) {
            Write-Host "  [i] Semua VM sudah berjalan." -ForegroundColor Yellow
            Start-Sleep -Seconds 2
            continue
        }
        $selIn = (Read-Host "  Masukkan nomor VM (contoh: 1-8, 1,3,5, atau ALL [Enter = batal])").Trim()
        if (-not $selIn) { continue }
        $targets = @()
        if ($selIn -ieq "ALL") {
            $targets = @($vms | Where-Object { -not $_.Running -and (-not $_.ExcludeDefault) })
        } else {
            $idxs = Expand-IndexSelection $selIn $vms.Count
            $targets = @($vms | Where-Object { ($idxs -contains $_.Index) -and (-not $_.Running) })
        }
        if ($targets.Count -eq 0) {
            Write-Host "  [!] Tidak ada VM stopped yang cocok dengan pilihan tersebut." -ForegroundColor Yellow
            Start-Sleep -Seconds 2
            continue
        }
        $dIn = (Read-Host "  Jeda antar start VM dalam detik agar HDD tidak nge-freeze [Enter = $DelaySec]").Trim()
        $useDelay = if ($dIn -match '^\d+$') { [int]$dIn } else { $DelaySec }
        if ($useDelay -lt 3) { $useDelay = 3 }

        Write-Host ("  [*] Memulai {0} VM secara NOGUI bertahap (jeda {1}s, RAM guard {2} MB)..." -f $targets.Count, $useDelay, $MinFreeRamMb) -ForegroundColor Cyan
        $startedCnt = 0
        for ($i = 0; $i -lt $targets.Count; $i++) {
            $t = $targets[$i]
            $ramNow = Get-HostRamStatsMb
            if ($ramNow.FreeMb -gt 0 -and $ramNow.FreeMb -lt $MinFreeRamMb) {
                Write-Host ("  [!] RAM SAFETY GUARD: Sisa RAM fisik Host tinggal {0} MB (< {1} MB)!" -f $ramNow.FreeMb, $MinFreeRamMb) -ForegroundColor Red
                $contRam = (Read-Host "      Tetap lanjutkan menyalakan $($t.Name)? (y/N)").Trim()
                if ($contRam -notmatch '^[Yy]$') {
                    Write-Host "  [*] Dihentikan demi menjaga kestabilan PC Host." -ForegroundColor Yellow
                    break
                }
            }
            Write-Host ("  [{0}/{1}] Menyalakan {2} ({3}M) mode NOGUI..." -f ($i + 1), $targets.Count, $t.Name, $t.RamMb) -ForegroundColor Green -NoNewline
            $okSt = Invoke-VmrunAction $vmrunExe @("start", $t.VmxPath, "nogui")
            if ($okSt) {
                Write-Host " OK!" -ForegroundColor Green
                $startedCnt++
            } else {
                Write-Host " GAGAL!" -ForegroundColor Red
            }
            if ($i -lt ($targets.Count - 1)) {
                Write-Host ("      Menunggu {0} detik agar disk & CPU stabil..." -f $useDelay) -ForegroundColor DarkGray
                Start-Sleep -Seconds $useDelay
            }
        }
        Write-Host ("  [+] Selesai: {0}/{1} VM dinyalakan di background (NOGUI). Pantau semua lewat VM-MONITOR.bat!" -f $startedCnt, $targets.Count) -ForegroundColor Green
        Start-Sleep -Seconds 2
    } elseif ($ch -eq "2") {
        $running = @($vms | Where-Object { $_.Running })
        if ($running.Count -eq 0) {
            Write-Host "  [i] Tidak ada VM yang sedang berjalan." -ForegroundColor Yellow
            Start-Sleep -Seconds 2
            continue
        }
        $selIn = (Read-Host "  Nomor VM yang akan di-Shut Down halus (contoh: 1,4 atau ALL [Enter = batal])").Trim()
        if (-not $selIn) { continue }
        $targets = @()
        if ($selIn -ieq "ALL") {
            $cfAll = (Read-Host "  Yakin Shut Down SEMUA $($running.Count) VM yang sedang berjalan? (ketik YES)").Trim()
            if ($cfAll -ne "YES") { continue }
            $targets = $running
        } else {
            $idxs = Expand-IndexSelection $selIn $vms.Count
            $targets = @($vms | Where-Object { ($idxs -contains $_.Index) -and $_.Running })
        }
        foreach ($t in $targets) {
            Write-Host ("  [*] Mengirim sinyal Shut Down halus (soft) ke {0}..." -f $t.Name) -ForegroundColor Yellow -NoNewline
            $okSp = Invoke-VmrunAction $vmrunExe @("stop", $t.VmxPath, "soft")
            if ($okSp) { Write-Host " OK!" -ForegroundColor Green } else { Write-Host " GAGAL / sudah mati." -ForegroundColor DarkGray }
            Start-Sleep -Seconds 3
        }
        Start-Sleep -Seconds 2
    } elseif ($ch -eq "3") {
        $selIn = (Read-Host "  Masukkan 1 nomor VM yang mau dibuka jendela GUI-nya [Enter = batal]").Trim()
        if ($selIn -match '^\d+$') {
            $t = $vms | Where-Object { $_.Index -eq [int]$selIn } | Select-Object -First 1
            if ($t) {
                Write-Host ("  [*] Membuka layar GUI untuk {0}..." -f $t.Name) -ForegroundColor Cyan
                Invoke-VmrunAction $vmrunExe @("start", $t.VmxPath, "gui") | Out-Null
            }
        }
        Start-Sleep -Seconds 2
    } elseif ($ch -eq "4") {
        $monPath = Join-Path $PSScriptRoot "vm-monitor.ps1"
        if (Test-Path $monPath) {
            & $monPath -Once
            Read-Host "  Tekan Enter untuk kembali"
        } else {
            Write-Host "  [!] vm-monitor.ps1 tidak ditemukan di $PSScriptRoot" -ForegroundColor Red
            Start-Sleep -Seconds 2
        }
    } elseif ($ch -eq "5") {
        if (-not (Test-IsAdmin)) {
            Write-Host "  [!] Butuh Administrator! Klik kanan FLEET-START-NOGUI.bat -> Run as Administrator." -ForegroundColor Red
            Start-Sleep -Seconds 2
            continue
        }
        try {
            if (Get-Command Add-MpPreference -EA SilentlyContinue) {
                Add-MpPreference -ExclusionPath $VmRoot -ErrorAction Stop
                Write-Host ("  [+] SUKSES! Folder '{0}' ditambahkan ke Windows Defender Exclusion PC Host (scan .vmdk dimatikan)." -f $VmRoot) -ForegroundColor Green
            } else {
                Write-Host "  [!] Cmdlet Add-MpPreference tidak tersedia di sistem ini." -ForegroundColor Yellow
            }
        } catch {
            Write-Host ("  [ERROR] Gagal menambah Defender Exclusion: {0}" -f $_) -ForegroundColor Red
        }
        Start-Sleep -Seconds 2
    }
}
