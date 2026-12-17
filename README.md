# REA-Earnapp — EarnApp Windows Full SOCKS5/HTTP Tunnel (Remote & Lokal) + Official `sdk-win` + SmartSNI + Pro Console (v5.4)

Solusi Windows one-liner penuh untuk menjalankan **EarnApp Windows resmi** (`luminati_net_updater_win_earnapp_com` / `net_updater32.exe` -> **UUID `sdk-win-...` asli, terdeteksi Windows, Online & Earning**) melalui **SOCKS5/HTTP proxy system-wide (WinTun + `tun2socks`)** baik **Proxy Remote Website (`host:port:user:pass`)** maupun **Proxy Lokal Desktop (`IP:PORT` No-Auth seperti LokiProxy Desktop, 922S5, PIA S5, ABCProxy, CherryProxy)**, lengkap dengan **fail-closed Kill-Switch (`DefaultOutboundAction=Block`, IPv4 + IPv6)**, **Dynamic SmartSNI Anti-xFi / Anti-CUJO Engine**, **Smart Self-Heal**, **Pro Console TUI (`ea-console`)**, **Host Multi-VM Fleet Monitor (`vm-monitor.ps1`)**, **Host Local Proxy Share Helper (`HOST-PROXY-SHARE.bat`)**, dan **VMware Safe Diet Optimizer (`diet-vmx.ps1`)**.

---

## Cara Menjalankan (One-Liner di CMD — Run as Administrator)

### 1. Mode Interaktif (diminta input proxy & cookie opsional — aman untuk VM baru maupun upgrade VM berjalan)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "curl.exe -4 -fsSL --noproxy '*' 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | Out-String | iex"
```
*(Alternatif bila `curl.exe` tidak tersedia di Windows lama: `powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | iex"`)*

### 2. Mode Cek Proxy Saja (`-CheckOnly` — tanpa ubah service/tunnel, exit code `0` layak / `2` bermasalah)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -CheckOnly -ProxyInput 'HOST:PORT:USER:PASS'"
```

### 3. Mode Full Otomatis + Auto-Link Akun (cocok untuk Multi-VM VMware)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -ProxyInput 'HOST:PORT:USER:PASS' -EarnAppToken 'FULL_COOKIE_HEADER' -DeviceName 'VM-01'"
```
> - **Zero-dependency:** `gf1-win.ps1` mengunduh `win-install.ps1` terbaru (auto-retry 3x + fallback `curl.exe`, tanpa Python) lalu mengunduh `nssm.exe`, `tun2socks.exe`, `wintun.dll`, serta installer resmi `earnapp-setup-<VER>.exe` sesuai arsitektur OS (**32-bit x86** atau **64-bit x64**) dengan validasi PE header.
> - **`-EarnAppToken`** menerima **Full Cookie Header** dari Chrome (**Cookie-Editor -> Export -> Header String**), JSON Cookie-Editor, atau token sesi. Cookie hanya dipakai di memori via stdin `curl -K -` dan **tidak pernah disimpan ke disk**.
> - **Mode GUI vs Headless:** Secara default `earnapp.exe` berjalan **minimized di tray**. Tambahkan `-Headless` untuk menutup GUI setelah service aktif, atau jalankan `gui-off` / menu `[5]->[C]` di `ea-console` untuk mode shell Non-GUI hemat RAM.

---

## Yang Baru di v5.4 (Resilient Tunnel, Instan BrightSDK, & Auto-Link Anti-Gagal)
- **Pre-Cache Direct BrightSDK (`bright_sdk_win.zip`) di Step 3 + Ekstrak Instan `< 1 detik` di Step 8**:
  - Mengunduh file statis `bright_sdk_win.zip` (22.7 MB) langsung dari BunnyCDN sebelum Kill-Switch (hemat 22.7 MB kuota proxy/VM, tetap 0% kebocoran IP), lalu memasang `lum_sdk.dll`, `lum_sdk32.dll`, & `net_updater32.exe` secara instan di Step 8 (+ otomatis exclude Windows Defender) — mengakhiri masalah macet 480 detik `menunggu lum_sdk selesai download`.
