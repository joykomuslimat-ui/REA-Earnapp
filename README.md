# REA-Earnapp — EarnApp Windows Full SOCKS5/HTTP Tunnel (Remote & Lokal) + Official `sdk-win` + SmartSNI + Pro Console (v5.5)

Solusi Windows one-liner penuh untuk menjalankan **EarnApp Windows resmi** (`luminati_net_updater_win_earnapp_com` / `net_updater32.exe` -> **UUID `sdk-win-...` asli, terdeteksi Windows, Online & Earning**) melalui **SOCKS5/HTTP proxy system-wide (WinTun + `tun2socks`)** baik **Proxy Remote Website (`host:port:user:pass`)** maupun **Proxy Lokal Desktop (`IP:PORT` No-Auth seperti LokiProxy Desktop, 922S5, PIA S5, ABCProxy, CherryProxy)**, lengkap dengan **fail-closed Kill-Switch (`DefaultOutboundAction=Block`, IPv4 + IPv6)**, **Dynamic SmartSNI Anti-xFi / Anti-CUJO Engine**, **Smart Self-Heal**, **Pro Console TUI (`ea-console`)**, **Host Multi-VM Fleet Monitor (`vm-monitor.ps1`)**, **Host Local Proxy Share Helper (`HOST-PROXY-SHARE.bat`)**, dan **VMware Safe Diet Optimizer (`diet-vmx.ps1`)**.

---

## Cara Menjalankan (One-Liner Universal di CMD — Run as Administrator)

### 1. One-Liner Universal (100% Aman untuk VM Baru, Upgrade VM Jalan, maupun VM yang Proxy Lamanya Mati!)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $u='https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1'; function dl{ $r=''; try{ $r=curl.exe -4 -fsSL --retry 3 --retry-delay 2 --connect-timeout 10 --max-time 25 --noproxy '*' $u 2>&1 | Out-String; if($LASTEXITCODE -ne 0){ $script:e=$r.Trim(); $r='' } }catch{}; if(-not $r){ try{ $r=(New-Object Net.WebClient).DownloadString($u) }catch{ $script:e=$_.Exception.Message } }; $r }; $s=dl; if(-not $s -and ((Get-NetFirewallRule -Group EarnAppKillSwitch -EA 0) -or (Get-Service EarnAppTunnel -EA 0) -or ((Get-NetFirewallProfile -Profile Public -EA 0).DefaultOutboundAction -eq 'Block'))){ Write-Host '[*] Tunnel/Kill-Switch lama menghalangi update: stop EarnApp (tanpa leak) & buka akses...' -ForegroundColor Yellow; sc.exe config luminati_net_updater_win_earnapp_com start= demand >$null 2>&1; 'luminati_net_updater_win_earnapp_com','EarnAppSDK','EarnAppTunnel'|ForEach-Object{Stop-Service $_ -Force -EA 0}; Stop-Process -Name earnapp,net_updater32,distributed_compute_sdk,tun2socks -Force -EA 0; route delete 0.0.0.0 mask 128.0.0.0 >$null 2>&1; route delete 128.0.0.0 mask 128.0.0.0 >$null 2>&1; route delete 1.1.1.1 >$null 2>&1; route delete 8.8.8.8 >$null 2>&1; Set-NetFirewallProfile -Profile Domain,Public,Private -DefaultOutboundAction Allow -EA 0; Remove-NetFirewallRule -Group EarnAppKillSwitch -EA 0; Get-NetAdapter -EA 0|Where-Object{$_.Status -eq 'Up' -and $_.Name -ne 'EarnAppTun0'}|ForEach-Object{Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ResetServerAddresses -EA 0}; ipconfig /flushdns >$null 2>&1; Start-Sleep 2; $s=dl }; if($s){ iex $s } else { Write-Host ('[!] Gagal unduh installer: ' + $script:e) -ForegroundColor Red }"
```
*(One-liner ringkas khusus VM baru / proxy sedang aktif: `powershell -NoProfile -ExecutionPolicy Bypass -Command "curl.exe -4 -fsSL --noproxy '*' 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | Out-String | iex"`)*

### 2. Mode Cek Proxy Saja (`-CheckOnly` — tanpa ubah service/tunnel, exit code `0` layak / `2` bermasalah)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -CheckOnly -ProxyInput 'HOST:PORT:USER:PASS'"
```

