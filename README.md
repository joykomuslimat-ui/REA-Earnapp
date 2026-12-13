# REA-Earnapp — EarnApp Windows Full SOCKS5 Tunnel + Auto-Register SDK

Porting Windows lengkap (setara script Linux `gf1_decoded.sh`) untuk menjalankan **EarnApp Distributed Compute SDK** melalui koneksi **SOCKS5 proxy penuh (WinTun + `tun2socks`)**, **fail-closed Kill-Switch IPv4 + IPv6**, **auto-register node SDK baru via proxy**, dan **ganti proxy kapan saja** (`proxy-change`).

---

## Cara Menjalankan (One-Liner di CMD — Run as Administrator)

### 1. Jalankan Lokal (dari PC ini langsung — Tanpa Python)
Buka **Command Prompt (Run as Administrator)**, lalu paste satu perintah ini:
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -File "e:\Project\REA-Earnapp\gf1-win.ps1"
```
Ingin langsung membuat & mendaftarkan **SDK node UUID baru** dan meminta input proxy baru:
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -File "e:\Project\REA-Earnapp\gf1-win.ps1" -ForceReconfigure -NewNode
```

### 2. Jalankan Remote One-Liner (di PC Windows / VPS / VMware mana saja setelah upload ke GitHub)

**Mode Interaktif (diminta input proxy di layar):**
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1' | iex"
```

**Mode Full Otomatis (langsung lempar proxy tanpa ketik lagi — cocok untuk multi-VM VMware):**
```cmd
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; & ([scriptblock]::Create((iwr -useb 'https://raw.githubusercontent.com/joykomuslimat-ui/REA-Earnapp/main/gf1-win.ps1').Content)) -ProxyInput 'HOST:PORT:USER:PASS'"
```
> **Zero-dependency:** `gf1-win.ps1` mendekode payload secara native dengan `.NET GZipStream + Base64` (tidak butuh Python), otomatis mengunduh `nssm.exe`, `tun2socks.exe`, `wintun.dll`, serta otomatis mengunduh & mengekstrak `distributed_compute_sdk.exe` resmi dari BrightData jika belum ada di PC.

---

## Alur Otomatis Saat One-Liner Dijalankan
1. Meminta/memuat konfigurasi proxy SOCKS5 (`host:port`, `host:port:user:pass`, atau `socks5://user:pass@host:port`).
2. Mengambil IP asli (baseline) & mendeteksi sesi RDP admin (agar VPS Windows tidak putus RDP).
3. Menyiapkan seluruh binary (`nssm`, `tun2socks`, `wintun`, `distributed_compute_sdk.exe`) **sebelum** kill-switch diaktifkan.
4. Mengaktifkan Windows Firewall **Fail-Closed Kill-Switch (IPv4 + IPv6)** & menjalankan service `EarnAppTunnel`.
5. Memverifikasi tunnel SOCKS5 sampai **Egress IP terbukti berubah dari IP asli** (bila proxy mati, installer menunggu sambil memberi tahu untuk mengganti proxy via `proxy-change` di CMD Admin lain — tanpa membocorkan IP asli).
6. Membuat UUID `sdk-node-XXXX`, mendaftarkan perangkat ke `https://client.earnapp.com/install_device` **melalui proxy tunnel**, lalu menyalakan `EarnAppSDK` dan menampilkan link klaim `https://earnapp.com/r/<UUID>`.

---

## Perintah Global (CMD / PowerShell sebagai Administrator)

| Perintah | Fungsi |
|---|---|
| `proxy-change` | Ganti proxy SOCKS5 kapan saja jika proxy habis/mati (live reload + verifikasi realtime, kill-switch tetap fail-closed). Bisa juga `proxy-change "host:port:user:pass"`. |
| `earnapp-status` | Cek status service `EarnAppTunnel` & `EarnAppSDK`, adapter `EarnAppTun0`, kill-switch, Egress IP live, UUID, dan log terbaru. |
| `earnapp-new-node` | Buat & daftarkan UUID `sdk-node-...` baru via proxy aktif lalu restart `EarnAppSDK`. |
| `proxy-killswitch-disable` | Darurat: nonaktifkan kill-switch (konfirmasi `YES`) agar koneksi direct internet aktif kembali. |
| `EMERGENCY-STOP.bat` | Klik kanan → Run as Administrator untuk menghentikan seluruh tunnel/SDK, menghapus firewall kill-switch, menghapus TUN routes, dan memulihkan DNS (tanpa mematikan proses PowerShell lain). |

---

## Rebuild One-Liner Setelah Edit
Jika mengedit `write_supervisor.py` atau `win-install.ps1`:
```cmd
python write_supervisor.py
python build_payload.py --verify
```

## LiteEarnApp Dashboard
Dashboard desktop ringan di `LiteEarnApp\`:
```cmd
python LiteEarnApp\app.py
```
Build standalone `.exe`:
```cmd
python LiteEarnApp\build.py
```