- **Supervisor Tahan Lonjakan Trafik Residential (`$MAX_FAIL=4` + Fast HTTP Fallback)**:
  - `Test-Proxy` (`6s/11s`) & `Check-Egress` (`6s/11s` + fallback ringan `http://api.ipify.org`) mencegah proxy residential yang sedikit lambat saat startup `net_updater32` memicu false-reconnect dan memutus proses instalasi/earning — sementara deteksi **IP Leak tetap instan (fail-closed seketika)**.
- **Auto-Link Tahan Kedip (`earnapp-link` v5.4)**:
  - Retry verifikasi tunnel hingga 30 detik (`6 x 5s`) + retry API `rotate_xsrf`/`user_data`/`link_device` 3x pada timeout sementara (tetap langsung batal jika terdeteksi kebocoran IP).
- **Pre-Flight `curl exit 97` Auto-Retry + Step 7/8 UI Rapi**:
  - Auto-retry `curl 97/28` lewat `socks5h://` + menampilkan detail error SOCKS5 asli; progress Step 7 dibatasi 78 kolom (1 baris rapi, tidak spam layar); Step 8 otomatis memperpanjang tunggu PeerJS hingga 90s saat `TCP_EST > 0` & tidak pernah lagi mencetak `curl exit -1`.

## Fitur Utama v5.3 (Proxy Lokal Desktop & Host Helper)
- **Full Support Proxy Lokal Desktop (`IP:PORT` No-Auth) & On-Link Subnet Routing**:
  - Mendukung penuh aplikasi proxy desktop di PC Host (**LokiProxy Desktop, 922S5, PIA S5, ABCProxy, CherryProxy**) dengan format **`IP:PORT`** tanpa username/password (mis. `192.168.x.1:60001` atau `192.168.1.8:60001`) maupun proxy remote website (`host:port:user:pass`) tanpa regresi sedikit pun.
  - **Fix On-Link Same-Subnet Routing (`Test-IpOnLocalSubnet` / `Get-LocalSubnetAdapter`)**: Saat VM terhubung ke proxy lokal pada subnet yang sama (VMware NAT ke IP Host VMnet8 `.1`, Bridged ke IP LAN Host, atau VM dual-NIC Host-Only), supervisor otomatis memakai rute **On-link** langsung (tidak memaksa `/32` via gateway) & mengikat `tun2socks --interface` ke adapter yang tepat.
  - **Guard Anti-Loopback (`127.0.0.1` / `localhost`) + Deteksi Otomatis IP Host VMware**: Installer & `proxy-change` otomatis menolak `127.0.0.1` (yang merujuk ke VM itu sendiri) dan menawarkan penggantian 1-klik ke IP Host VMware VMnet8 (`192.168.x.1:<port>`) yang terdeteksi otomatis.
  - **Opsional HTTP Proxy (`http://[user:pass@]host:port`)**: Mendukung `PROXY_SCHEME=socks5` (default) maupun `http` secara menyeluruh (Pre-Flight, Supervisor, `tun2socks`, `proxy-change`, `earnapp-status`, `ea-console`), 100% kompatibel mundur dengan `proxy.conf` lama.
  - **PC Host Helper 1-Klik (`HOST-PROXY-SHARE.bat` / `host-proxy-share.ps1`)**: Menampilkan IP VMnet8 & LAN PC Host, memindai port listening proxy desktop, membuka Windows Firewall PC Host **KHUSUS subnet LAN/VMware** (aman dari internet publik), dan menyediakan bridge `netsh portproxy` otomatis bila app proxy desktop terkunci di `127.0.0.1`.
  - **UI Polish**: Label `[Lokal/No-Auth]` / `[Lokal/HTTP]` di `ea-console` & `earnapp-status`, serta perbaikan footer `vm-monitor.ps1` v5.3 agar `(NO-DATA=N)` tidak pernah terpotong.

