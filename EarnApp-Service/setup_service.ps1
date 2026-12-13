# ============================================================
# EarnApp Lite Service Setup
# Jalankan sebagai Administrator!
# ============================================================
# Script ini:
# 1. Copy distributed_compute_sdk.exe ke lokasi permanen
# 2. Daftarkan sebagai Windows Service (autostart, no window)
# 3. Set environment variables yang diperlukan
# ============================================================

#Requires -RunAsAdministrator

param(
    [string]$UUID = "",
    [switch]$Install,
    [switch]$Uninstall,
    [switch]$Start,
    [switch]$Stop,
    [switch]$Status
)

$SERVICE_NAME    = "EarnAppSDK"
$SERVICE_DISPLAY = "EarnApp SDK Service"
$SERVICE_DESC    = "EarnApp distributed compute SDK - bandwidth sharing service"
$INSTALL_DIR     = "$env:LOCALAPPDATA\EarnApp"
$SDK_EXE         = "$INSTALL_DIR\distributed_compute_sdk.exe"
$DATA_DIR        = "$env:LOCALAPPDATA\EarnApp\data"
$LOG_DIR         = "$env:LOCALAPPDATA\EarnApp\logs"
$UUID_FILE       = "$INSTALL_DIR\uuid.txt"
$NSSM_PATH       = "$INSTALL_DIR\nssm.exe"

function Write-Step($msg) { Write-Host "[*] $msg" -ForegroundColor Cyan }
function Write-OK($msg)   { Write-Host "[+] $msg" -ForegroundColor Green }
function Write-Err($msg)  { Write-Host "[!] $msg" -ForegroundColor Red }

# ── Helpers ────────────────────────────────────────────────

function Get-OrCreate-UUID {
    if (Test-Path $UUID_FILE) {
        return (Get-Content $UUID_FILE).Trim()
    }
    $newUUID = "sdk-node-" + [System.Guid]::NewGuid().ToString("N")
    $newUUID | Set-Content $UUID_FILE
    return $newUUID
}

function Download-NSSM {
    # NSSM = Non-Sucking Service Manager, cara paling clean install exe sebagai service
    $nssmUrl = "https://nssm.cc/release/nssm-2.24.zip"
    $nssmZip = "$env:TEMP\nssm.zip"
    
    Write-Step "Downloading NSSM (service manager)..."
    try {
        Invoke-WebRequest -Uri $nssmUrl -OutFile $nssmZip -UseBasicParsing
        Expand-Archive -Path $nssmZip -DestinationPath "$env:TEMP\nssm_extract" -Force
        $nssmExe = Get-ChildItem "$env:TEMP\nssm_extract" -Recurse -Filter "nssm.exe" |
                   Where-Object { $_.FullName -match "win64" } |
                   Select-Object -First 1
        if ($nssmExe) {
            Copy-Item $nssmExe.FullName -Destination $NSSM_PATH -Force
            Write-OK "NSSM installed: $NSSM_PATH"
            return $true
        }
    } catch {
        Write-Err "NSSM download failed: $_"
    }
    return $false
}

# ── Install ────────────────────────────────────────────────

