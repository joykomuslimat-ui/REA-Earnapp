# REA-Earnapp — EarnApp Windows Full SOCKS5/HTTP Tunnel (Remote & Lokal) + Official `sdk-win` + Ultra-Light Fleet + SmartSNI (v5.6)

Solusi Windows one-liner penuh untuk menjalankan **EarnApp Windows resmi** (`luminati_net_updater_win_earnapp_com` / `net_updater32.exe` -> **UUID `sdk-win-...` asli, terdeteksi Windows, Online & Earning**) melalui **SOCKS5/HTTP proxy system-wide (WinTun + `tun2socks`)** baik **Proxy Remote Website (`host:port:user:pass`)** maupun **Proxy Lokal Desktop (`IP:PORT` No-Auth seperti LokiProxy Desktop, 922S5, PIA S5, ABCProxy, CherryProxy)**, lengkap dengan **Ultra-Light Fleet Mode (Zero-WMI + Auto-Headless ~120 MB RAM hemat/VM)**, **Zero-Popup Silent Install `/S`**, **fail-closed Kill-Switch (`DefaultOutboundAction=Block`, IPv4 + IPv6)**, **Dynamic SmartSNI Anti-xFi / Anti-CUJO Engine**, **Pro Console TUI (`ea-console`)**, **Host Multi-VM Fleet Monitor (`VM-MONITOR.bat`)**, **Host NOGUI Staggered Launcher (`FLEET-START-NOGUI.bat`)**, **Host Local Proxy Share Helper (`HOST-PROXY-SHARE.bat`)**, dan **VMware Safe Diet Optimizer (`DIET-VMX.bat`)**.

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
> - **Zero-Popup Silent Install & Zero-Dependency:** `gf1-win.ps1` mengunduh `win-install.ps1` terbaru, langsung menambahkan exclusion Windows Defender di awal Step 3, mengekstrak `bright_sdk_win.zip` secara instan, dan menginstall `earnapp-setup.exe /S` tanpa popup bahasa meski di HDD sibuk.
> - **Auto-Headless Default v5.6:** Setelah `UUID`, service `luminati_net_updater_win_earnapp_com`, & `JSCID` aktif, jendela GUI ungu `earnapp.exe` ditutup otomatis & autostart GUI dimatikan (**hemat ~120 MB RAM/VM**). Tambahkan `-KeepGui` (atau toggle menu `[5]->[F]` di `ea-console`) jika ingin tetap membuka GUI.
> - **Auto-Run 24/7 Setelah Reboot VM:** `EarnAppTunnel` dan `luminati_net_updater_win_earnapp_com` berjalan otomatis sebagai Windows Service (`Automatic`) dengan Kill-Switch fail-closed sejak detik ke-0.

---

## Yang Baru di v5.10 (`FLEET-WEB.bat` — 1-Klik Linked Clone Tanpa Buka VMware, VMware Fleet Monitor Pro UI, Auto-Diet, & Web CMD)
- **VMware Fleet Monitor Localhost (`FLEET-WEB.bat` / `fleet-web.py`, Python stdlib only, ~20 MB RAM)**:
  - Akses di `http://127.0.0.1:18787` (terkunci **localhost-only**, validasi `Host` header + CSRF token acak per sesi; kredensial Windows VM hanya disimpan di RAM proses — tidak pernah ditulis ke disk atau GitHub).
  - **1-Klik Linked Clone dari Website (`Clone` di baris VM induk & `+ Linked Clone` di toolbar)**: buat **1–10 Linked Clone sekaligus** langsung dari VM utama (mis. `win-1`) via `vmrun clone ... linked` tanpa pernah membuka aplikasi VMware Workstation — lengkap dengan saran nama urut otomatis (`win-2.6`, `win-2.7`, ...), Auto-Diet `.vmx` otomatis, opsi langsung `Start NOGUI`, dan auto-refresh tabel begitu selesai!
  - **Desain Pro Fokus Mesin VMware**: hapus kolom `Earned`, `Linked`, & kartu `Total Earned` agar fokus 100% pada kesehatan mesin VMware & tunnel (bar visual **Guest RAM**, bar **Host RAM / CPU / HDD Queue**, filter cepat `Semua / Running / Online / Bermasalah / Stopped` + pencarian VM/IP/ISP, serta tombol 1-klik **`Copy Setup Pass`**).
  - **Auto-Diet `.vmx` Otomatis (ON secara default)**: begitu ada VM baru (`STOPPED` & belum DIET) terdeteksi saat sync/refresh **maupun tepat sebelum `Start NOGUI`/`Start GUI`**, sistem otomatis menjalankan `diet-vmx.ps1` (matikan `.vmem`, GPU 3D, Audio, USB 2.0, CD-ROM, + RAM target default `768 MB`, auto-backup).
  - **Kontrol Instan & Web CMD Terminal**: tombol **`Off` / `Power Off`** instan (paralel 4 VM), tombol **`CMD`** interaktif di tiap baris VM (`CMD Admin` / `PowerShell`), tombol hijau **`Install`** 1-klik untuk VM baru (`0 KB` download dari `win-install.ps1` lokal + Full Non-GUI + Reboot), **Start `nogui` bertahap tanpa blokir RAM Safety Guard**, dan **1-Klik v5.6 + Non-GUI**.