## Fitur Utama dari v5.2 (Tetap Aktif & Disempurnakan)
- **Dynamic SmartSNI Anti-xFi / Anti-CUJO Engine (Terobosan Utama!)**:
  - Secara otomatis memverifikasi SPKI sertifikat live `proxyjs.brdtnet.com` & `proxyjs.bright-sdk.com` terhadap `sdk_cert_pins.json` BrightData melalui tunnel aktif.
  - Saat sertifikat `proxyjs.brdtnet.com` tidak cocok dengan `sdk_cert_pins.json` sementara `proxyjs.bright-sdk.com` valid, SmartSNI otomatis menambahkan `127.0.0.1 proxyjs.brdtnet.com # EarnAppTunnel-SmartSNI` ke file `hosts` + membersihkan cache DNS `conf.json` sehingga strategi `01_direct` pada `net_updater32.exe` langsung terhubung ke **`proxyjs.bright-sdk.com`** — **menembus blokir Comcast xFi (`safebrowse.io`) & Charter Spectrum Security Shield (`cujo.io`) secara 100% legal, zero-leak, dan otomatis kembali `STANDBY` bila suatu saat BrightData memperbarui pin SPKI-nya!**
- **Multi-Domain PeerJS Pre-Flight & Watchdog (`proxyjs.bright-sdk.com` + `p.l-conn.net`)**:
  - Installer Pre-Flight, `-CheckOnly`, `proxy-change`, `earnapp-status`, dan supervisor kini menguji **kedua** domain PeerJS serta mengenali `safebrowse.io`. IP Comcast xFi / Charter Spectrum yang lolos `proxyjs.bright-sdk.com` langsung lulus sebagai **`OK via SmartSNI`** — tidak perlu membuang proxy harian yang masih bisa earning!
- **Stale `*.jscid` Hygiene & Deteksi IP Lama**:
  - File `*.jscid` lama (tanpa menyentuh `lum_sdk_install_id` / UUID) otomatis dibersihkan saat ganti proxy (`proxy-change`), rotasi IP upstream, reload, Force Self-Heal, dan instalasi ulang.
  - `earnapp-status`, `ea-console`, dan GuestInfo telemetry memverifikasi kesesuaian prefix IP pada `JSCID` (aman untuk multi-exit saat `TCP_EST > 0`) agar status tidak pernah false-positive `ONLINE` untuk IP lama.
- **Anti-Flicker Earnings Telemetry & Multi-IP Proxy Failover**:
  - `Publish-GuestInfoTelemetry` dan `ea-console` mempertahankan angka `earned`/`bw_mb`/`rate` terakhir untuk UUID yang sama bila `get_bw_stats` timeout sesaat (tidak lagi berkedip jadi `-` di `VM-MONITOR.bat`).
  - `Resolve-ProxyIPs` mendukung multi-IP DNS failover untuk host proxy SOCKS5.
  - Instalasi `luminati_net_updater_win_earnapp_com` di Step 8 dipicu lebih cepat begitu `net_updater32.exe` + `lum_sdk.dll` siap.
- **Host Tools Lengkap (`VM-MONITOR.bat` + `DIET-VMX.bat`)**:
  - `vm-monitor.ps1` v5.2 menampilkan indikator **`OK*`** untuk VM yang aktif via SmartSNI, warna `AGE` otomatis (`Yellow` >= 15m, `DarkYellow` >= 1h), dan kolom `SmartSni` di CSV export.
  - `diet-vmx.ps1` / `DIET-VMX.bat` v5.2 mengoptimalkan file `.vmx` VM yang sedang mati (`mainMem.useNamedFile=FALSE`, GPU 3D/VRAM/Audio/USB 2.0 OFF, backup otomatis, 100% aman untuk network/disk/UUID/VMware Tools) untuk memangkas beban disk & RAM Host VMware.
- **Cleanup Sempurna**: `EMERGENCY-STOP.bat` dan `proxy-killswitch-disable` otomatis melepas entry `# EarnAppTunnel-SmartSNI` dari `hosts` & membersihkan seluruh file state sementara.

---

