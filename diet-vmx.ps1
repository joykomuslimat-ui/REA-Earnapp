# REA-EarnApp VMware VMX Safe Diet Optimizer (v5.7.2)
# Mengoptimalkan file .vmx agar VM jauh lebih ringan di HDD/RAM Host
# TANPA mengubah jaringan (ethernet), disk (nvme/scsi), UUID/MAC, CPU,
# mouse/keyboard (usb_xhci tetap aman), atau VMware Tools / Clipboard / GuestInfo.
# Opsional: gunakan -RamMb 768 (rekomendasi 64-bit GUI, anti-swap HDD) atau -RamMb 512 (KHUSUS 32-bit / Full Non-GUI gui-off).
#
# Keamanan otomatis:
# - Otomatis SKIP VM yang sedang RUNNING (terdaftar di vmrun list atau ada file *.vmem aktif)
# - Otomatis SKIP VM yang sedang SUSPENDED (ada file *.vmss)
# - Selalu membuat backup <vmname>.vmx.bak-<timestamp> sebelum mengubah file .vmx
param(
    [string]$VmRoot = "E:\Virtual Machine",
    [string]$SingleVmx = "",
    [int]$RamMb = 0,
    [switch]$DryRun,
    [switch]$RestoreLatest
)

$ErrorActionPreference = "Stop"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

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

function Get-VmxDisplayLabel([System.IO.FileInfo]$vmxFile) {
    $base = $vmxFile.BaseName
    $disp = $base
    try {
        $fs = [System.IO.File]::Open($vmxFile.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        try {
            $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8, $true)
            $txt = $sr.ReadToEnd()
            if ($txt -match '(?m)^\s*displayName\s*=\s*"([^"]+)"\s*$') {
                $cand = $Matches[1].Trim()
                if ($cand) { $disp = $cand }
            }
        } finally {
            $fs.Dispose()
        }
    } catch {}
    $label = if ($disp -ne $base) { "$disp ($base)" } else { $disp }
    return @{
        Display = $disp
        Label   = $label
        SortKey = Get-NaturalSortKey $disp
    }
}

function Get-RunningVmxSet([string]$vmrunExe) {
    $set = @{}
    if (-not $vmrunExe) { return $set }
    $out = & $vmrunExe list 2>$null
    foreach ($ln in @($out)) {
        if ($ln -and $ln -notmatch '^Total running VMs:' -and $ln -match '\.vmx\s*$') {
            $norm = [System.IO.Path]::GetFullPath($ln.Trim()).ToLowerInvariant()
            $set[$norm] = $true
        }
    }
    return $set
}

function Set-VmxKey([System.Collections.Generic.List[string]]$lines, [string]$key, [string]$val) {
    $pat = '^\s*' + [regex]::Escape($key) + '\s*=\s*"(.*)"\s*$'
    $foundIdx = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match $pat) {
            if ($Matches[1] -eq $val) { return $false }
            $lines[$i] = "$key = `"$val`""
            $foundIdx = $i
            break
        }
    }
    if ($foundIdx -lt 0) {
        $lines.Add("$key = `"$val`"")
    }
    return $true
}

