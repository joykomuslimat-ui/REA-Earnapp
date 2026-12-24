# REA-EarnApp Host Multi-VM Monitor (v5.6)
# Membaca telemetri VMware Tools GuestInfo (guestinfo.earnapp) dari semua VM yang berjalan
# di PC Host secara langsung (tembus Kill-Switch, 0% trafik proxy, tanpa perlu login VM).
# v5.6: Parallel vmrun (~1s untuk 13+ VM), baca displayName asli .vmx, natural sort, & deteksi PROXY-DN / STALE.
param(
    [int]$Interval = 30,
    [switch]$Once,
    [string]$ExportCsv = "",
    [string]$MockJsonPath = ""
)

$ErrorActionPreference = "Continue"
$ProgressPreference    = "SilentlyContinue"
$APP_VER               = "v5.6"
$script:NEEDS_CLS      = $true
$script:LAST_LINES     = 0

try { $Host.UI.RawUI.WindowTitle = "REA-EarnApp Multi-VM Fleet Monitor $APP_VER" } catch {}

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

function Fit-Col([string]$text, [int]$width) {
    if ($null -eq $text) { return ("".PadRight($width)) }
    $s = ($text -replace '[\r\n\t]+', ' ').Trim()
    if ($s.Length -le $width) { return $s.PadRight($width) }
    if ($width -le 3) { return $s.Substring(0, $width) }
    return ($s.Substring(0, $width - 3) + "...")
}

function Get-NaturalSortKey([string]$name) {
    if (-not $name) { return "" }
    return ([regex]::Replace($name.ToLowerInvariant(), '\d+', { param($m) $m.Value.PadLeft(10, '0') }))
}

function Get-VmxDisplayName([string]$vmxPath) {
    $fallback = [System.IO.Path]::GetFileNameWithoutExtension($vmxPath)
    if (-not $vmxPath -or -not (Test-Path $vmxPath)) { return $fallback }
    try {
        $fs = [System.IO.File]::Open($vmxPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        try {
            $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8, $true)
            $txt = $sr.ReadToEnd()
            if ($txt -match '(?m)^\s*displayName\s*=\s*"([^"]+)"\s*$') {
                $dn = $Matches[1].Trim()
                if ($dn) { return $dn }
            }
        } finally {
            $fs.Dispose()
        }
    } catch {}
    return $fallback
}

function Decode-GuestInfoPayload([string]$rawVal) {
    if (-not $rawVal) { return $null }
    $s = $rawVal.Trim()
    if ($s -match '^b64:([A-Za-z0-9+/=]+)$') {
        try {
            $bytes = [Convert]::FromBase64String($Matches[1])
            $json  = [System.Text.Encoding]::UTF8.GetString($bytes)
            return ($json | ConvertFrom-Json -ErrorAction Stop)
        } catch {
            return $null
        }
    }
    if ($s.StartsWith("{")) {
        try { return ($s | ConvertFrom-Json -ErrorAction Stop) } catch { return $null }
    }
    return $null
}