## Yang Baru di v5.6 (Ultra-Light Fleet Mode 15+ VM, Zero-Popup `/S` Fix, & `FLEET-START-NOGUI.bat`)
- **Zero-Popup Silent Install `/S` untuk HDD Sibuk (`win-install.ps1` Step 3 & Step 8)**:
  - Menambahkan exclusion Windows Defender di **awal Step 3** (sebelum download & ekstrak `tun2socks.exe` / `wintun.dll` / `earnapp-setup.exe`).
  - Memperpanjang timeout silent install `/S` hingga **240 detik** + auto-retry `/S` diam-diam (menghapus fallback GUI tanpa `/S` yang sebelumnya memunculkan popup *Installer Language* saat HDD sedang padat).
- **Zero-WMI Supervisor & Pro Console (`write_supervisor.py` & `ea-console` v5.6)**:
  - Mengganti `Get-CimInstance Win32_OperatingSystem` & `Get-NetTCPConnection` dengan Win32 P/Invoke langsung (`GlobalMemoryStatusEx` + `GetExtendedTcpTable`) -> **0% beban `WmiPrvSE.exe`**, polling stabil naik `25s -> 60s` (>58% lebih hemat CPU/spawn proses), interval cek `is_ip_blocked` naik `120s -> 300s`, dan `[System.GC]::Collect()` berkala menjaga RAM supervisor tetap ramping.
- **Auto-Headless Mode Default (`AUTO_HEADLESS=1` — Hemat ~120 MB RAM per VM = ~1.8 GB untuk 15 VM!)**:
  - Otomatis menutup jendela GUI `earnapp.exe` begitu `net_updater32` + `JSCID` + `TCP_EST > 0` aktif (tetap bisa di-toggle kapan saja lewat `ea-console` menu `[5] -> [F]` atau flag `-KeepGui`).
  - Saat keluar dari `ea-console` (`Q`/`X`), QuickEdit CMD langsung dipulihkan otomatis agar klik-kanan paste di CMD kembali normal.
  - Supervisor v5.6 kini selalu menulis alasan pasti ke `proxy_down.txt` (`DNS_RESOLVE_FAIL`, `TUN2SOCKS_EXIT`, `WINTUN_NO_ADAPTER`, dll.) sehingga Step 7 tidak lagi menampilkan `(waiting)` tanpa keterangan.
- **PC Host Tool Baru: `FLEET-START-NOGUI.bat` / `fleet-manager.ps1` (v5.6)**:
  - Menyalakan VM VMware di background (**mode `nogui`**, tanpa 15 tab layar!) secara **bertahap dengan jeda aman (default 18 detik antar VM)** agar HDD tidak nge-freeze.
  - Dilengkapi **RAM Safety Guard** (otomatis berhenti/tanya jika sisa RAM fisik Host `< 1.2 GB`), **Shut Down halus (`soft`)**, **Buka 1 VM ke GUI**, cek `VM-MONITOR`, dan **1-klik tambah Folder VM ke Windows Defender Exclusion di PC Host**.