# Daftar setting diet 100% aman (network, disk, UUID, MAC, memsize, CPU, xHCI HID, VMware Tools TIDAK disentuh)
$SAFE_DIET_SETTINGS = [ordered]@{
    "mainMem.useNamedFile"      = "FALSE"
    "MemTrimRate"               = "0"
    "sched.mem.pshare.enable"   = "FALSE"
    "MemAllowAutoScaleDown"     = "FALSE"
    "mks.enable3d"              = "FALSE"
    "svga.vramSize"             = "16777216"
    "svga.graphicsMemoryKB"     = "16384"
    "sound.present"             = "FALSE"
    "usb.present"               = "FALSE"
    "ehci.present"              = "FALSE"
    "touchscreen.vusb.present"  = "FALSE"
    "floppy0.present"           = "FALSE"
}

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  REA-EARNAPP VMX SAFE DIET OPTIMIZER (v5.7.2)" -ForegroundColor Cyan
Write-Host "  Hemat Disk HDD (.vmem OFF) + GPU 3D/VRAM/Audio OFF | Network & Tools Aman" -ForegroundColor DarkGray
Write-Host "======================================================================" -ForegroundColor Cyan
if ($RamMb -gt 0) {
    if ($RamMb -lt 512 -or $RamMb -gt 8192) {
        Write-Host "[ERROR] -RamMb harus antara 512 sampai 8192 (contoh: -RamMb 768 untuk GUI, -RamMb 512 khusus Non-GUI/32-bit)." -ForegroundColor Red
        exit 1
    }
    Write-Host "[MODE] TARGET RAM OVERRIDE: memsize = ${RamMb} MB (hanya untuk VM yang mati)" -ForegroundColor Cyan
    if ($RamMb -lt 700) {
        Write-Host "[WARN] RAM < 700 MB pada Windows 64-bit mode GUI berisiko memicu SWAP ke HDD (Queue tinggi / VM freeze)!" -ForegroundColor Yellow
        Write-Host "       Gunakan -RamMb 768 untuk VM 64-bit GUI, atau aktifkan Full Non-GUI (gui-off) + v5.6 sebelum memakai 512 MB." -ForegroundColor Yellow
    }
}
if ($DryRun) { Write-Host "[MODE] DRY-RUN (simulasi saja, tidak mengubah file apa pun)" -ForegroundColor Yellow }
if ($RestoreLatest) { Write-Host "[MODE] RESTORE BACKUP TERBARU" -ForegroundColor Yellow }
Write-Host ""

$vmrunExe = Find-VmrunExe
$runSet   = Get-RunningVmxSet $vmrunExe

$rawFiles = @()
if ($SingleVmx) {
    if (-not (Test-Path $SingleVmx)) {
        Write-Host "[ERROR] File .vmx tidak ditemukan: $SingleVmx" -ForegroundColor Red
        exit 1
    }
    $rawFiles = @(Get-Item $SingleVmx)
} else {
    if (-not (Test-Path $VmRoot)) {
        Write-Host "[ERROR] Folder VM tidak ditemukan: $VmRoot" -ForegroundColor Red
        exit 1
    }
    $rawFiles = @(Get-ChildItem -Path $VmRoot -Recurse -File -Filter "*.vmx" -EA SilentlyContinue)
}

if ($rawFiles.Count -eq 0) {
    Write-Host "[!] Tidak ditemukan file .vmx di: $VmRoot" -ForegroundColor Yellow
    exit 0
}

$vmxEntries = @(foreach ($rf in $rawFiles) {
    $info = Get-VmxDisplayLabel $rf
    [pscustomobject]@{
        File    = $rf
        Label   = $info.Label
        SortKey = $info.SortKey
    }
}) | Sort-Object SortKey, @{ Expression = { $_.File.FullName } }

$cntApplied  = 0
$cntAlready  = 0
$cntSkipped  = 0
$cntRestored = 0