function Install-Service {
    # 1. Siapkan direktori
    Write-Step "Creating directories..."
    New-Item -ItemType Directory -Force -Path $INSTALL_DIR | Out-Null
    New-Item -ItemType Directory -Force -Path $DATA_DIR    | Out-Null
    New-Item -ItemType Directory -Force -Path $LOG_DIR     | Out-Null
    Write-OK "Directories created: $INSTALL_DIR"

    # 2. Copy SDK
    $sourceSDK = Join-Path $PSScriptRoot "distributed_compute_sdk.exe"
    if (-not (Test-Path $sourceSDK)) {
        # Coba dari folder extracted
        $sourceSDK = "e:\Project\REA-Earnapp\extracted\distributed_compute_sdk.exe"
    }
    if (-not (Test-Path $sourceSDK)) {
        Write-Err "distributed_compute_sdk.exe not found! Taruh di folder yang sama dengan script ini."
        exit 1
    }
    Write-Step "Copying SDK..."
    Copy-Item $sourceSDK -Destination $SDK_EXE -Force
    Write-OK "SDK copied: $SDK_EXE ($([Math]::Round((Get-Item $SDK_EXE).Length/1MB,1)) MB)"

    # 3. UUID
    if ($UUID) {
        $UUID | Set-Content $UUID_FILE
        Write-OK "UUID set: $UUID"
    } else {
        $deviceUUID = Get-OrCreate-UUID
        Write-OK "UUID: $deviceUUID"
    }
    $deviceUUID = (Get-Content $UUID_FILE).Trim()

    # 4. Download NSSM
    if (-not (Test-Path $NSSM_PATH)) {
        $ok = Download-NSSM
        if (-not $ok) {
            Write-Err "Falling back to sc.exe method (less control over stdout/stderr)"
            Install-Service-ScExe $deviceUUID
            return
        }
    }

    # 5. Daftarkan service via NSSM
    Write-Step "Registering Windows Service via NSSM..."

    # Hapus service lama kalau ada
    & $NSSM_PATH remove $SERVICE_NAME confirm 2>$null

    # Install service baru
    & $NSSM_PATH install $SERVICE_NAME $SDK_EXE
    & $NSSM_PATH set $SERVICE_NAME AppParameters "--uuid $deviceUUID --data-dir `"$DATA_DIR`""
    & $NSSM_PATH set $SERVICE_NAME DisplayName $SERVICE_DISPLAY
    & $NSSM_PATH set $SERVICE_NAME Description $SERVICE_DESC
    & $NSSM_PATH set $SERVICE_NAME Start SERVICE_AUTO_START
    & $NSSM_PATH set $SERVICE_NAME AppDirectory $INSTALL_DIR

    # Stdout/stderr ke log files
    & $NSSM_PATH set $SERVICE_NAME AppStdout "$LOG_DIR\sdk_stdout.log"
    & $NSSM_PATH set $SERVICE_NAME AppStderr "$LOG_DIR\sdk_stderr.log"
    & $NSSM_PATH set $SERVICE_NAME AppRotateFiles 1
    & $NSSM_PATH set $SERVICE_NAME AppRotateBytes 10485760  # 10MB rotate

    # Restart otomatis kalau crash
    & $NSSM_PATH set $SERVICE_NAME AppExit Default Restart
    & $NSSM_PATH set $SERVICE_NAME AppRestartDelay 5000

    # Environment variables — disable GPU/GenAI untuk mode ringan
    & $NSSM_PATH set $SERVICE_NAME AppEnvironmentExtra "DCMP_DATA_DIR=$DATA_DIR" "DCMP_GPU_BOOTSTRAP=0" "DCMP_GENAI_DIR=$DATA_DIR\genai"

    Write-OK "Service registered: $SERVICE_NAME"

    # 6. Start service
    Write-Step "Starting service..."
    & $NSSM_PATH start $SERVICE_NAME
    Start-Sleep -Seconds 2

    $svc = Get-Service -Name $SERVICE_NAME -ErrorAction SilentlyContinue
    if ($svc -and $svc.Status -eq "Running") {
        Write-OK "Service is RUNNING!"
    } else {
        Write-Err "Service tidak running. Cek log: $LOG_DIR"
    }

    Write-Summary $deviceUUID
}

function Install-Service-ScExe($deviceUUID) {
    # Fallback kalau NSSM gagal download - pakai sc.exe langsung
    # sc.exe tidak support stdout redirect, tapi masih bisa jalan
    Write-Step "Installing via sc.exe (fallback)..."

    sc.exe delete $SERVICE_NAME 2>$null
    
    $binPath = "`"$SDK_EXE`" --uuid $deviceUUID --data-dir `"$DATA_DIR`""
    sc.exe create $SERVICE_NAME binPath= $binPath `
        DisplayName= $SERVICE_DISPLAY `
        start= auto `
        obj= LocalSystem

    sc.exe description $SERVICE_NAME $SERVICE_DESC
    sc.exe failure $SERVICE_NAME reset= 60 actions= restart/5000/restart/10000/restart/30000
    sc.exe start $SERVICE_NAME

    Write-OK "Service created via sc.exe"
    Write-Summary $deviceUUID
}

function Write-Summary($uuid) {
    Write-Host ""
    Write-Host "================================================" -ForegroundColor Green
    Write-Host "  EarnApp SDK Service berhasil diinstall!" -ForegroundColor Green
    Write-Host "================================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "  UUID    : $uuid"
    Write-Host "  Service : $SERVICE_NAME"
    Write-Host "  Logs    : $LOG_DIR"
    Write-Host "  Data    : $DATA_DIR"
    Write-Host ""
    Write-Host "  Commands:"
    Write-Host "    Status : Get-Service $SERVICE_NAME"
    Write-Host "    Stop   : Stop-Service $SERVICE_NAME"
    Write-Host "    Start  : Start-Service $SERVICE_NAME"
    Write-Host "    Logs   : Get-Content `"$LOG_DIR\sdk_stdout.log`" -Tail 50"
    Write-Host ""
    Write-Host "  Tambahkan device UUID ke akun EarnApp:"
    Write-Host "  https://earnapp.com/dashboard -> Devices -> Add Device"
    Write-Host "  UUID: $uuid"
    Write-Host ""
}

