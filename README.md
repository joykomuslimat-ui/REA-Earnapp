# REA-Earnapp — EarnApp Windows Full SOCKS5 Tunnel + Official `sdk-win` Headless + Auto-Link (v5.0)

Solusi Windows one-liner penuh (100% Zero-Click & Headless) untuk menjalankan **EarnApp Windows resmi** (`luminati_net_updater_win_earnapp_com` / `net_updater32.exe` → **UUID `sdk-win-...` asli, terdeteksi Windows, Online & Earning**) melalui **SOCKS5 proxy system-wide (WinTun + `tun2socks`)**, **fail-closed Kill-Switch (`DefaultOutboundAction=Block`, IPv4 + IPv6)**, **auto-link device langsung via Full Cookie Header**, dan **ganti proxy kapan saja** (`proxy-change`).

---

## Cara Menjalankan (One-Liner di CMD — Run as Administrator)

### 1. Mode Interaktif (diminta input proxy & token/cookie opsional)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | iex"
```

### 2. Mode Full Otomatis + Auto-Link Akun (cocok untuk Multi-VM VMware)
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -ProxyInput 'HOST:PORT:USER:PASS' -EarnAppToken 'OAUTH_REFRESH_TOKEN' -DeviceName 'VM-01'"
```
> - **Zero-dependency:** `gf1-win.ps1` mendekode payload secara native dengan `.NET GZipStream + Base64` (tanpa Python) dan otomatis mengunduh `nssm.exe`, `tun2socks.exe`, `wintun.dll`, serta installer resmi `earnapp-setup-<VER>.exe`.
> - **`-EarnAppToken`** menerima **Full Cookie Header** dari Chrome (**Cookie-Editor → Export → Header String**) atau `oauth-token` (`ya29...`). Cookie hanya dipakai di memori saat linking dan **tidak pernah disimpan ke disk**.
> - **Headless Default (Hemat ~150 MB RAM/VM):** Setelah service `luminati_net_updater_win_earnapp_com` aktif, GUI `earnapp.exe` otomatis ditutup & autostart GUI-nya dimatikan (gunakan `-KeepGui` jika tetap ingin jendela GUI terbuka).

---

## Yang Baru di v5.0
- **Universal x86/x64**: otomatis memilih `nssm` (win32/win64), `tun2socks` (386/amd64), `wintun` (x86/amd64) + validasi PE header, jadi jalan di Windows 32-bit hemat RAM.
- **Pre-Flight lebih lengkap** (sebelum install): tipe IP (Residential / Mobile / Hosting-Datacenter via ip-api), status `is_ip_blocked` EarnApp, tes `p.l-conn.net` (deteksi CUJO AI / Security Shield: Charter-Spectrum, Comcast-Xfinity, Cox, Telus, Rogers, Sky, EE, Vodafone, dll).
- **Mode cek saja** (tidak mengubah apa pun, exit code 0 = layak / 2 = bermasalah), cocok sebelum membeli / memasang proxy:
  ```cmd
  powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -CheckOnly -ProxyInput 'HOST:PORT:USER:PASS'"
  ```
- **Supervisor Smart Self-Heal**: restart bersih `net_updater32` saat IP egress berubah, watchdog `JSCID` kosong (dengan backoff, tidak spam restart saat IP memang diblokir router), pemulihan otomatis `BLOCKED -> CLEAN`, dan file `peer_alert.txt` yang tampil di `earnapp-status`.
- **`ea-console`**: dashboard TUI live (auto-refresh, 1 tombol): status tunnel, `JSCID`, IP egress, link akun, earning + selisih sesi, serta telemetri VMware GuestInfo (`guestinfo.earnapp`). `gui-off` / `gui-on` untuk mode Non-GUI hemat RAM.
- `earnapp-status` kini menampilkan Link akun, `is_ip_blocked`, dan earning 6 desimal (tanpa cookie).

> Catatan jujur: tidak ada script yang bisa menembus CUJO AI di router exit. Online tidaknya node bergantung pada IP exit yang bebas filter `p.l-conn.net`; v5.0 membantu mendeteksi lebih awal dan pulih otomatis.
---

## Alur Otomatis (v5.0)
1. Memuat/meminta proxy SOCKS5 (`host:port`, `host:port:user:pass`, atau `socks5://user:pass@host:port`) dan opsional token/cookie EarnApp.
2. Membersihkan service/UUID v1 lama (`EarnAppSDK` / `sdk-node-...`), mengambil IP direct asli, dan mendeteksi sesi RDP admin (otomatis di-whitelist).
3. Mengunduh `nssm`, `tun2socks`, `wintun`, dan installer resmi `earnapp-setup-<VER>.exe` **sebelum** kill-switch diaktifkan.
4. Mengaktifkan Windows Firewall **Fail-Closed Kill-Switch (IPv4 + IPv6)** & menyalakan `EarnAppTunnel`, lalu memverifikasi **`Egress IP != Direct IP`**.
5. Menginstall & menjalankan **EarnApp Windows resmi** (`earnapp.exe` + service `luminati_net_updater_win_earnapp_com`) **di dalam tunnel SOCKS5**, lalu membaca UUID **`sdk-win-<32hex>` asli** dari `net_updater32.exe.jscid`.
6. Jika token/cookie diberikan, langsung memanggil `rotate_xsrf` + `POST /dashboard/api/link_device` (+ opsional `PUT /edit_device/<uuid>`) **100% melalui tunnel proxy**.

---

## Perintah Global (CMD / PowerShell sebagai Administrator)

| Perintah | Fungsi |
|---|---|
| `ea-console` | Dashboard TUI live auto-refresh (status, JSCID, earning, telemetri VMware). |
| `proxy-change` | Ganti proxy SOCKS5 kapan saja (live reload + restart service EarnApp agar langsung reconnect ke IP baru, kill-switch tetap fail-closed). |
| `earnapp-status` | Cek status `EarnAppTunnel`, `luminati_net_updater_win_earnapp_com`, `tun2socks`, `net_updater32`, `EarnAppTun0`, Kill-Switch, Egress IP live, & UUID `sdk-win-...`. |
| `earnapp-link` | Auto-link device `sdk-win-...` ke akun EarnApp lewat proxy aktif memakai `oauth-refresh-token` atau Cookie (opsional `-DeviceName "VM-01"`). |
| `earnapp-new-node` | Reset `*jscid*` & buat UUID `sdk-win-...` baru lewat proxy aktif (opsional `-Token "..." -DeviceName "VM-01"`). |
| `proxy-killswitch-disable` | Darurat: hentikan EarnApp & nonaktifkan kill-switch (konfirmasi `YES`) agar koneksi direct aktif kembali. |
| `EMERGENCY-STOP.bat` | Klik kanan → Run as Administrator untuk menghentikan seluruh tunnel & EarnApp, menghapus kill-switch/TUN routes, dan memulihkan DNS. |

---

## Rebuild One-Liner Setelah Edit
```cmd
python write_supervisor.py
python build_payload.py --verify
```