- **`DIET-VMX.bat` / `diet-vmx.ps1` v5.6**:
  - Mendukung parameter opsional `-RamMb 512` (atau `640`) untuk sekalian menurunkan RAM VM yang sedang mati secara aman dengan auto-backup.

## Fitur Unggulan dari v5.3 - v5.5 (Tetap Aktif & Disempurnakan)
- **Live Dead-Proxy Telemetry (`PROXY-DN` Merah & `STALE` Kuning Tua) + Parallel `VM-MONITOR.bat` (~1s untuk 15+ VM, baca `displayName` asli `.vmx`, natural sort)**.
- **Self-Healing Upgrade (`gf1-win.ps1`) & Auto-Restore Kill-Switch di `proxy-change`**.
- **Pre-Cache Direct BrightSDK (`bright_sdk_win.zip`) + Ekstrak Instan `< 1 detik` di Step 8**.
- **Full Support Proxy Lokal Desktop (`IP:PORT` No-Auth, On-Link Subnet Routing, Guard Anti-`127.0.0.1`, Opsional `http://`, & `HOST-PROXY-SHARE.bat`)**.
- **Dynamic SmartSNI Anti-xFi / Anti-CUJO Engine** (bypass blokir Comcast xFi `safebrowse.io` & Charter Spectrum `cujo.io` via `proxyjs.bright-sdk.com` secara otomatis & zero-leak).

---

## Perintah Global

### Di dalam VM (CMD / PowerShell — Run as Administrator)
| Perintah | Fungsi |
|---|---|
| `ea-console` | Dashboard Pro Console TUI v5.6 (Zero-WMI, box 78-kolom, cache `5/5`, `Proxy Alert`, SmartSNI, toggle Auto-Headless `[5]->[F]`, auto-restore QuickEdit saat keluar). |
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
| `FLEET-WEB.bat` / `fleet-web.py` | **Dashboard Website Localhost (`http://127.0.0.1:18787`, v5.7)** — kontrol penuh **0% GUI VMware** (Start NOGUI bertahap + HDD Queue auto-wait, Stop/Reboot, Diet `.vmx`, `proxy-change`, `Full Non-GUI / gui-off`, **Upgrade v5.6 lokal 0 KB download**, Auto-Link Cookie, New UUID, Custom CMD, Export CSV, & Defender Exclusion). |
| `FLEET-START-NOGUI.bat` / `fleet-manager.ps1` | Launcher Multi-VM `nogui` bertahap v5.6 (tanpa tab layar, jeda aman anti HDD freeze, RAM Safety Guard, soft shutdown, & 1-klik Defender Exclusion PC Host). |
| `VM-MONITOR.bat` / `vm-monitor.ps1` | Dashboard Multi-VM Fleet Monitor v5.6 paralel (baca `guestinfo.earnapp` semua VM ~1 detik, nama asli `.vmx` `displayName`, natural sort, deteksi `PROXY-DN` & `STALE`, guard `BW` minus -> `N/A`, export CSV). |
| `HOST-PROXY-SHARE.bat` / `host-proxy-share.ps1` | Helper PC Host v5.6 untuk membuka proxy desktop lokal (`LokiProxy Desktop`, `922S5`, `PIA S5`) ke VMware secara aman (scan IPv4 & dual-stack `[::]`, Firewall khusus LAN/VMware, & bridge `127.0.0.1`). |
| `DIET-VMX.bat` / `diet-vmx.ps1` | Optimizer `.vmx` aman v5.7.2 (matikan `.vmem`, GPU 3D, Audio, USB 2.0, ISO CD-ROM `sata`/`ide`/`scsi`, plus opsional `-RamMb 768` untuk 64-bit GUI / `-RamMb 512` khusus Non-GUI `gui-off`; otomatis skip VM running/suspended + auto-backup). |

---

## Sinkronisasi & Verifikasi Maintainer
```cmd
python -W error write_supervisor.py
```
