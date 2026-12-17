# REA-Earnapp — EarnApp Windows Full SOCKS5 Tunnel + Official `sdk-win` + SmartSNI + Pro Console (v5.2)

Solusi Windows one-liner penuh untuk menjalankan **EarnApp Windows resmi** (`luminati_net_updater_win_earnapp_com` / `net_updater32.exe` -> **UUID `sdk-win-...` asli, terdeteksi Windows, Online & Earning**) melalui **SOCKS5 proxy system-wide (WinTun + `tun2socks`)**, **fail-closed Kill-Switch (`DefaultOutboundAction=Block`, IPv4 + IPv6)**, **Dynamic SmartSNI Anti-xFi / Anti-CUJO Engine**, **Smart Self-Heal**, **Pro Console TUI (`ea-console`)**, **Host Multi-VM Fleet Monitor (`vm-monitor.ps1`)**, dan **VMware Safe Diet Optimizer (`diet-vmx.ps1`)**.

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

## Yang Baru di v5.2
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

## Alur Otomatis Installer (v5.2)
1. Memuat/meminta proxy SOCKS5 (`host:port`, `host:port:user:pass`, atau `socks5://user:pass@host:port`) dan opsional cookie EarnApp.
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
| `ea-console` | Dashboard Pro Console TUI v5.2 (box 78-kolom, SmartSNI badge, refresh paralel, ISP, earning + rate, Force Self-Heal, & optimasi VM). |
| `proxy-change` | Ganti proxy SOCKS5 kapan saja (live reload + auto-clean stale JSCID + tes Multi-Domain SmartSNI/Hosting/Blocked, kill-switch tetap fail-closed). |
| `earnapp-status` | Status detail `EarnAppTunnel`, `luminati_net_updater_win_earnapp_com`, `SmartSNI`, `TCP_EST`, `JSCID` (deteksi stale), BrightData Events, DNS, Egress IP/ISP, Link, & Earning + Rate. |
| `earnapp-link` | Auto-link device `sdk-win-...` ke akun EarnApp lewat proxy aktif memakai Full Cookie Header / JSON Cookie-Editor (opsional `-DeviceName "VM-01"`). |
| `earnapp-new-node` | Reset UUID/JSCID & buat UUID `sdk-win-...` baru lewat proxy aktif (opsional `-Token "..." -DeviceName "VM-01"`). |
| `gui-off` / `gui-on` | Ganti shell Windows VM antara **Mode Non-GUI (`cmd.exe /k ea-console`)** hemat RAM dan **Desktop GUI (`explorer.exe`)**. |
| `proxy-killswitch-disable` | Darurat: matikan EarnApp (set startup `Manual`), bersihkan SmartSNI hosts, & nonaktifkan kill-switch (konfirmasi `YES`). |
| `EMERGENCY-STOP.bat` | Klik kanan -> Run as Administrator untuk menghentikan seluruh tunnel & EarnApp, menghapus kill-switch/TUN routes/SmartSNI hosts, dan memulihkan DNS. |

### Di PC Host VMware (Windows Host)
| File / Perintah | Fungsi |
|---|---|
| `VM-MONITOR.bat` / `vm-monitor.ps1` | Dashboard Multi-VM Fleet Monitor v5.2 live (baca `guestinfo.earnapp` semua VM lewat `vmrun.exe`, indikator SmartSNI `OK*`, total earning semua VM, export CSV). |
| `DIET-VMX.bat` / `diet-vmx.ps1` | Optimizer `.vmx` aman v5.2 (matikan `.vmem` disk thrashing, GPU 3D, Audio, USB 2.0; otomatis skip VM running/suspended + auto-backup). |

---

## Sinkronisasi & Verifikasi Maintainer
```cmd
python -W error write_supervisor.py
python push_to_github.py
```