foreach ($ent in $vmxEntries) {
    $f    = $ent.File
    $full = [System.IO.Path]::GetFullPath($f.FullName)
    $dir  = $f.DirectoryName
    $name = $ent.Label

    $isRunning = $runSet.ContainsKey($full.ToLowerInvariant()) -or (@(Get-ChildItem -Path $dir -File -Filter "*.vmem" -EA SilentlyContinue).Count -gt 0)
    $isSusp    = @(Get-ChildItem -Path $dir -File -Filter "*.vmss" -EA SilentlyContinue).Count -gt 0

    if ($isRunning) {
        Write-Host ("  [SKIP - RUNNING  ] {0,-24} -> VM sedang menyala! Matikan dulu (Shut Down Guest) lalu jalankan lagi." -f $name) -ForegroundColor Yellow
        $cntSkipped++
        continue
    }
    if ($isSusp) {
        Write-Host ("  [SKIP - SUSPENDED] {0,-24} -> VM sedang Suspended (.vmss)! Resume lalu Shut Down Guest dulu." -f $name) -ForegroundColor Yellow
        $cntSkipped++
        continue
    }

    if ($RestoreLatest) {
        $bak = Get-ChildItem -Path $dir -File -Filter "$($f.Name).bak-*" -EA SilentlyContinue |
               Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if (-not $bak) {
            Write-Host ("  [NO BACKUP       ] {0,-24} -> Tidak ada file backup .bak-*" -f $name) -ForegroundColor DarkGray
            continue
        }
        if ($DryRun) {
            Write-Host ("  [DRY-RESTORE     ] {0,-24} -> Akan dipulihkan dari $($bak.Name)" -f $name) -ForegroundColor Cyan
        } else {
            Copy-Item -Path $bak.FullName -Destination $full -Force
            Write-Host ("  [RESTORED        ] {0,-24} -> Dipulihkan dari $($bak.Name)" -f $name) -ForegroundColor Green
        }
        $cntRestored++
        continue
    }

    $rawLines = Get-Content -Path $full -Encoding UTF8
    $list = New-Object 'System.Collections.Generic.List[string]'
    foreach ($ln in @($rawLines)) { $list.Add([string]$ln) }

    $changedKeys = @()
    foreach ($k in $SAFE_DIET_SETTINGS.Keys) {
        if (Set-VmxKey $list $k $SAFE_DIET_SETTINGS[$k]) {
            $changedKeys += "$k=$($SAFE_DIET_SETTINGS[$k])"
        }
    }
    if ($RamMb -ge 512) {
        if ($RamMb -lt 700) {
            Write-Host ("  [PERINGATAN RAM  ] {0,-24} -> RAM {1} MB rawan swap ke HDD jika masih mode GUI! Pastikan gui-off + v5.6 aktif atau pakai 768 MB." -f $name, $RamMb) -ForegroundColor Yellow
        }
        if (Set-VmxKey $list "memsize" "$RamMb") {
            $changedKeys += "memsize=$RamMb"
        }
    }

    # Putuskan auto-mount ISO CD-ROM pada semua bus (sata/ide/scsi) agar tidak baca ISO di HDD tiap boot
    $cdMatches = [regex]::Matches(($rawLines -join "`n"), '(?m)^\s*((?:sata|ide|scsi)\d+:\d+)\.deviceType\s*=\s*"cdrom-image"\s*$')
    foreach ($cm in $cdMatches) {
        $cdBus = $cm.Groups[1].Value
        if (Set-VmxKey $list "$cdBus.startConnected" "FALSE") {
            $changedKeys += "$cdBus.startConnected=FALSE"
        }
    }

    if ($changedKeys.Count -eq 0) {
        Write-Host ("  [SUDAH OPTIMAL   ] {0,-24} -> Semua setting diet aman sudah terpasang." -f $name) -ForegroundColor Green
        $cntAlready++
        continue
    }

    if ($DryRun) {
        Write-Host ("  [DRY-RUN         ] {0,-24} -> {1} setting akan diubah: {2}" -f $name, $changedKeys.Count, ($changedKeys -join ", ")) -ForegroundColor Cyan
        $cntApplied++
    } else {
        $ts = Get-Date -Format "yyyyMMdd-HHmmss"
        $bakPath = "$full.bak-$ts"
        Copy-Item -Path $full -Destination $bakPath -Force
        [System.IO.File]::WriteAllLines($full, $list.ToArray(), $utf8NoBom)
        Write-Host ("  [DIET OK         ] {0,-24} -> {1} setting dioptimalkan (backup: {2})" -f $name, $changedKeys.Count, [System.IO.Path]::GetFileName($bakPath)) -ForegroundColor Green
        Write-Host ("                     Perubahan: {0}" -f ($changedKeys -join ", ")) -ForegroundColor DarkGray
        $cntApplied++
    }
}

Write-Host ""
Write-Host "----------------------------------------------------------------------" -ForegroundColor DarkCyan
if ($RestoreLatest) {
    Write-Host "  Ringkasan: Dipulihkan=$cntRestored | Dilewati(Running/Suspended)=$cntSkipped" -ForegroundColor Cyan
} else {
    Write-Host "  Ringkasan: Dioptimalkan=$cntApplied | Sudah Optimal=$cntAlready | Dilewati(Running/Suspended)=$cntSkipped" -ForegroundColor Cyan
    if ($cntSkipped -gt 0) {
        Write-Host "  Tip: VM yang sedang jalan/suspended dilewati demi keamanan. Matikan (Shut Down), lalu klik ganda DIET-VMX.bat lagi." -ForegroundColor Yellow
    }
    if ($cntApplied -gt 0 -and -not $DryRun) {
        Write-Host "  Catatan: Jika tab VM tersebut sedang terbuka di VMware Workstation, tutup tabnya atau restart VMware Workstation agar setting baru terbaca penuh." -ForegroundColor DarkGray
    }
}
Write-Host "======================================================================" -ForegroundColor Cyan