### 3. Mode Full Otomatis + Auto-Link Akun (cocok untuk Multi-VM VMware)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -ProxyInput 'HOST:PORT:USER:PASS' -EarnAppToken 'FULL_COOKIE_HEADER' -DeviceName 'VM-01'"
```
> - **Zero-dependency:** `gf1-win.ps1` mengunduh `win-install.ps1` terbaru (auto-retry + self-healing upgrade unlock, tanpa Python) lalu mengunduh `nssm.exe`, `tun2socks.exe`, `wintun.dll`, `bright_sdk_win.zip`, serta installer resmi `earnapp-setup-<VER>.exe` sesuai arsitektur OS (**32-bit x86** atau **64-bit x64**) dengan validasi PE header.
> - **`-EarnAppToken`** menerima **Full Cookie Header** dari Chrome (**Cookie-Editor -> Export -> Header String**), JSON Cookie-Editor, atau token sesi. Cookie hanya dipakai di memori via stdin `curl -K -` dan **tidak pernah disimpan ke disk**.
> - **Auto-Run 24/7 Setelah Reboot VM:** `EarnAppTunnel` dan `luminati_net_updater_win_earnapp_com` terdaftar sebagai Windows Service `Automatic` (jalan otomatis saat boot Windows bahkan sebelum login user) dengan Kill-Switch fail-closed sejak detik ke-0.

---

## Yang Baru di v5.5 (Forensic Bug-Fix, Live Dead-Proxy Telemetry, Parallel Fleet Monitor, & Self-Healing Upgrade)
- **Live Offline / Dead-Proxy Telemetry ke `VM-MONITOR.bat` (`PROXY-DN` & `STALE`)**:
  - Supervisor v5.5 dan `ea-console` v5.5 kini langsung mempublikasikan status `tunnel="Down"` + alasan `proxy_down` ke `telemetry.json` & VMware `guestinfo.earnapp` saat proxy mati/expired (sambil tetap menjaga cache `earned`, `bw_mb`, `rate`, `egress_ip`, & `isp` terakhir).
  - `VM-MONITOR.bat` v5.5 langsung menandai VM yang proxy-nya mati sebagai **`PROXY-DN` (Merah)** (atau **`STALE` (Kuning Tua)** jika heartbeat berhenti >= 15 menit pada VM versi lama) — tidak ada lagi VM mati yang tampak `ONLINE` hijau berjam-jam!
- **Parallel Multi-VM Fleet Monitor (~1 Detik untuk 13+ VM) + Nama VM Asli `.vmx` (`displayName`) + Natural Sort**:
  - `vm-monitor.ps1` v5.5 membaca `guestinfo.earnapp` seluruh VM secara **paralel** dengan timeout per-proses 5 detik, membaca `displayName` asli dari `.vmx` (mis. `Clone of win-1.vmx` tampil sesuai nama di VMware `win-1.9`), dan mengurutkan daftar secara natural (`win-1.1` .. `win-1.9`, `win-1.10`, `win-1.13`).
- **Self-Healing Upgrade (`gf1-win.ps1` v5.5) & Auto-Restore Kill-Switch di `proxy-change`**:
  - `gf1-win.ps1` otomatis menghentikan EarnApp terlebih dahulu (0% kebocoran IP) lalu membuka akses unduh bila VM lama terkunci Kill-Switch pada proxy yang sudah mati.
  - `proxy-change` otomatis mengaktifkan kembali `ENABLE_KILL_SWITCH=1` bila sebelumnya dimatikan lewat `proxy-killswitch-disable`.
- **Reset UUID Total & Bebas Race Condition (`earnapp-new-node` v5.5 + `.maintenance` Lock)**:
  - Menambahkan `.maintenance` lock (auto-expire 150s) agar supervisor tidak menyalakan `net_updater32` di tengah reset, membersihkan `uuid` secara menyeluruh (`lum_sdk_install_id`, `BrightData\*\conf.json`, Registry `EarnApp`, `earnapp.settings`, `*jscid*`), serta mendukung input cookie interaktif untuk langsung auto-link UUID baru.
- **Dynamic PeerJS DNS + Dynamic EarnApp Version + Clean `/32` Route Hygiene**:
  - Resolusi DNS dinamis `proxyjs.bright-sdk.com` (dengan fallback IP AWS Global Accelerator), deteksi versi `earnapp.exe` otomatis dari file binary terpasang, pembersihan rute `/32` (`1.1.1.1`, `8.8.8.8`, IP proxy) tanpa sisa di seluruh skrip uninstall/disable/emergency, pemulihan autostart GUI saat kembali ke mode GUI (`gui-on`), deteksi socket dual-stack `[::]` di `host-proxy-share.ps1`, dan pemutusan auto-mount ISO CD-ROM semua bus (`sata`/`ide`/`scsi`) di `diet-vmx.ps1`.

## Fitur Unggulan dari v5.3 - v5.4 (Tetap Aktif & Disempurnakan)
- **Pre-Cache Direct BrightSDK (`bright_sdk_win.zip`) + Ekstrak Instan `< 1 detik` di Step 8** (hemat 22.7 MB kuota proxy/VM, bebas macet 480 detik).
- **Supervisor Tahan Lonjakan Trafik Residential (`$MAX_FAIL=4` + Fast HTTP Fallback)** & **`earnapp-link` Auto-Retry `5x10s` untuk Device Baru (`"not found"`)**.
- **Full Support Proxy Lokal Desktop (`IP:PORT` No-Auth, On-Link Subnet Routing, Guard Anti-`127.0.0.1`, Opsional `http://`, & `HOST-PROXY-SHARE.bat`)**.
- **Dynamic SmartSNI Anti-xFi / Anti-CUJO Engine** (bypass blokir Comcast xFi `safebrowse.io` & Charter Spectrum `cujo.io` via `proxyjs.bright-sdk.com` secara otomatis & zero-leak).

