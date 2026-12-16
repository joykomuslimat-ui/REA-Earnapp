# REA-Earnapp — EarnApp Windows Full SOCKS5 Tunnel + Official `sdk-win` + Pro Console (v5.1)

Solusi Windows one-liner penuh untuk menjalankan **EarnApp Windows resmi** (`luminati_net_updater_win_earnapp_com` / `net_updater32.exe` -> **UUID `sdk-win-...` asli, terdeteksi Windows, Online & Earning**) melalui **SOCKS5 proxy system-wide (WinTun + `tun2socks`)**, **fail-closed Kill-Switch (`DefaultOutboundAction=Block`, IPv4 + IPv6)**, **Pre-Flight Anti-CUJO AI**, **Smart Self-Heal**, **Pro Console TUI (`ea-console`)**, dan **Host Multi-VM Fleet Monitor (`vm-monitor.ps1`)**.

---

## Cara Menjalankan (One-Liner di CMD — Run as Administrator)

### 1. Mode Interaktif (diminta input proxy & cookie opsional)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | iex"
```

### 2. Mode Cek Proxy Saja (`-CheckOnly` — tanpa ubah service/tunnel, exit code `0` layak / `2` bermasalah)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -CheckOnly -ProxyInput 'HOST:PORT:USER:PASS'"
```

### 3. Mode Full Otomatis + Auto-Link Akun (cocok untuk Multi-VM VMware)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -ProxyInput 'HOST:PORT:USER:PASS' -EarnAppToken 'FULL_COOKIE_HEADER' -DeviceName 'VM-01'"
```
> - **Zero-dependency:** `gf1-win.ps1` mengunduh `win-install.ps1` terbaru langsung via `.NET WebClient` (`Cache-Control: no-cache`, tanpa Python) lalu meneruskan parameter CLI dan otomatis mengunduh `nssm.exe`, `tun2socks.exe`, `wintun.dll`, serta installer resmi `earnapp-setup-<VER>.exe` sesuai arsitektur OS (**32-bit x86** atau **64-bit x64**) dengan validasi PE header.
> - **`-EarnAppToken`** menerima **Full Cookie Header** dari Chrome (**Cookie-Editor -> Export -> Header String**), JSON Cookie-Editor, atau token sesi. Cookie hanya dipakai di memori via stdin `curl -K -` dan **tidak pernah disimpan ke disk**.
> - **Mode GUI vs Headless:** Secara default `earnapp.exe` dibiarkan berjalan **minimized di tray** agar status dashboard tetap Online. Tambahkan `-Headless` di akhir perintah jika ingin GUI ditutup otomatis & autostart GUI dimatikan setelah service bandwidth aktif, atau jalankan `gui-off` / menu `[5]` di `ea-console` untuk mode shell Non-GUI hemat RAM.

---

## Yang Baru di v5.1 (Termasuk Fitur Utama v5.0)
- **Fix Bug `-CheckOnly` & Pre-Flight Firewall Guard**: `Test-EarnAppProxyHealth` hanya memakai ulang IP rule firewall jika host & port cocok dengan `proxy.conf` aktif, serta memberi peringatan jelas jika Kill-Switch mengunci outbound saat menguji host/port proxy lain di VM yang sudah terinstall.
- **Fix Menu `[3] Force Self-Heal` di `ea-console`**: kini memakai single clean live-reload ke supervisor (tidak lagi double-restart atau menyalakan `net_updater32` sebelum `EarnAppTun0` naik) sambil memantau progress tunnel secara realtime.
- **Supervisor Adaptive Polling & Smart Self-Heal v5.1**:
  - Polling adaptif **`10s` (startup/recovery) / `25s` (stabil)** untuk menghemat ~60% request cek IP lewat proxy berkuota, dengan timer watchdog berbasis detik real.
  - Multi-exit safe pada cek `JSCID` (tidak false-positive restart jika `TCP_EST > 0`), fallback UUID otomatis dari `lum_sdk_install_id`, cache ISP/ASN/Geo per-IP (`egress_meta.json`), dan status awal telemetry `CHECKING` hingga cek `is_ip_blocked` pertama selesai.
  - Tetap mencakup Smart Self-Heal rotasi IP upstream, watchdog `JSCID` ber-backoff anti-CUJO + `peer_alert.txt`, dan auto-recovery `BLOCKED -> CLEAN`.
- **Upgrade Tampilan `ea-console` v5.1**:
  - Layout box **78 kolom fix (anti-wrap di CMD 80 kolom)**, refresh halus tanpa kedip (`SetCursorPosition`), dan fetch live **paralel `curl.exe`** agar UI tidak freeze saat refresh (default interval **60 detik**, bisa diatur di `[5]->[A]`).
  - Menampilkan **Badge Status Utama**, **ISP / ASN / Geo**, **Rate (`$/GB`)**, **RAM proses (`t2s` & `nu`)**, **Cache binary `4/4`**, **Earning + selisih sesi**, serta opsi `[5]->[E]` **Optimasi VM Non-GUI Hemat RAM** (mematikan service non-esensial sambil menjaga Windows Firewall `BFE`/`mpssvc` tetap aktif).
- **Host Multi-VM Fleet Monitor (`vm-monitor.ps1` / `VM-MONITOR.bat`)**: jalankan di **PC Host VMware** untuk melihat seluruh VM berjalan dalam 1 tabel live (Status, Egress IP, ISP/Geo, JSCID, IP Clean/Blocked, Linked, Earning tiap VM + **Total Earning semua VM**, dan export CSV) langsung dari `guestinfo.earnapp` (**0% trafik proxy, tembus Kill-Switch**).
- **Universal x86/x64 + Pre-Flight Anti-CUJO AI**: otomatis mendukung Windows 32-bit & 64-bit, mengecek tipe IP (Residential / Mobile / Hosting-DC), `is_ip_blocked`, dan tes `p.l-conn.net` terhadap Security Shield / CUJO AI (Charter-Spectrum, Comcast-Xfinity, Cox, Telus, Rogers, Sky, EE, Vodafone, dll.).

> Catatan jujur: tidak ada script yang bisa menembus blokir CUJO AI di router exit ISP. Online tidaknya node tetap bergantung pada IP exit yang bebas filter `p.l-conn.net`; v5.1 membantu mendeteksi lebih awal, memantau seluruh VM dari Host, dan pulih otomatis saat IP berganti.

---

## Alur Otomatis Installer (v5.1)
1. Memuat/meminta proxy SOCKS5 (`host:port`, `host:port:user:pass`, atau `socks5://user:pass@host:port`) dan opsional cookie EarnApp.
2. Membersihkan service lama, mengambil IP direct asli, mendeteksi sesi RDP admin (otomatis di-whitelist), dan menjalankan Pre-Flight Check proxy (IP type, `is_ip_blocked`, & PeerJS SNI `p.l-conn.net`).
3. Mengunduh `nssm`, `tun2socks`, `wintun`, dan installer resmi `earnapp-setup-<VER>.exe` **sebelum** kill-switch diaktifkan (memverifikasi PE header sesuai 32-bit/64-bit).
4. Mengaktifkan Windows Firewall **Fail-Closed Kill-Switch (IPv4 + IPv6)** & menyalakan `EarnAppTunnel`, lalu memverifikasi **`Egress IP != Direct IP`**.
5. Menginstall & menjalankan **EarnApp Windows resmi** (`earnapp.exe` + service `luminati_net_updater_win_earnapp_com`) **di dalam tunnel SOCKS5**, lalu membaca UUID **`sdk-win-<32hex>` asli**.
6. Jika cookie diberikan, langsung memanggil `rotate_xsrf` + `POST /dashboard/api/link_device` (+ opsional `PUT /edit_device/<uuid>`) **100% melalui tunnel proxy**.