function Format-Age([object]$tsEpoch) {
    if ($null -eq $tsEpoch -or "$tsEpoch" -notmatch '^\d+$') { return "-" }
    $now = [int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $dt  = $now - [int]$tsEpoch
    if ($dt -lt 0) { $dt = 0 }
    if ($dt -lt 60) { return "${dt}s" }
    if ($dt -lt 3600) { return "$([int][Math]::Floor($dt / 60))m" }
    return "$([int][Math]::Floor($dt / 3600))h"
}

function Build-FleetRow([string]$vmName, [string]$vmxPath, $data) {
    $row = [ordered]@{
        VmName      = $vmName
        VmxPath     = $vmxPath
        SortKey     = Get-NaturalSortKey $vmName
        State       = "NO-DATA"
        StateCol    = "DarkGray"
        EgressIp    = "-"
        IspGeo      = "-"
        Jscid       = "-"
        IpStatus    = "-"
        Linked      = "-"
        EarnedNum   = 0.0
        EarnedStr   = "-"
        BwMb        = 0.0
        BwStr       = "-"
        RamStr      = "-"
        AgeStr      = "-"
        AgeSec      = -1
        SmartSni    = $false
        Proxy       = "-"
        ProxyScheme = "-"
        ProxyDown   = ""
        Uuid        = ""
        Version     = "-"
        Alert       = ""
    }
    if ($null -eq $data) { return [pscustomobject]$row }

    $row.Version     = if ($data.v) { [string]$data.v } else { "-" }
    $row.EgressIp    = if ($data.egress_ip) { [string]$data.egress_ip } else { "-" }
    $row.Proxy       = if ($data.proxy) { [string]$data.proxy } else { "-" }
    $row.ProxyScheme = if ($data.proxy_scheme) { [string]$data.proxy_scheme } else { "-" }
    $row.ProxyDown   = if ($data.proxy_down) { [string]$data.proxy_down } else { "" }
    $row.Uuid        = if ($data.uuid) { [string]$data.uuid } else { "" }
    $row.Alert       = if ($data.peer_alert) { [string]$data.peer_alert } else { "" }
    $row.AgeStr      = Format-Age $data.ts
    if ($null -ne $data.ts -and "$($data.ts)" -match '^\d+$') {
        $row.AgeSec = [Math]::Max(0, ([int][DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - [int]$data.ts))
    }
    $row.SmartSni = [bool]($data.smartsni -eq $true)

    $ispParts = @()
    if ($data.isp) { $ispParts += [string]$data.isp }
    if ($data.country) { $ispParts += "[$($data.country)]" }
    if ($ispParts.Count -gt 0) { $row.IspGeo = ($ispParts -join " ") }

    $jscidOk = ($data.jscid_ready -eq $true)
    $tcpEst  = if ($null -ne $data.tcp_est) { [int]$data.tcp_est } else { 0 }
    $sniMark = if ($row.SmartSni) { "*" } else { "" }
    $row.Jscid = if ($jscidOk) { "OK${sniMark}($tcpEst)" } elseif ($row.Alert) { "BLK" } else { "WAIT" }

    $ipSt = if ($data.ip_status) { [string]$data.ip_status } else { "-" }
    if ($ipSt -match '^CLEAN') { $ipSt = "CLEAN" }
    elseif ($ipSt -match '^BLOCKED') { $ipSt = "BLOCKED" }
    elseif ($ipSt -match '^CHECKING') { $ipSt = "CHECK" }
    $row.IpStatus = $ipSt

    $lk = if ($data.linked) { [string]$data.linked } else { "-" }
    if ($lk -match '^LINKED\s*\(([^)]+)\)') { $row.Linked = $Matches[1] }
    elseif ($lk -match '^LINKED') { $row.Linked = "LINKED" }
    elseif ($lk -match 'BELUM|UNLINKED') { $row.Linked = "UNLINKED" }
    else { $row.Linked = $lk }

    if ($null -ne $data.earned -and "$($data.earned)" -ne "") {
        try {
            $row.EarnedNum = [double]$data.earned
            $row.EarnedStr = ("`${0:N4}" -f $row.EarnedNum)
        } catch {}
    }
    if ($null -ne $data.bw_mb -and "$($data.bw_mb)" -ne "") {
        try {
            $bwVal = [double]$data.bw_mb
            if ($bwVal -ge 0) {
                $row.BwMb = $bwVal
                if ($row.BwMb -ge 1024) { $row.BwStr = ("{0:N2}G" -f ($row.BwMb / 1024)) }
                else { $row.BwStr = ("{0:N1}M" -f $row.BwMb) }
            } else {
                $row.BwMb  = 0.0
                $row.BwStr = "N/A"
            }
        } catch {}
    }
    if ($null -ne $data.ram_free_mb -and $null -ne $data.ram_total_mb -and [int]$data.ram_total_mb -gt 0) {
        $row.RamStr = "$($data.ram_free_mb)/$($data.ram_total_mb)M"
    }

    $tunRun = ([string]$data.tunnel -eq "Running")
    $bwRun  = ([string]$data.bw_svc -eq "Running")
    if ($row.ProxyDown -or (-not $tunRun)) {
        $row.State    = if ($row.ProxyDown) { "PROXY-DN" } else { "OFFLINE" }
        $row.StateCol = "Red"
        $row.Jscid    = "DOWN"
    } elseif ($row.Alert) {
        $row.State = "CUJO/SNI"; $row.StateCol = "Red"
    } elseif ($ipSt -match '^BLOCKED') {
        $row.State = "IP-BLK"; $row.StateCol = "Red"
    } elseif ($row.AgeSec -ge 900) {
        $row.State = "STALE"; $row.StateCol = "DarkYellow"
    } elseif ($bwRun -and $jscidOk) {
        $row.State = "ONLINE"; $row.StateCol = "Green"
    } else {
        $row.State = "WAIT-JS"; $row.StateCol = "Yellow"
    }
    return [pscustomobject]$row
}

function Invoke-ParallelVmrunRead([string]$vmrunExe, [string[]]$vmxList, [string]$hostType = "ws", [int]$timeoutMs = 5000) {
    $results = @{}
    foreach ($v in $vmxList) { $results[$v] = @{ Ok = $false; Raw = "" } }
    if (-not $vmrunExe -or $vmxList.Count -eq 0) { return $results }

    $procs = @{}
    foreach ($vmx in $vmxList) {
        try {
            $qVmx = "`"" + $vmx.Replace('"', '\"') + "`""
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName               = $vmrunExe
            $psi.Arguments              = "-T $hostType readVariable $qVmx guestVar earnapp"
            $psi.UseShellExecute        = $false
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError  = $true
            $psi.CreateNoWindow         = $true
            $p = [System.Diagnostics.Process]::Start($psi)
            $procs[$vmx] = @{
                Proc   = $p
                OutTsk = $p.StandardOutput.ReadToEndAsync()
                ErrTsk = $p.StandardError.ReadToEndAsync()
            }
        } catch {}
    }

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while ($sw.ElapsedMilliseconds -lt $timeoutMs) {
        $pending = $false
        foreach ($v in $procs.Keys) {
            if (-not $procs[$v].Proc.HasExited) { $pending = $true; break }
        }
        if (-not $pending) { break }
        Start-Sleep -Milliseconds 50
    }

    foreach ($v in $procs.Keys) {
        $entry = $procs[$v]
        try {
            if (-not $entry.Proc.HasExited) {
                $entry.Proc.Kill()
                $entry.Proc.WaitForExit(200) | Out-Null
            } elseif ($entry.Proc.ExitCode -eq 0) {
                $val = ($entry.OutTsk.GetAwaiter().GetResult()).Trim()
                $results[$v] = @{ Ok = $true; Raw = $val }
            }
        } catch {}
        try { $entry.Proc.Dispose() } catch {}
    }
    return $results
}

function Collect-FleetRows([string]$vmrunExe, [string]$mockPath) {
    $rows = @()
    if ($mockPath -and (Test-Path $mockPath)) {
        $items = Get-Content -Path $mockPath -Raw -Encoding UTF8 | ConvertFrom-Json
        foreach ($it in @($items)) {
            $vp = if ($it.vmx) { [string]$it.vmx } else { "" }
            $vn = if ($it.vm_name) { [string]$it.vm_name } elseif ($vp) { Get-VmxDisplayName $vp } else { "mock-vm" }
            if (-not $vp) { $vp = "$vn.vmx" }
            $payload = if ($it.PSObject.Properties.Name -contains 'raw_guestinfo') { Decode-GuestInfoPayload ([string]$it.raw_guestinfo) } else { $it }
            $rows += (Build-FleetRow $vn $vp $payload)
        }
        $sortedMock = @($rows | Sort-Object SortKey, VmxPath)
        return ,$sortedMock
    }

    if (-not $vmrunExe) { return ,$rows }
    $listOut = & $vmrunExe list 2>$null
    $vmxList = @($listOut | Where-Object { $_ -and $_ -notmatch '^Total running VMs:' -and $_ -match '\.vmx\s*$' } | ForEach-Object { $_.Trim() })
    if ($vmxList.Count -eq 0) { return ,$rows }

    $wsRes = Invoke-ParallelVmrunRead $vmrunExe $vmxList "ws" 5000
    $needPlayer = @($vmxList | Where-Object { -not $wsRes[$_].Ok -or -not $wsRes[$_].Raw })
    $plRes = if ($needPlayer.Count -gt 0) { Invoke-ParallelVmrunRead $vmrunExe $needPlayer "player" 4000 } else { @{} }

    foreach ($vmx in $vmxList) {
        $vmName = Get-VmxDisplayName $vmx
        $rawVal = if ($wsRes[$vmx].Raw) { $wsRes[$vmx].Raw } elseif ($plRes.ContainsKey($vmx)) { $plRes[$vmx].Raw } else { "" }
        $payload = Decode-GuestInfoPayload $rawVal
        $rows += (Build-FleetRow $vmName $vmx $payload)
    }
    $sortedRows = @($rows | Sort-Object SortKey, VmxPath)
    return ,$sortedRows
}

function Render-FleetTable($rows, [string]$vmrunExe, [int]$rfSec) {
    $rows = @($rows | Where-Object { $null -ne $_ })
    $W = 114
    $topBar = "+" + ("=" * ($W - 2)) + "+"
    $sepBar = "+" + ("-" * ($W - 2)) + "+"

    $totalVms   = @($rows).Count
    $onlineCnt  = @($rows | Where-Object { $_.State -eq "ONLINE" }).Count
    $waitCnt    = @($rows | Where-Object { $_.State -eq "WAIT-JS" }).Count
    $blockedCnt = @($rows | Where-Object { $_.State -in @("CUJO/SNI", "IP-BLK", "OFFLINE", "PROXY-DN", "STALE") }).Count
    $noDataCnt  = @($rows | Where-Object { $_.State -eq "NO-DATA" }).Count
    $sumEarned  = 0.0
    $sumBwMb    = 0.0
    foreach ($r in $rows) {
        $sumEarned += [double]$r.EarnedNum
        $sumBwMb   += [double]$r.BwMb
    }
    $sumBwStr = if ($sumBwMb -ge 1024) { "{0:N2} GB" -f ($sumBwMb / 1024) } else { "{0:N1} MB" -f $sumBwMb }

    if ($script:NEEDS_CLS) {
        try { Clear-Host } catch {}
        $script:NEEDS_CLS = $false
    } else {
        try { [Console]::SetCursorPosition(0, 0) } catch { try { Clear-Host } catch {} }
    }

    $lines = 0
    Write-Host $topBar -ForegroundColor Cyan; $lines++
    $hdr = "REA-EARNAPP MULTI-VM FLEET MONITOR $APP_VER  |  VMware GuestInfo Zero-Traffic  |  " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
    Write-Host ("| " + (Fit-Col $hdr ($W - 4)) + " |") -ForegroundColor Cyan; $lines++
    $sumLine = ("VMs: {0}  |  ONLINE: {1}  |  WAIT: {2}  |  DOWN/BLK: {3}  |  TOTAL EARNED: `${4:N4}  |  BW: {5}" -f $totalVms, $onlineCnt, $waitCnt, $blockedCnt, $sumEarned, $sumBwStr)
    Write-Host ("| " + (Fit-Col $sumLine ($W - 4)) + " |") -ForegroundColor Green; $lines++
    Write-Host $topBar -ForegroundColor Cyan; $lines++

    $colHdr = (Fit-Col "VM NAME" 15) + " " + (Fit-Col "STATE" 8) + " " + (Fit-Col "EGRESS IP" 15) + " " + (Fit-Col "ISP / GEO" 18) + " " + (Fit-Col "JSCID" 7) + " " + (Fit-Col "IP CHK" 7) + " " + (Fit-Col "LINKED" 12) + " " + (Fit-Col "EARNED" 9) + " " + (Fit-Col "BW" 6) + " " + (Fit-Col "AGE" 4)
    Write-Host ("| " + (Fit-Col $colHdr ($W - 4)) + " |") -ForegroundColor Yellow; $lines++
    Write-Host $sepBar -ForegroundColor DarkCyan; $lines++

    if ($totalVms -eq 0) {
        $msg = if (-not $vmrunExe -and -not $MockJsonPath) {
            "[!] vmrun.exe tidak ditemukan. Pastikan VMware Workstation/Player terinstall di PC Host ini."
        } else {
            "[*] Tidak ada VM berjalan yang terdeteksi (vmrun list kosong)."
        }
        Write-Host ("| " + (Fit-Col $msg ($W - 4)) + " |") -ForegroundColor Yellow; $lines++
    } else {
        foreach ($r in $rows) {
            Write-Host "| " -ForegroundColor Cyan -NoNewline
            Write-Host (Fit-Col $r.VmName 15) -ForegroundColor White -NoNewline
            Write-Host " " -NoNewline
            Write-Host (Fit-Col $r.State 8) -ForegroundColor $r.StateCol -NoNewline
            Write-Host " " -NoNewline
            Write-Host (Fit-Col $r.EgressIp 15) -ForegroundColor Cyan -NoNewline
            Write-Host " " -NoNewline
            Write-Host (Fit-Col $r.IspGeo 18) -ForegroundColor Gray -NoNewline
            Write-Host " " -NoNewline
            $jCol = if ($r.Jscid -match '^OK') { "Green" } elseif ($r.Jscid -in @('BLK', 'DOWN')) { "Red" } else { "Yellow" }
            Write-Host (Fit-Col $r.Jscid 7) -ForegroundColor $jCol -NoNewline
            Write-Host " " -NoNewline
            $iCol = if ($r.IpStatus -match '^CLEAN') { "Green" } elseif ($r.IpStatus -match '^BLOCKED') { "Red" } else { "DarkGray" }
            Write-Host (Fit-Col $r.IpStatus 7) -ForegroundColor $iCol -NoNewline
            Write-Host " " -NoNewline
            $lCol = if ($r.Linked -ne '-' -and $r.Linked -ne 'UNLINKED' -and $r.Linked -notmatch 'UNKNOWN|N/A') { "Green" } else { "Yellow" }
            Write-Host (Fit-Col $r.Linked 12) -ForegroundColor $lCol -NoNewline
            Write-Host " " -NoNewline
            Write-Host (Fit-Col $r.EarnedStr 9) -ForegroundColor Green -NoNewline
            Write-Host " " -NoNewline
            Write-Host (Fit-Col $r.BwStr 6) -ForegroundColor White -NoNewline
            Write-Host " " -NoNewline
            $ageCol = if ($r.AgeSec -ge 3600) { "DarkYellow" } elseif ($r.AgeSec -ge 900) { "Yellow" } else { "DarkGray" }
            Write-Host (Fit-Col $r.AgeStr 4) -ForegroundColor $ageCol -NoNewline
            Write-Host " |" -ForegroundColor Cyan
            $lines++
        }
    }

    Write-Host $sepBar -ForegroundColor DarkCyan; $lines++
    $rfTxt = if ($rfSec -gt 0) { "${rfSec}s" } else { "OFF" }
    $foot  = "Auto-Refresh: $rfTxt | [R] Refresh | [E] CSV | [A] Interval | [Q] Quit | OK*=SmartSNI"
    if ($noDataCnt -gt 0) { $foot += " (NO-DATA=$noDataCnt)" }
    Write-Host ("| " + (Fit-Col $foot ($W - 4)) + " |") -ForegroundColor Gray; $lines++
    Write-Host $topBar -ForegroundColor Cyan; $lines++

    if ($script:LAST_LINES -gt $lines) {
        $extra = $script:LAST_LINES - $lines
        for ($i = 0; $i -lt $extra; $i++) { Write-Host (" " * $W) }
    }
    $script:LAST_LINES = $lines
}

function Export-FleetCsv($rows, [string]$outFile) {
    $rows = @($rows | Where-Object { $null -ne $_ })
    $rows | Select-Object VmName, State, EgressIp, IspGeo, Jscid, SmartSni, IpStatus, Linked, EarnedNum, BwMb, RamStr, AgeStr, Proxy, ProxyScheme, ProxyDown, Uuid, Version, Alert |
        Export-Csv -Path $outFile -NoTypeInformation -Encoding UTF8
}

$vmrunExe = Find-VmrunExe
$rfCur    = if ($Interval -lt 0) { 0 } else { $Interval }

while ($true) {
    $rows = Collect-FleetRows $vmrunExe $MockJsonPath
    if ($ExportCsv) {
        Export-FleetCsv $rows $ExportCsv
        Write-Host "[+] Fleet CSV tersimpan: $ExportCsv ($($rows.Count) VM)" -ForegroundColor Green
    }
    Render-FleetTable $rows $vmrunExe $rfCur
    if ($Once) { break }

    $key = "AUTO_REFRESH"
    if ($rfCur -le 0) {
        $k = [Console]::ReadKey($true)
        $key = ([string]$k.KeyChar).ToUpper()
    } else {
        $deadline = (Get-Date).AddSeconds($rfCur)
        while ((Get-Date) -lt $deadline) {
            if ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                $key = ([string]$k.KeyChar).ToUpper()
                break
            }
            Start-Sleep -Milliseconds 150
        }
    }

    switch ($key) {
        "E" {
            $script:NEEDS_CLS = $true
            $csvName = "earnapp-fleet-$(Get-Date -Format 'yyyyMMdd-HHmmss').csv"
            $csvPath = Join-Path (Get-Location).Path $csvName
            Export-FleetCsv $rows $csvPath
            Write-Host "`n[+] Disimpan: $csvPath" -ForegroundColor Green
            Start-Sleep -Seconds 2
        }
        "A" {
            $script:NEEDS_CLS = $true
            $nv = (Read-Host "`nInterval refresh detik (10 / 30 / 60 / 120 / 0=OFF)").Trim()
            if ($nv -match '^\d+$') {
                $rfCur = [int]$nv
                if ($rfCur -gt 0 -and $rfCur -lt 5) { $rfCur = 5 }
            }
        }
        "Q" {
            Write-Host "`nKeluar dari Multi-VM Monitor." -ForegroundColor Cyan
            exit 0
        }
        default { continue }
    }
}