## Alur Otomatis Installer (v5.4)
1. Memuat/meminta proxy (`IP:port` lokal No-Auth, `host:port:user:pass`, `socks5://...`, atau `http://...`) dengan deteksi otomatis IP Host VMware + guard anti-`127.0.0.1` dan opsional cookie EarnApp.
2. Membersihkan service lama, mengambil IP direct asli, mendeteksi sesi RDP admin (otomatis di-whitelist), dan menjalankan Pre-Flight Check Multi-Domain (IP type, `is_ip_blocked`, `proxyjs.bright-sdk.com`, & `p.l-conn.net`).
3. Mengunduh `nssm`, `tun2socks`, `wintun`, dan installer resmi `earnapp-setup-<VER>.exe` **sebelum** kill-switch diaktifkan (validasi PE header 32-bit/64-bit).
4. Mengaktifkan Windows Firewall **Fail-Closed Kill-Switch (IPv4 + IPv6)** & menyalakan `EarnAppTunnel`, lalu memverifikasi **`Egress IP != Direct IP`** serta mengaktifkan **SmartSNI Engine** sebelum `net_updater32.exe` berjalan.
5. Menginstall & menjalankan **EarnApp Windows resmi** (`earnapp.exe` + service `luminati_net_updater_win_earnapp_com`) **di dalam tunnel SOCKS5**, memverifikasi `UUID sdk-win-...` + `JSCID` segar.
6. Jika cookie diberikan, langsung memanggil `rotate_xsrf` + `POST /dashboard/api/link_device` (+ opsional `PUT /edit_device/<uuid>`) **100% melalui tunnel proxy**.

---

## Perintah Global

### Di dalam VM (CMD / PowerShell — Run as Administrator)
| Perintah | Fungsi |
|---|---|
| `ea-console` | Dashboard Pro Console TUI v5.4 (box 78-kolom, label `[Lokal/No-Auth]`/`[HTTP]`, SmartSNI badge, refresh paralel, ISP, earning + rate, Force Self-Heal, & optimasi VM). |
| `proxy-change` | Ganti proxy Remote/Lokal (`IP:PORT`, `host:port:user:pass`, `socks5://`, `http://`) kapan saja (auto-fix `127.0.0.1`, live reload + auto-clean stale JSCID + tes SmartSNI/Hosting/Blocked, kill-switch tetap fail-closed). |
| `earnapp-status` | Status detail `EarnAppTunnel`, `luminati_net_updater_win_earnapp_com`, `SmartSNI`, `TCP_EST`, `JSCID` (deteksi stale), BrightData Events, DNS, Egress IP/ISP, Link, & Earning + Rate. |
| `earnapp-link` | Auto-link device `sdk-win-...` ke akun EarnApp lewat proxy aktif memakai Full Cookie Header / JSON Cookie-Editor (opsional `-DeviceName "VM-01"`). |
| `earnapp-new-node` | Reset UUID/JSCID & buat UUID `sdk-win-...` baru lewat proxy aktif (opsional `-Token "..." -DeviceName "VM-01"`). |
| `gui-off` / `gui-on` | Ganti shell Windows VM antara **Mode Non-GUI (`cmd.exe /k ea-console`)** hemat RAM dan **Desktop GUI (`explorer.exe`)**. |
| `proxy-killswitch-disable` | Darurat: matikan EarnApp (set startup `Manual`), bersihkan SmartSNI hosts, & nonaktifkan kill-switch (konfirmasi `YES`). |
| `EMERGENCY-STOP.bat` | Klik kanan -> Run as Administrator untuk menghentikan seluruh tunnel & EarnApp, menghapus kill-switch/TUN routes/SmartSNI hosts, dan memulihkan DNS. |

### Di PC Host VMware (Windows Host)
| File / Perintah | Fungsi |
|---|---|
| `VM-MONITOR.bat` / `vm-monitor.ps1` | Dashboard Multi-VM Fleet Monitor v5.4 live (baca `guestinfo.earnapp` semua VM lewat `vmrun.exe`, indikator SmartSNI `OK*`, total earning semua VM, export CSV). |
| `HOST-PROXY-SHARE.bat` / `host-proxy-share.ps1` | Helper PC Host v5.4 untuk membuka proxy desktop lokal (`LokiProxy Desktop`, `922S5`, `PIA S5`) ke VMware secara aman (deteksi IP VMnet8/LAN, scan port, Firewall khusus LAN/VMware, & bridge `127.0.0.1`). |
| `DIET-VMX.bat` / `diet-vmx.ps1` | Optimizer `.vmx` aman v5.4 (matikan `.vmem` disk thrashing, GPU 3D, Audio, USB 2.0; otomatis skip VM running/suspended + auto-backup). |

---

## Sinkronisasi & Verifikasi Maintainer
```cmd
python -W error write_supervisor.py
python push_to_github.py
```