---

## Perintah Global

### Di dalam VM (CMD / PowerShell — Run as Administrator)
| Perintah | Fungsi |
|---|---|
| `ea-console` | Dashboard Pro Console TUI v5.1 (box 78-kolom, refresh paralel, status badge, ISP, earning + rate, self-heal, & optimasi VM). |
| `proxy-change` | Ganti proxy SOCKS5 kapan saja (live reload + tes Anti-CUJO/Hosting/Blocked + restart service EarnApp, kill-switch tetap fail-closed). |
| `earnapp-status` | Status detail `EarnAppTunnel`, `luminati_net_updater_win_earnapp_com`, `TCP_EST`, `JSCID`, BrightData Events, DNS, Egress IP/ISP, Link, & Earning + Rate. |
| `earnapp-link` | Auto-link device `sdk-win-...` ke akun EarnApp lewat proxy aktif memakai Full Cookie Header / JSON Cookie-Editor (opsional `-DeviceName "VM-01"`). |
| `earnapp-new-node` | Reset `*jscid*` & buat UUID `sdk-win-...` baru lewat proxy aktif (opsional `-Token "..." -DeviceName "VM-01"`). |
| `gui-off` / `gui-on` | Ganti shell Windows VM antara **Mode Non-GUI (`cmd.exe /k ea-console`)** hemat RAM dan **Desktop GUI (`explorer.exe`)**. |
| `proxy-killswitch-disable` | Darurat: matikan EarnApp (set startup `Manual`) & nonaktifkan kill-switch (konfirmasi `YES`) agar internet direct aktif kembali. |
| `EMERGENCY-STOP.bat` | Klik kanan -> Run as Administrator untuk menghentikan seluruh tunnel & EarnApp, menghapus kill-switch/TUN routes, dan memulihkan DNS. |

### Di PC Host VMware (Windows Host)
| File / Perintah | Fungsi |
|---|---|
| `VM-MONITOR.bat` / `vm-monitor.ps1` | Dashboard Multi-VM Fleet Monitor live (baca `guestinfo.earnapp` semua VM lewat `vmrun.exe`, total earning semua VM, export CSV). |

---

## Sinkronisasi & Verifikasi Maintainer
```cmd
python -W error write_supervisor.py
python push_to_github.py
```