# ── Uninstall ──────────────────────────────────────────────

function Uninstall-Service {
    Write-Step "Stopping service..."
    Stop-Service -Name $SERVICE_NAME -Force -ErrorAction SilentlyContinue

    if (Test-Path $NSSM_PATH) {
        Write-Step "Removing service via NSSM..."
        & $NSSM_PATH remove $SERVICE_NAME confirm
    } else {
        Write-Step "Removing service via sc.exe..."
        sc.exe delete $SERVICE_NAME
    }
    Write-OK "Service removed"
}

# ── Status ─────────────────────────────────────────────────

function Show-Status {
    $svc = Get-Service -Name $SERVICE_NAME -ErrorAction SilentlyContinue
    if (-not $svc) {
        Write-Err "Service '$SERVICE_NAME' tidak ditemukan (belum diinstall)"
        return
    }

    $color = if ($svc.Status -eq "Running") { "Green" } else { "Yellow" }
    Write-Host ""
    Write-Host "Service  : $SERVICE_NAME" -ForegroundColor $color
    Write-Host "Status   : $($svc.Status)" -ForegroundColor $color
    Write-Host "StartType: $($svc.StartType)"

    if (Test-Path $UUID_FILE) {
        Write-Host "UUID     : $(Get-Content $UUID_FILE)"
    }

    # RAM usage
    $proc = Get-Process -Name "distributed_compute_sdk" -ErrorAction SilentlyContinue
    if ($proc) {
        Write-Host "RAM      : $([Math]::Round($proc.WorkingSet/1MB,1)) MB"
        Write-Host "CPU Time : $([Math]::Round($proc.TotalProcessorTime.TotalSeconds,0))s"
        Write-Host "PID      : $($proc.Id)"
    }

    Write-Host ""
    if (Test-Path "$LOG_DIR\sdk_stdout.log") {
        Write-Host "--- Last 10 log lines ---" -ForegroundColor DarkGray
        Get-Content "$LOG_DIR\sdk_stdout.log" -Tail 10 -ErrorAction SilentlyContinue
    }
}

# ── Main ───────────────────────────────────────────────────

if ($Uninstall) {
    Uninstall-Service
} elseif ($Start) {
    Start-Service -Name $SERVICE_NAME
    Write-OK "Service started"
} elseif ($Stop) {
    Stop-Service -Name $SERVICE_NAME -Force
    Write-OK "Service stopped"
} elseif ($Status) {
    Show-Status
} else {
    # Default: install
    Install-Service
}