---

## Perintah Global

### Di dalam VM (CMD / PowerShell — Run as Administrator)
| Perintah | Fungsi |
|---|---|
| `ea-console` | Dashboard Pro Console TUI v5.5 (box 78-kolom, cache `5/5`, baris `Proxy Alert` live saat proxy mati, SmartSNI badge, refresh paralel, ISP, earning + rate, Force Self-Heal, & optimasi VM). |
| `proxy-change` | Ganti proxy Remote/Lokal (`IP:PORT`, `host:port:user:pass`, `socks5://`, `http://`) kapan saja (auto-restore Kill-Switch, auto-fix `127.0.0.1`, live reload + tes SmartSNI/Hosting/Blocked). |
| `earnapp-status` | Status detail `EarnAppTunnel`, `luminati_net_updater_win_earnapp_com`, `SmartSNI`, `TCP_EST`, `JSCID`, BrightData Events, DNS, Egress IP/ISP instan, Link, & Earning + Rate. |
| `earnapp-link` | Auto-link device `sdk-win-...` ke akun EarnApp lewat proxy aktif memakai Full Cookie Header / JSON Cookie-Editor (auto-retry device baru + opsional `-DeviceName "VM-01"`). |
| `earnapp-new-node` | Reset total UUID/JSCID (`conf.json` + Registry + `lum_sdk_install_id`) dengan `.maintenance` lock & buat UUID `sdk-win-...` baru lewat proxy aktif (+ prompt auto-link opsional). |
| `gui-off` / `gui-on` | Ganti shell Windows VM antara **Mode Non-GUI (`cmd.exe /k ea-console`)** hemat RAM dan **Desktop GUI (`explorer.exe` + autostart EarnApp GUI)**. |
| `proxy-killswitch-disable` | Darurat: matikan EarnApp (set startup `Manual`), bersihkan rute `/32` & SmartSNI hosts, & nonaktifkan kill-switch (konfirmasi `YES`). |
| `EMERGENCY-STOP.bat` | Klik kanan -> Run as Administrator untuk menghentikan seluruh tunnel & EarnApp, menghapus kill-switch/rute `/32`/TUN routes/SmartSNI hosts, dan memulihkan DNS. |

### Di PC Host VMware (Windows Host)
| File / Perintah | Fungsi |
|---|---|
| `VM-MONITOR.bat` / `vm-monitor.ps1` | Dashboard Multi-VM Fleet Monitor v5.5 paralel (baca `guestinfo.earnapp` semua VM ~1 detik, nama asli `.vmx` `displayName`, natural sort, deteksi `PROXY-DN` & `STALE`, export CSV). |
| `HOST-PROXY-SHARE.bat` / `host-proxy-share.ps1` | Helper PC Host v5.5 untuk membuka proxy desktop lokal (`LokiProxy Desktop`, `922S5`, `PIA S5`) ke VMware secara aman (scan IPv4 & dual-stack `[::]`, Firewall khusus LAN/VMware, & bridge `127.0.0.1`). |
| `DIET-VMX.bat` / `diet-vmx.ps1` | Optimizer `.vmx` aman v5.5 (matikan `.vmem` disk thrashing, GPU 3D, Audio, USB 2.0, & auto-mount ISO CD-ROM `sata`/`ide`/`scsi`; otomatis skip VM running/suspended + auto-backup). |

---

## Sinkronisasi & Verifikasi Maintainer
```cmd
python -W error write_supervisor.py
```
