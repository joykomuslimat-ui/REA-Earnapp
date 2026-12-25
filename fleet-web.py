#!/usr/bin/env python3
"""
REA-EarnApp Fleet Control Localhost Web Dashboard (v5.7)
- Zero external dependencies (Python 3 stdlib only, ~20 MB RAM).
- Strict localhost-only binding (127.0.0.1), Host header validation, per-session CSRF token.
- Ephemeral guest credentials in RAM ONLY (never written to disk, logs, or API responses).
- Full No-GUI VMware control via vmrun.exe: staggered NOGUI start (HDD queue-aware + RAM guard),
  soft/hard stop, soft reboot, .vmx diet, Host Defender exclusion, CSV export, and remote
  inside-VM operations (proxy-change, status, Full Non-GUI gui-off + service diet, upgrade v5.6
  directly from local win-install.ps1 with 0 KB download, auto-link cookie, new UUID, custom CMD).
"""
import argparse
import base64
import concurrent.futures
import csv
import ctypes
import ctypes.wintypes
import hmac
import io
import json
import os
import re
import secrets
import shutil
import socket
import subprocess
import sys
import tempfile
import threading
import time
import urllib.parse
import uuid
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

APP_VER = "v5.10"
SCRIPT_DIR = Path(__file__).resolve().parent
WIN_INSTALL_LOCAL = SCRIPT_DIR / "win-install.ps1"
DIET_VMX_LOCAL = SCRIPT_DIR / "diet-vmx.ps1"
DEFAULT_VM_ROOT = r"E:\Virtual Machine"
DEFAULT_PORT = 18787
CSRF_TOKEN = secrets.token_urlsafe(24)

LOCK = threading.Lock()
AUTO_DIET_LOCK = threading.Lock()
AUTO_DIET_COOLDOWN = {}
STATE = {
    "vm_root": DEFAULT_VM_ROOT,
    "stagger_sec": 30,
    "max_hdd_queue": 6,
    "min_free_ram_mb": 0,
    "auto_diet": True,
    "auto_diet_ram_mb": 768,
    "guest_user": "",
    "guest_pass": "",
}
JOBS = {}
JOB_ORDER = []
MAX_JOBS = 25


class MEMORYSTATUSEX(ctypes.Structure):
    _fields_ = [
        ("dwLength", ctypes.wintypes.DWORD),
        ("dwMemoryLoad", ctypes.wintypes.DWORD),
        ("ullTotalPhys", ctypes.c_ulonglong),
        ("ullAvailPhys", ctypes.c_ulonglong),
        ("ullTotalPageFile", ctypes.c_ulonglong),
        ("ullAvailPageFile", ctypes.c_ulonglong),
        ("ullTotalVirtual", ctypes.c_ulonglong),
        ("ullAvailVirtual", ctypes.c_ulonglong),
        ("ullAvailExtendedVirtual", ctypes.c_ulonglong),
    ]


def get_host_ram_mb():
    try:
        m = MEMORYSTATUSEX()
        m.dwLength = ctypes.sizeof(MEMORYSTATUSEX)
        if ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m)):
            return (
                int(m.ullAvailPhys // 1048576),
                int(m.ullTotalPhys // 1048576),
                int(m.dwMemoryLoad),
            )
    except Exception:
        pass
    return (0, 0, 0)


def get_host_perf():
    free_mb, total_mb, used_pct = get_host_ram_mb()
    cpu_pct = 0.0
    hdd_queue = -1
    hdd_disk_pct = -1.0
    vm_root_drive = ""
    with LOCK:
        vr = STATE["vm_root"]
    if len(vr) >= 2 and vr[1] == ":":
        vm_root_drive = vr[0].upper() + ":"

    # Single fast PowerShell Get-Counter call (0% WMI) for CPU + PhysicalDisk Queue
    ps_cmd = (
        "$ErrorActionPreference='SilentlyContinue'; "
        "$cpu=(Get-Counter '\\Processor(_Total)\\% Processor Time').CounterSamples[0].CookedValue; "
        "$ds=Get-Counter '\\PhysicalDisk(*)\\Current Disk Queue Length','\\PhysicalDisk(*)\\% Disk Time'; "
        "$q=-1; $p=-1; "
        f"$drv='{vm_root_drive}'; "
        "foreach($s in $ds.CounterSamples){ "
        "  $inst=$s.InstanceName; "
        "  if($inst -eq '_total'){ continue }; "
        "  if($drv -and $inst -match ('(?i)'+[regex]::Escape($drv))){ "
        "    if($s.Path -match 'Queue Length'){ $q=[int][Math]::Round($s.CookedValue,0) } "
        "    if($s.Path -match '% Disk Time'){ $p=[Math]::Round($s.CookedValue,0) } "
        "  } "
        "}; "
        "if($q -lt 0){ foreach($s in $ds.CounterSamples){ if($s.InstanceName -eq '_total' -and $s.Path -match 'Queue Length'){ $q=[int][Math]::Round($s.CookedValue,0) } } }; "
        "Write-Output (\"CPU={0:N1}|Q={1}|P={2}\" -f $cpu,$q,$p)"
    )
    try:
        r = subprocess.run(
            ["powershell", "-NoProfile", "-Command", ps_cmd],
            capture_output=True,
            text=True,
            timeout=6,
            creationflags=0x08000000,
        )
        m = re.search(r"CPU=([\d.]+)\|Q=(-?\d+)\|P=(-?[\d.]+)", r.stdout)
        if m:
            cpu_pct = float(m.group(1))
            hdd_queue = int(m.group(2))
            hdd_disk_pct = float(m.group(3))
    except Exception:
        pass
    return {
        "ram_free_mb": free_mb,
        "ram_total_mb": total_mb,
        "ram_used_pct": used_pct,
        "cpu_pct": round(cpu_pct, 1),
        "hdd_drive": vm_root_drive or "DISK",
        "hdd_queue": hdd_queue,
        "hdd_disk_pct": round(hdd_disk_pct, 0),
    }


def get_hdd_queue_fast():
    return get_host_perf().get("hdd_queue", -1)


def find_vmrun_exe():
    candidates = [
        r"E:\vmware\vmrun.exe",
        r"C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe",
        r"C:\Program Files\VMware\VMware Workstation\vmrun.exe",
        r"C:\Program Files (x86)\VMware\VMware VIX\vmrun.exe",
        r"C:\Program Files\VMware\VMware VIX\vmrun.exe",
    ]
    try:
        import winreg
        for root_hive, sub in [
            (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\WOW6432Node\VMware, Inc.\VMware Workstation"),
            (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\VMware, Inc.\VMware Workstation"),
            (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\WOW6432Node\VMware, Inc.\VMware Player"),
            (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\VMware, Inc.\VMware Player"),
        ]:
            try:
                with winreg.OpenKey(root_hive, sub) as k:
                    val, _ = winreg.QueryValueEx(k, "InstallPath")
                    if val:
                        candidates.insert(0, os.path.join(val, "vmrun.exe"))
            except OSError:
                pass
    except Exception:
        pass
    for c in candidates:
        if c and os.path.isfile(c):
            return c
    which = shutil.which("vmrun.exe")
    return which or ""


VMRUN_EXE = find_vmrun_exe()


def natural_key(name):
    return re.sub(r"\d+", lambda m: m.group(0).zfill(10), (name or "").lower())


def read_vmx_info(vmx_path):
    base = Path(vmx_path).stem
    info = {"name": base, "ram_mb": 0, "diet_ok": False, "suspended": False}
    try:
        parent = Path(vmx_path).parent
        info["suspended"] = any(parent.glob("*.vmss"))
        with open(vmx_path, "r", encoding="utf-8", errors="ignore") as f:
            txt = f.read()
        m_dn = re.search(r'(?m)^\s*displayName\s*=\s*"([^"]+)"\s*$', txt)
        if m_dn:
            info["name"] = m_dn.group(1).strip()
        m_mem = re.search(r'(?m)^\s*memsize\s*=\s*"(\d+)"\s*$', txt)
        if m_mem:
            info["ram_mb"] = int(m_mem.group(1))
        info["diet_ok"] = bool(re.search(r'(?m)^\s*mainMem\.useNamedFile\s*=\s*"FALSE"\s*$', txt))
    except Exception:
        pass
    return info


def run_vmrun(args, timeout=15, host_type="ws", secret_mask=""):
    if not VMRUN_EXE:
        return (-1, "", "vmrun.exe not found on Host PC")
    cmd = [VMRUN_EXE, "-T", host_type] + list(args)
    try:
        r = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=timeout,
            creationflags=0x08000000,
        )
        out = (r.stdout or "").strip()
        err = (r.stderr or "").strip()
        if secret_mask:
            out = out.replace(secret_mask, "********")
            err = err.replace(secret_mask, "********")
        return (r.returncode, out, err)
    except subprocess.TimeoutExpired:
        return (-2, "", f"vmrun timeout after {timeout}s")
    except Exception as e:
        msg = str(e)
        if secret_mask:
            msg = msg.replace(secret_mask, "********")
        return (-3, "", msg)


def list_running_vmx():
    if not VMRUN_EXE:
        return set()
    try:
        r = subprocess.run(
            [VMRUN_EXE, "list"],
            capture_output=True,
            text=True,
            timeout=10,
            creationflags=0x08000000,
        )
        res = set()
        for ln in (r.stdout or "").splitlines():
            ln = ln.strip()
            if ln.lower().endswith(".vmx"):
                res.add(os.path.normcase(os.path.abspath(ln)))
        return res
    except Exception:
        return set()


def decode_guestinfo(raw_val):
    if not raw_val:
        return None
    s = raw_val.strip()
    if s.startswith("b64:"):
        try:
            raw_bytes = base64.b64decode(s[4:])
            return json.loads(raw_bytes.decode("utf-8", errors="replace"))
        except Exception:
            return None
    if s.startswith("{"):
        try:
            return json.loads(s)
        except Exception:
            return None
    return None


def format_age(ts_val):
    try:
        ts = int(ts_val)
    except Exception:
        return ("-", -1)
    dt = max(0, int(time.time()) - ts)
    if dt < 60:
        return (f"{dt}s", dt)
    if dt < 3600:
        return (f"{dt // 60}m", dt)
    return (f"{dt // 3600}h", dt)


def mask_proxy_secret(raw_proxy):
    if not raw_proxy:
        return ""
    s = raw_proxy.strip()
    if "://" in s and "@" in s:
        scheme, rest = s.split("://", 1)
        creds, host = rest.rsplit("@", 1)
        user = creds.split(":", 1)[0]
        return f"{scheme}://{user}:********@{host}"
    parts = s.split(":")
    if len(parts) >= 4:
        return f"{parts[0]}:{parts[1]}:{parts[2]}:********"
    return s


def discover_fleet_vmx():
    with LOCK:
        vm_root = STATE["vm_root"]
    if not vm_root or not os.path.isdir(vm_root):
        return []
    found = []
    for root, _, files in os.walk(vm_root):
        for fn in files:
            if fn.lower().endswith(".vmx"):
                full = os.path.abspath(os.path.join(root, fn))
                info = read_vmx_info(full)
                found.append((full, info))
    found.sort(key=lambda x: (natural_key(x[1]["name"]), x[0].lower()))
    return found


def build_vm_row(vmx_path, info, is_running, data):
    name = info["name"]
    exclude_def = bool(re.search(r"(?i)rusak|broken|corrupt|template|base-clean", name))
    row = {
        "vm_id": os.path.normcase(os.path.abspath(vmx_path)),
        "vmx_path": vmx_path,
        "name": name,
        "power": "RUNNING" if is_running else ("SUSPENDED" if info["suspended"] else "STOPPED"),
        "ram_mb": info["ram_mb"],
        "diet_ok": info["diet_ok"],
        "exclude_default": exclude_def,
        "state": "STOPPED" if not is_running else "NO-DATA",
        "egress_ip": "-",
        "isp": "-",
        "country": "",
        "jscid": "-",
        "tcp_est": 0,
        "smartsni": False,
        "ip_status": "-",
        "linked": "-",
        "earned": 0.0,
        "earned_str": "-",
        "bw_mb": None,
        "bw_str": "-",
        "guest_ram": "-",
        "guest_ram_free_mb": None,
        "guest_ram_total_mb": None,
        "version": "-",
        "age_str": "-",
        "age_sec": -1,
        "proxy": "-",
        "proxy_down": "",
        "peer_alert": "",
        "uuid": "",
    }
    if not is_running or not data:
        return row

    row["version"] = str(data.get("v") or "-")
    row["egress_ip"] = str(data.get("egress_ip") or "-")
    row["isp"] = str(data.get("isp") or "-")
    row["country"] = str(data.get("country") or "")
    row["proxy"] = str(data.get("proxy") or "-")
    row["proxy_down"] = str(data.get("proxy_down") or "")
    row["peer_alert"] = str(data.get("peer_alert") or "")
    row["uuid"] = str(data.get("uuid") or "")
    row["smartsni"] = bool(data.get("smartsni") is True)
    try:
        row["tcp_est"] = int(data.get("tcp_est") or 0)
    except Exception:
        row["tcp_est"] = 0

    age_str, age_sec = format_age(data.get("ts"))
    row["age_str"] = age_str
    row["age_sec"] = age_sec

    jscid_ok = data.get("jscid_ready") is True
    mark = "*" if row["smartsni"] else ""
    if jscid_ok:
        row["jscid"] = f"OK{mark}({row['tcp_est']})"
    elif row["peer_alert"]:
        row["jscid"] = "BLK"
    else:
        row["jscid"] = "WAIT"

    ip_st = str(data.get("ip_status") or "-")
    if ip_st.upper().startswith("CLEAN"):
        ip_st = "CLEAN"
    elif ip_st.upper().startswith("BLOCKED"):
        ip_st = "BLOCKED"
    elif ip_st.upper().startswith("CHECKING"):
        ip_st = "CHECK"
    row["ip_status"] = ip_st

    lk = str(data.get("linked") or "-")
    m_lk = re.match(r"^LINKED\s*\(([^)]+)\)", lk)
    if m_lk:
        row["linked"] = m_lk.group(1)
    elif lk.upper().startswith("LINKED"):
        row["linked"] = "LINKED"
    elif re.search(r"(?i)belum|unlink", lk):
        row["linked"] = "UNLINKED"
    else:
        row["linked"] = lk

    if data.get("earned") is not None and str(data.get("earned")) != "":
        try:
            row["earned"] = float(data["earned"])
            row["earned_str"] = f"${row['earned']:.4f}"
        except Exception:
            pass

    if data.get("bw_mb") is not None and str(data.get("bw_mb")) != "":
        try:
            bv = float(data["bw_mb"])
            if bv >= 0:
                row["bw_mb"] = bv
                row["bw_str"] = f"{bv / 1024:.2f}G" if bv >= 1024 else f"{bv:.1f}M"
            else:
                row["bw_mb"] = None
                row["bw_str"] = "N/A"
        except Exception:
            pass

    try:
        rf = int(data.get("ram_free_mb") or 0)
        rt = int(data.get("ram_total_mb") or 0)
        if rt > 0:
            row["guest_ram"] = f"{rf}/{rt}M"
            row["guest_ram_free_mb"] = rf
            row["guest_ram_total_mb"] = rt
    except Exception:
        pass

    tun_run = str(data.get("tunnel") or "") == "Running"
    bw_run = str(data.get("bw_svc") or "") == "Running"
    if row["proxy_down"] or not tun_run:
        row["state"] = "PROXY-DN" if row["proxy_down"] else "OFFLINE"
        row["jscid"] = "DOWN"
    elif row["peer_alert"]:
        row["state"] = "CUJO/SNI"
    elif ip_st.startswith("BLOCKED"):
        row["state"] = "IP-BLK"
    elif age_sec >= 900:
        row["state"] = "STALE"
    elif bw_run and jscid_ok:
        row["state"] = "ONLINE"
    else:
        row["state"] = "WAIT-JS"
    return row


def read_guestvar_single(vmx_path):
    rc, out, _ = run_vmrun(["readVariable", vmx_path, "guestVar", "earnapp"], timeout=6, host_type="ws")
    if rc != 0 or not out:
        rc2, out2, _ = run_vmrun(["readVariable", vmx_path, "guestVar", "earnapp"], timeout=4, host_type="player")
        if rc2 == 0 and out2:
            return decode_guestinfo(out2)
        return None
    return decode_guestinfo(out)


def collect_fleet_snapshot():
    discovered = discover_fleet_vmx()
    running_set = list_running_vmx()
    running_paths = [p for p, _ in discovered if os.path.normcase(os.path.abspath(p)) in running_set]

    payload_map = {}
    if running_paths:
        max_w = min(12, max(2, len(running_paths)))
        with concurrent.futures.ThreadPoolExecutor(max_workers=max_w) as ex:
            futs = {ex.submit(read_guestvar_single, p): p for p in running_paths}
            for fut in concurrent.futures.as_completed(futs):
                p = futs[fut]
                try:
                    payload_map[os.path.normcase(os.path.abspath(p))] = fut.result()
                except Exception:
                    payload_map[os.path.normcase(os.path.abspath(p))] = None

    rows = []
    for p, info in discovered:
        norm = os.path.normcase(os.path.abspath(p))
        is_run = norm in running_set
        rows.append(build_vm_row(p, info, is_run, payload_map.get(norm)))

    summary = {
        "total": len(rows),
        "running": sum(1 for r in rows if r["power"] == "RUNNING"),
        "online": sum(1 for r in rows if r["state"] == "ONLINE"),
        "wait": sum(1 for r in rows if r["state"] in ("WAIT-JS", "STALE")),
        "down_blk": sum(1 for r in rows if r["state"] in ("PROXY-DN", "OFFLINE", "CUJO/SNI", "IP-BLK")),
        "no_data": sum(1 for r in rows if r["state"] == "NO-DATA"),
        "total_earned": round(sum(r["earned"] for r in rows), 4),
    }
    host_perf = get_host_perf()
    with LOCK:
        auth_set = bool(STATE["guest_user"])
        auth_user = STATE["guest_user"] if auth_set else ""
        cfg = {
            "vm_root": STATE["vm_root"],
            "stagger_sec": STATE["stagger_sec"],
            "max_hdd_queue": STATE["max_hdd_queue"],
            "min_free_ram_mb": STATE["min_free_ram_mb"],
            "auto_diet": bool(STATE["auto_diet"]),
            "auto_diet_ram_mb": int(STATE["auto_diet_ram_mb"]),
            "auth_set": auth_set,
            "auth_user": auth_user,
            "vmrun_ok": bool(VMRUN_EXE),
            "win_install_ok": WIN_INSTALL_LOCAL.is_file(),
        }
    maybe_trigger_auto_diet(rows)
    return {
        "version": APP_VER,
        "ts": int(time.time()),
        "ts_str": time.strftime("%Y-%m-%d %H:%M:%S"),
        "summary": summary,
        "host": host_perf,
        "config": cfg,
        "vms": rows,
    }


def resolve_allowed_vmx(vm_ids):
    discovered = discover_fleet_vmx()
    by_id = {os.path.normcase(os.path.abspath(p)): (p, info) for p, info in discovered}
    selected = []
    for vid in vm_ids:
        key = os.path.normcase(os.path.abspath(vid)) if vid else ""
        if key in by_id:
            selected.append(by_id[key])
    return selected


def create_job(title):
    jid = uuid.uuid4().hex[:10]
    with LOCK:
        JOBS[jid] = {
            "id": jid,
            "title": title,
            "status": "running",
            "started": time.strftime("%H:%M:%S"),
            "finished": "",
            "logs": [],
        }
        JOB_ORDER.insert(0, jid)
        while len(JOB_ORDER) > MAX_JOBS:
            old_id = JOB_ORDER.pop()
            JOBS.pop(old_id, None)
    return jid


def job_log(jid, msg):
    line = f"[{time.strftime('%H:%M:%S')}] {msg}"
    with LOCK:
        if jid in JOBS:
            JOBS[jid]["logs"].append(line)
            if len(JOBS[jid]["logs"]) > 500:
                JOBS[jid]["logs"] = JOBS[jid]["logs"][-500:]


def job_finish(jid, status="done"):
    with LOCK:
        if jid in JOBS:
            JOBS[jid]["status"] = status
            JOBS[jid]["finished"] = time.strftime("%H:%M:%S")


def get_guest_creds():
    with LOCK:
        return (STATE["guest_user"], STATE["guest_pass"])


def run_guest_ps(vmx_path, vm_name, ps_body, timeout_sec=120, extra_files=None, secret_mask="", jid=None):
    gu, gp = get_guest_creds()
    if not gu:
        return (False, "Guest credentials belum diisi! Isi Guest User (dan Password bila ada) di panel atas dulu.")

    tag = uuid.uuid4().hex[:8]
    g_script = rf"C:\Windows\Temp\reafw_{tag}.ps1"
    g_out = rf"C:\Windows\Temp\reafw_{tag}.out.txt"
    h_script_fd, h_script = tempfile.mkstemp(prefix=f"reafw_{tag}_", suffix=".ps1")
    h_out = os.path.join(tempfile.gettempdir(), f"reafw_{tag}_out.txt")
    uploaded_extras = []

    wrapper = (
        "$ErrorActionPreference = 'Continue'\n"
        "$ProgressPreference = 'SilentlyContinue'\n"
        f"$__out = '{g_out}'\n"
        "try {\n"
        "  $__res = & {\n"
        + ps_body
        + "\n  } 2>&1 | Out-String -Width 180\n"
        "  [System.IO.File]::WriteAllText($__out, $__res, (New-Object System.Text.UTF8Encoding($false)))\n"
        "} catch {\n"
        "  [System.IO.File]::WriteAllText($__out, ('[ERROR] ' + $_.ToString()), (New-Object System.Text.UTF8Encoding($false)))\n"
        "} finally {\n"
        f"  Remove-Item -Path '{g_script}' -Force -EA SilentlyContinue\n"
        "}\n"
    )
    try:
        with os.fdopen(h_script_fd, "w", encoding="utf-8", newline="\r\n") as f:
            f.write(wrapper)

        if extra_files:
            for h_src, g_dst in extra_files:
                rc_up, out_up, err_up = run_vmrun(
                    ["-gu", gu, "-gp", gp, "copyFileFromHostToGuest", vmx_path, h_src, g_dst],
                    timeout=90,
                    secret_mask=gp,
                )
                if rc_up != 0:
                    return (False, f"Gagal upload file ke {vm_name}: {err_up or out_up}")
                uploaded_extras.append(g_dst)

        rc, out, err = run_vmrun(
            ["-gu", gu, "-gp", gp, "copyFileFromHostToGuest", vmx_path, h_script, g_script],
            timeout=30,
            secret_mask=gp,
        )
        if rc != 0:
            hint = ""
            if re.search(r"(?i)invalid user|authentication|login", err + out):
                hint = " (Cek Guest User/Pass Windows VM. Bila password kosong ditolak Windows, set dulu via 'net user Admin 1234' di CMD VM!)"
            return (False, f"Gagal upload script ke {vm_name}: {err or out}{hint}")

        if jid:
            job_log(jid, f"  [{vm_name}] Menjalankan perintah di dalam VM...")
        rc2, out2, err2 = run_vmrun(
            [
                "-gu", gu, "-gp", gp, "runProgramInGuest", vmx_path,
                r"C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe",
                "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", g_script,
            ],
            timeout=timeout_sec,
            secret_mask=gp,
        )
        output_text = ""
        rc3, _, _ = run_vmrun(
            ["-gu", gu, "-gp", gp, "copyFileFromGuestToHost", vmx_path, g_out, h_out],
            timeout=25,
            secret_mask=gp,
        )
        if rc3 == 0 and os.path.isfile(h_out):
            output_text = Path(h_out).read_text(encoding="utf-8", errors="replace").strip()

        # Best-effort delete guest output & any leftover uploaded files
        run_vmrun(["-gu", gu, "-gp", gp, "deleteFileInGuest", vmx_path, g_out], timeout=10, secret_mask=gp)
        for g_extra in uploaded_extras:
            run_vmrun(["-gu", gu, "-gp", gp, "deleteFileInGuest", vmx_path, g_extra], timeout=10, secret_mask=gp)

        if secret_mask and output_text:
            output_text = output_text.replace(secret_mask, "********")
        if gp and output_text:
            output_text = output_text.replace(gp, "********")

        if rc2 != 0 and not output_text:
            return (False, f"vmrun error ({rc2}): {err2 or out2}")
        return (rc2 == 0 or bool(output_text), output_text or "(Selesai tanpa output)")
    finally:
        for p in (h_script, h_out):
            try:
                if os.path.isfile(p):
                    os.remove(p)
            except OSError:
                pass


def run_diet_single(vmx_path, ram_mb):
    if not DIET_VMX_LOCAL.is_file():
        return (False, [f"[X] diet-vmx.ps1 tidak ditemukan di {DIET_VMX_LOCAL}"])
    cmd = ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(DIET_VMX_LOCAL), "-SingleVmx", vmx_path]
    if ram_mb and ram_mb >= 512:
        cmd += ["-RamMb", str(ram_mb)]
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=30, creationflags=0x08000000)
        lines = [ln.strip() for ln in (r.stdout or "").splitlines() if ln.strip() and not ln.startswith("===") and not ln.startswith("---")]
        return (r.returncode == 0, lines)
    except Exception as e:
        return (False, [f"[X] Error diet-vmx: {e}"])


def maybe_trigger_auto_diet(rows):
    if not DIET_VMX_LOCAL.is_file():
        return
    with LOCK:
        if not STATE.get("auto_diet"):
            return
        ram_mb = int(STATE.get("auto_diet_ram_mb") or 0)
    now = time.time()
    todo = []
    with AUTO_DIET_LOCK:
        for r in rows:
            if r["power"] == "STOPPED" and not r["diet_ok"]:
                last_try = AUTO_DIET_COOLDOWN.get(r["vm_id"], 0)
                if now - last_try >= 300:
                    AUTO_DIET_COOLDOWN[r["vm_id"]] = now
                    todo.append((r["vmx_path"], r["name"]))
    if not todo:
        return

    def _run_bg(items, target_ram):
        jid = create_job(f"auto_diet ({len(items)} VM baru)")
        job_log(jid, f"[AUTO-DIET] Terdeteksi {len(items)} VM STOPPED yang belum DIET -- menjalankan diet otomatis...")
        ok_n = 0
        for vmx_p, v_nm in items:
            ok_d, lines = run_diet_single(vmx_p, target_ram)
            if ok_d:
                ok_n += 1
            job_log(jid, f"  [{'+' if ok_d else 'X'}] {v_nm}" + (f" (RAM={target_ram}M)" if target_ram else ""))
            for ln in lines[:4]:
                job_log(jid, "      " + ln)
        job_log(jid, f"[AUTO-DIET] Selesai: {ok_n}/{len(items)} VM baru siap dinyalakan (NOGUI).")
        job_finish(jid, "done" if ok_n == len(items) else "warn")

    threading.Thread(target=_run_bg, args=(todo, ram_mb), daemon=True).start()


def ensure_diet_before_start(jid, vmx_path, vm_name):
    with LOCK:
        if not STATE.get("auto_diet"):
            return
        ram_mb = int(STATE.get("auto_diet_ram_mb") or 0)
    cur = read_vmx_info(vmx_path)
    if cur["diet_ok"] or cur["suspended"]:
        return
    if os.path.normcase(os.path.abspath(vmx_path)) in list_running_vmx():
        return
    job_log(jid, f"  [AUTO-DIET] {vm_name} belum DIET -> mengoptimalkan .vmx sebelum Start...")
    ok_d, lines = run_diet_single(vmx_path, ram_mb)
    for ln in lines[:3]:
        job_log(jid, "    " + ln)
    if not ok_d:
        job_log(jid, f"  [!] Auto-diet {vm_name} gagal, tetap melanjutkan Start...")


def worker_power(jid, action, targets):
    with LOCK:
        stagger = int(STATE["stagger_sec"])
        max_q = int(STATE["max_hdd_queue"])
        min_ram = int(STATE["min_free_ram_mb"])

    ok_cnt = 0
    if action in ("stop_soft", "stop_hard", "reset_soft"):
        mode = "hard" if action == "stop_hard" else "soft"
        verb = "reset" if action == "reset_soft" else "stop"
        tout = 25 if mode == "hard" else 60
        def _do_pwr(item):
            idx, vmx, info = item
            nm = info["name"]
            lbl = "POWER OFF (hard)" if action == "stop_hard" else f"{verb.upper()} ({mode})"
            job_log(jid, f"[{idx}/{len(targets)}] {lbl} {nm}...")
            rc, out, err = run_vmrun([verb, vmx, mode], timeout=tout)
            if rc == 0:
                job_log(jid, f"  [+] {nm}: {lbl} OK")
                return True
            msg = err or out or f"rc={rc}"
            hint = " -- HDD sibuk/VM macet, coba Power Off bila perlu" if rc == -2 else ""
            job_log(jid, f"  [X] {nm}: {msg}{hint}")
            return False
        max_w = min(4, len(targets))
        with concurrent.futures.ThreadPoolExecutor(max_workers=max_w) as ex:
            results = list(ex.map(_do_pwr, [(i, v, inf) for i, (v, inf) in enumerate(targets, 1)]))
        ok_cnt = sum(1 for x in results if x)
        job_log(jid, f"Selesai: {ok_cnt}/{len(targets)} VM sukses.")
        job_finish(jid, "done" if ok_cnt == len(targets) else "warn")
        return

    for idx, (vmx, info) in enumerate(targets, 1):
        name = info["name"]
        if action == "start_nogui":
            ensure_diet_before_start(jid, vmx, name)
            free_mb, _, _ = get_host_ram_mb()
            if idx > 1:
                q = get_hdd_queue_fast()
                waited = 0
                while q > max_q and waited < 60:
                    time.sleep(5)
                    waited += 5
                    q = get_hdd_queue_fast()
                job_log(jid, f"  [HDD-wait {waited}s] Queue={q} | Host RAM Free={free_mb}MB")
            job_log(jid, f"[{idx}/{len(targets)}] Starting {name} (nogui)...")
            rc, out, err = run_vmrun(["start", vmx, "nogui"], timeout=60)
            if rc == 0:
                ok_cnt += 1
                job_log(jid, f"  [+] {name}: STARTED (nogui)")
            else:
                job_log(jid, f"  [X] {name}: GAGAL ({err or out})")
            if idx < len(targets):
                time.sleep(max(3, stagger))
        elif action == "start_gui":
            ensure_diet_before_start(jid, vmx, name)
            job_log(jid, f"[{idx}/{len(targets)}] Membuka GUI tab untuk {name}...")
            rc, out, err = run_vmrun(["start", vmx, "gui"], timeout=60)
            if rc == 0:
                ok_cnt += 1
                job_log(jid, f"  [+] {name}: GUI terbuka")
            else:
                job_log(jid, f"  [X] {name}: GAGAL ({err or out})")
        elif action == "stop_hard":
            job_log(jid, f"[{idx}/{len(targets)}] STOP (hard) {name}...")
            rc, out, err = run_vmrun(["stop", vmx, "hard"], timeout=25)
            if rc == 0:
                ok_cnt += 1
                job_log(jid, f"  [+] {name}: stop (hard) OK")
            else:
                job_log(jid, f"  [X] {name}: {err or out}")
            if idx < len(targets):
                time.sleep(1)
    job_log(jid, f"Selesai: {ok_cnt}/{len(targets)} VM sukses.")
    job_finish(jid, "done" if ok_cnt == len(targets) else "warn")


def build_clone_names(base_name, count):
    base = (base_name or "").strip()
    if not base or not re.match(r"^[A-Za-z0-9][A-Za-z0-9._ -]{0,39}$", base):
        return (None, "Nama VM tidak valid (gunakan huruf, angka, titik, strip, spasi; maks 40 karakter).")
    if ".." in base or base.endswith(".") or base.endswith(" "):
        return (None, "Nama VM tidak boleh mengandung '..' atau diakhiri titik/spasi.")
    cnt = max(1, min(10, int(count or 1)))
    if cnt == 1:
        return ([base], "")
    m = re.match(r"^(.*?)(\d+)$", base)
    names = []
    if m:
        prefix, num_s = m.group(1), m.group(2)
        start_n = int(num_s)
        for i in range(cnt):
            names.append(f"{prefix}{start_n + i}")
    else:
        for i in range(cnt):
            names.append(f"{base}-{i + 1}")
    return (names, "")


def worker_clone(jid, src_vmx, src_name, vm_root, clone_names, ram_mb, auto_start):
    with LOCK:
        stagger = int(STATE["stagger_sec"])
        max_q = int(STATE["max_hdd_queue"])
    ok_cnt = 0
    created_list = []
    for idx, cname in enumerate(clone_names, 1):
        dst_dir = os.path.join(vm_root, cname)
        dst_vmx = os.path.join(dst_dir, f"{cname}.vmx")
        if os.path.exists(dst_dir):
            job_log(jid, f"[{idx}/{len(clone_names)}] [X] {cname}: folder sudah ada ({dst_dir}), dilewati.")
            continue
        job_log(jid, f"[{idx}/{len(clone_names)}] Membuat Linked Clone '{cname}' dari '{src_name}'...")
        rc, out, err = run_vmrun(["clone", src_vmx, dst_vmx, "linked", f"-cloneName={cname}"], timeout=120)
        if rc != 0 and not os.path.exists(dst_dir):
            try:
                os.makedirs(dst_dir, exist_ok=True)
                rc, out, err = run_vmrun(["clone", src_vmx, dst_vmx, "linked", f"-cloneName={cname}"], timeout=120)
            except OSError:
                pass
        if rc != 0 or not os.path.isfile(dst_vmx):
            job_log(jid, f"  [X] Gagal clone {cname}: {err or out or f'rc={rc}'}")
            if os.path.isdir(dst_dir):
                try:
                    if not any(Path(dst_dir).glob("*.vmdk")):
                        shutil.rmtree(dst_dir, ignore_errors=True)
                except OSError:
                    pass
            continue
        job_log(jid, f"  [+] Linked Clone '{cname}' berhasil dibuat ({dst_vmx})")
        ok_d, d_lines = run_diet_single(dst_vmx, ram_mb)
        if ok_d:
            job_log(jid, f"  [+] Auto-Diet '{cname}' OK" + (f" (RAM={ram_mb}M)" if ram_mb >= 512 else ""))
        else:
            job_log(jid, f"  [!] Auto-Diet '{cname}': {' | '.join(d_lines[:2])}")
        ok_cnt += 1
        created_list.append((cname, dst_vmx))

    if auto_start and created_list:
        job_log(jid, f"[*] Menyalakan {len(created_list)} VM clone baru (NOGUI)...")
        for idx, (cname, dst_vmx) in enumerate(created_list, 1):
            if idx > 1:
                q = get_hdd_queue_fast()
                waited = 0
                while q > max_q and waited < 45:
                    time.sleep(5)
                    waited += 5
                    q = get_hdd_queue_fast()
            rc_s, out_s, err_s = run_vmrun(["start", dst_vmx, "nogui"], timeout=60)
            if rc_s == 0:
                job_log(jid, f"  [+] {cname}: STARTED (nogui)")
            else:
                job_log(jid, f"  [X] {cname}: gagal start ({err_s or out_s})")
            if idx < len(created_list):
                time.sleep(max(5, stagger))

    job_log(jid, f"Selesai Linked Clone: {ok_cnt}/{len(clone_names)} VM baru siap.")
    job_finish(jid, "done" if ok_cnt == len(clone_names) else "warn")


def worker_diet(jid, targets, ram_mb):
    if not DIET_VMX_LOCAL.is_file():
        job_log(jid, f"[X] diet-vmx.ps1 tidak ditemukan di {DIET_VMX_LOCAL}")
        job_finish(jid, "error")
        return
    for idx, (vmx, info) in enumerate(targets, 1):
        cmd = ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(DIET_VMX_LOCAL), "-SingleVmx", vmx]
        if ram_mb and ram_mb >= 512:
            cmd += ["-RamMb", str(ram_mb)]
        job_log(jid, f"[{idx}/{len(targets)}] Diet .vmx {info['name']}" + (f" (RAM={ram_mb}M)" if ram_mb else "") + "...")
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=30, creationflags=0x08000000)
            for ln in (r.stdout or "").splitlines():
                if ln.strip() and not ln.startswith("===") and not ln.startswith("---"):
                    job_log(jid, "  " + ln.strip())
        except Exception as e:
            job_log(jid, f"  [X] Error: {e}")
    job_finish(jid, "done")


def worker_guest_action(jid, action, targets, params):
    for idx, (vmx, info) in enumerate(targets, 1):
        name = info["name"]
        job_log(jid, f"=== [{idx}/{len(targets)}] {name} :: {action} ===")
        extra_host_tmp = None
        try:
            extra_files = []
            timeout_sec = 120
            secret_mask = ""

            if action == "status":
                ps_body = r"""
if (Test-Path 'C:\ProgramData\EarnAppTunnel\earnapp-status.ps1') {
  & 'C:\ProgramData\EarnAppTunnel\earnapp-status.ps1'
} else {
  Write-Output '[!] earnapp-status.ps1 belum terpasang di VM ini.'
}
"""
            elif action == "nongui":
                ps_body = r"""
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' -Name 'Shell' -Value 'cmd.exe /k ea-console' -EA SilentlyContinue
powercfg.exe -change -standby-timeout-ac 0 2>$null | Out-Null
powercfg.exe -change -hibernate-timeout-ac 0 2>$null | Out-Null
powercfg.exe -change -monitor-timeout-ac 0 2>$null | Out-Null
powercfg.exe -h off 2>$null | Out-Null
foreach ($rk in @('HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run')) {
  Remove-ItemProperty -Path $rk -Name 'EarnApp' -EA SilentlyContinue
}
$svcs = @('vmmemctl','Themes','Audiosrv','AudioEndpointBuilder','Spooler','SysMain','WSearch','DiagTrack','WbioSrvc','MapsBroker','TabletInputService','WerSvc')
$offCnt = 0
foreach ($s in $svcs) {
  if (Get-Service -Name $s -EA SilentlyContinue) {
    Stop-Service -Name $s -Force -EA SilentlyContinue
    Set-Service -Name $s -StartupType Disabled -EA SilentlyContinue
    $offCnt++
  }
}
foreach ($req in @('BFE','mpssvc','EarnAppTunnel','luminati_net_updater_win_earnapp_com')) {
  if (Get-Service -Name $req -EA SilentlyContinue) {
    Set-Service -Name $req -StartupType Automatic -EA SilentlyContinue
    Start-Service -Name $req -EA SilentlyContinue
  }
}
$cf = 'C:\ProgramData\EarnAppTunnel\proxy.conf'
if (Test-Path $cf) {
  $lines = @(Get-Content $cf -Encoding UTF8 -EA SilentlyContinue)
  $out = @(); $hasAh = $false
  foreach ($l in $lines) {
    $c = $l.TrimStart([char]0xFEFF).TrimEnd("`r")
    if ($c -match '^AUTO_HEADLESS=') { $out += 'AUTO_HEADLESS=1'; $hasAh = $true } else { $out += $c }
  }
  if (-not $hasAh) { $out += 'AUTO_HEADLESS=1' }
  $u8 = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllLines($cf, $out, $u8)
  [System.IO.File]::WriteAllText('C:\ProgramData\EarnAppTunnel\.reload', "reload`n", $u8)
}
Get-Process -Name 'earnapp' -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
Write-Output "[+] Full Non-GUI aktif (Shell = cmd.exe /k ea-console, autostart GUI EarnApp dihapus, $offCnt service berat dimatikan, AUTO_HEADLESS=1, Kill-Switch & EarnApp Service Automatic)."
Write-Output "[i] Klik tombol 'Reboot (Soft)' agar Desktop explorer.exe hilang total & VM boot langsung ke CMD Administrator."
"""
            elif action == "upgrade_nongui":
                if not WIN_INSTALL_LOCAL.is_file():
                    job_log(jid, f"  [X] win-install.ps1 lokal tidak ditemukan di {WIN_INSTALL_LOCAL}")
                    continue
                tag_u = uuid.uuid4().hex[:8]
                g_inst = rf"C:\Windows\Temp\win-install-{tag_u}.ps1"
                extra_files = [(str(WIN_INSTALL_LOCAL), g_inst)]
                timeout_sec = 480
                ps_body = f"""
$inst = '{g_inst}'
try {{
  $cf = 'C:\\ProgramData\\EarnAppTunnel\\proxy.conf'
  if (-not (Test-Path $cf)) {{
    Write-Output '[X] proxy.conf belum ada di VM ini. Gunakan instalasi baru dulu.'
    exit 1
  }}
  $m = @{{}}
  Get-Content $cf -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {{
    $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
    if ($l -match '^(\\w+)=(.*)$') {{ $m[$Matches[1]] = $Matches[2] }}
  }}
  $h = $m['PROXY_HOST']; $p = $m['PROXY_PORT']; $u = $m['PROXY_USER']; $pw = $m['PROXY_PASS']
  $sc = if ($m['PROXY_SCHEME'] -and $m['PROXY_SCHEME'].ToLower() -eq 'http') {{ 'http' }} else {{ 'socks5' }}
  $px = if ($u) {{ "${{sc}}://$([uri]::EscapeDataString($u)):$([uri]::EscapeDataString($pw))@${{h}}:${{p}}" }} else {{ "${{sc}}://${{h}}:${{p}}" }}
  & $inst -ProxyInput $px
  Set-ItemProperty -Path 'HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon' -Name 'Shell' -Value 'cmd.exe /k ea-console' -EA SilentlyContinue
  powercfg.exe -change -standby-timeout-ac 0 2>$null | Out-Null
  powercfg.exe -change -hibernate-timeout-ac 0 2>$null | Out-Null
  powercfg.exe -change -monitor-timeout-ac 0 2>$null | Out-Null
  powercfg.exe -h off 2>$null | Out-Null
  foreach ($rk in @('HKCU:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run','HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run','HKLM:\\SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Run')) {{
    Remove-ItemProperty -Path $rk -Name 'EarnApp' -EA SilentlyContinue
  }}
  $svcs = @('vmmemctl','Themes','Audiosrv','AudioEndpointBuilder','Spooler','SysMain','WSearch','DiagTrack','WbioSrvc','MapsBroker','TabletInputService','WerSvc')
  $offCnt = 0
  foreach ($s in $svcs) {{
    if (Get-Service -Name $s -EA SilentlyContinue) {{
      Stop-Service -Name $s -Force -EA SilentlyContinue
      Set-Service -Name $s -StartupType Disabled -EA SilentlyContinue
      $offCnt++
    }}
  }}
  foreach ($req in @('BFE','mpssvc','EarnAppTunnel','luminati_net_updater_win_earnapp_com')) {{
    if (Get-Service -Name $req -EA SilentlyContinue) {{
      Set-Service -Name $req -StartupType Automatic -EA SilentlyContinue
      Start-Service -Name $req -EA SilentlyContinue
    }}
  }}
  Get-Process -Name 'earnapp' -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
  Write-Output "[+] Upgrade v5.6 + Full Non-GUI selesai ($offCnt service berat OFF, Shell = cmd.exe /k ea-console). Klik 'Reboot (Soft)' agar explorer.exe hilang total!"
}} finally {{
  Remove-Item -Path $inst -Force -EA SilentlyContinue
}}
"""
            elif action == "gui_on":
                ps_body = r"""
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' -Name 'Shell' -Value 'explorer.exe' -EA SilentlyContinue
$e = @('C:\Program Files (x86)\EarnApp\earnapp.exe','C:\Program Files\EarnApp\earnapp.exe',($env:LOCALAPPDATA+'\EarnApp\earnapp.exe')) | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($e) { Set-ItemProperty 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' -Name 'EarnApp' -Value ([char]34 + $e + [char]34) -EA SilentlyContinue }
Write-Output '[+] Mode GUI (explorer.exe) & autostart EarnApp GUI dipulihkan (berlaku penuh setelah reboot).'
"""
            elif action == "proxy_change":
                px = (params.get("proxy") or "").strip()
                if not px:
                    job_log(jid, "  [X] Proxy kosong!")
                    continue
                secret_mask = px
                if "://" in px and "@" in px:
                    creds = px.split("://", 1)[1].rsplit("@", 1)[0]
                    if ":" in creds:
                        raw_pw = creds.split(":", 1)[1]
                        secret_mask = raw_pw or px
                else:
                    parts = px.split(":")
                    if len(parts) >= 4:
                        secret_mask = parts[3] or px
                tag_p = uuid.uuid4().hex[:8]
                fd, extra_host_tmp = tempfile.mkstemp(prefix=f"reapx_{tag_p}_", suffix=".txt")
                with os.fdopen(fd, "w", encoding="utf-8", newline="") as f:
                    f.write(px)
                g_px = rf"C:\Windows\Temp\reapx_{tag_p}.txt"
                extra_files = [(extra_host_tmp, g_px)]
                timeout_sec = 150
                ps_body = f"""
$pxFile = '{g_px}'
try {{
  $px = (Get-Content -Path $pxFile -Raw -Encoding UTF8 -EA Stop).Trim()
  & 'C:\\ProgramData\\EarnAppTunnel\\proxy-change.ps1' -Proxy $px
}} finally {{
  Remove-Item -Path $pxFile -Force -EA SilentlyContinue
}}
"""
            elif action == "link_cookie":
                cookie = (params.get("cookie") or "").strip()
                dev_name = (params.get("device_name") or "").strip()
                if not cookie:
                    job_log(jid, "  [X] Cookie kosong!")
                    continue
                secret_mask = cookie
                tag_c = uuid.uuid4().hex[:8]
                fd, extra_host_tmp = tempfile.mkstemp(prefix=f"reack_{tag_c}_", suffix=".txt")
                with os.fdopen(fd, "w", encoding="utf-8", newline="") as f:
                    f.write(cookie)
                g_ck = rf"C:\Windows\Temp\reack_{tag_c}.txt"
                extra_files = [(extra_host_tmp, g_ck)]
                safe_dn = dev_name.replace("'", "''")
                timeout_sec = 180
                ps_body = f"""
$ckFile = '{g_ck}'
try {{
  $p = @{{ CookieFile = $ckFile }}
  if ('{safe_dn}') {{ $p['DeviceName'] = '{safe_dn}' }}
  & 'C:\\ProgramData\\EarnAppTunnel\\earnapp-link.ps1' @p
}} finally {{
  Remove-Item -Path $ckFile -Force -EA SilentlyContinue
}}
"""
            elif action == "new_node":
                timeout_sec = 180
                ps_body = r"""
& 'C:\ProgramData\EarnAppTunnel\earnapp-new-node.ps1' -Headless
"""
            elif action == "upgrade_v56":
                if not WIN_INSTALL_LOCAL.is_file():
                    job_log(jid, f"  [X] win-install.ps1 lokal tidak ditemukan di {WIN_INSTALL_LOCAL}")
                    continue
                tag_u = uuid.uuid4().hex[:8]
                g_inst = rf"C:\Windows\Temp\win-install-{tag_u}.ps1"
                extra_files = [(str(WIN_INSTALL_LOCAL), g_inst)]
                timeout_sec = 480
                ps_body = f"""
$inst = '{g_inst}'
try {{
  $cf = 'C:\\ProgramData\\EarnAppTunnel\\proxy.conf'
  if (-not (Test-Path $cf)) {{
    Write-Output '[X] proxy.conf belum ada di VM ini. Gunakan instalasi baru dulu.'
    exit 1
  }}
  $m = @{{}}
  Get-Content $cf -Encoding UTF8 -EA SilentlyContinue | ForEach-Object {{
    $l = $_.TrimStart([char]0xFEFF).TrimEnd("`r")
    if ($l -match '^(\\w+)=(.*)$') {{ $m[$Matches[1]] = $Matches[2] }}
  }}
  $h = $m['PROXY_HOST']; $p = $m['PROXY_PORT']; $u = $m['PROXY_USER']; $pw = $m['PROXY_PASS']
  $sc = if ($m['PROXY_SCHEME'] -and $m['PROXY_SCHEME'].ToLower() -eq 'http') {{ 'http' }} else {{ 'socks5' }}
  $px = if ($u) {{ "${{sc}}://$([uri]::EscapeDataString($u)):$([uri]::EscapeDataString($pw))@${{h}}:${{p}}" }} else {{ "${{sc}}://${{h}}:${{p}}" }}
  & $inst -ProxyInput $px
}} finally {{
  Remove-Item -Path $inst -Force -EA SilentlyContinue
}}
"""
            elif action == "fresh_install":
                px = (params.get("proxy") or "").strip()
                cookie = (params.get("cookie") or "").strip()
                dev_name = (params.get("device_name") or name).strip()
                apply_ng = bool(params.get("apply_nongui", True))
                auto_rb = bool(params.get("auto_reboot", False))
                if not px:
                    job_log(jid, "  [X] Proxy wajib diisi untuk Install Baru!")
                    continue
                if not WIN_INSTALL_LOCAL.is_file():
                    job_log(jid, f"  [X] win-install.ps1 lokal tidak ditemukan di {WIN_INSTALL_LOCAL}")
                    continue
                secret_mask = px
                if "://" in px and "@" in px:
                    creds = px.split("://", 1)[1].rsplit("@", 1)[0]
                    if ":" in creds:
                        secret_mask = creds.split(":", 1)[1] or px
                else:
                    parts = px.split(":")
                    if len(parts) >= 4:
                        secret_mask = parts[3] or px
                tag_f = uuid.uuid4().hex[:8]
                g_inst = rf"C:\Windows\Temp\win-install-{tag_f}.ps1"
                g_px = rf"C:\Windows\Temp\reapx-{tag_f}.txt"
                g_ck = rf"C:\Windows\Temp\reack-{tag_f}.txt"
                fd_p, tmp_p = tempfile.mkstemp(prefix=f"reapx_{tag_f}_", suffix=".txt")
                with os.fdopen(fd_p, "w", encoding="utf-8", newline="") as fp:
                    fp.write(px)
                extra_host_tmp = tmp_p
                extra_files = [(str(WIN_INSTALL_LOCAL), g_inst), (tmp_p, g_px)]
                tmp_ck_host = None
                if cookie:
                    fd_c, tmp_ck_host = tempfile.mkstemp(prefix=f"reack_{tag_f}_", suffix=".txt")
                    with os.fdopen(fd_c, "w", encoding="utf-8", newline="") as fc:
                        fc.write(cookie)
                    extra_files.append((tmp_ck_host, g_ck))
                safe_dn = dev_name.replace("'", "''")
                ng_snippet = (
                    "  Set-ItemProperty -Path 'HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon' -Name 'Shell' -Value 'cmd.exe /k ea-console' -EA SilentlyContinue\n"
                    "  powercfg.exe -change -standby-timeout-ac 0 2>$null | Out-Null\n"
                    "  powercfg.exe -change -hibernate-timeout-ac 0 2>$null | Out-Null\n"
                    "  powercfg.exe -change -monitor-timeout-ac 0 2>$null | Out-Null\n"
                    "  powercfg.exe -h off 2>$null | Out-Null\n"
                    "  foreach ($rk in @('HKCU:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run','HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run','HKLM:\\SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Run')) { Remove-ItemProperty -Path $rk -Name 'EarnApp' -EA SilentlyContinue }\n"
                    "  foreach ($s in @('vmmemctl','Themes','Audiosrv','AudioEndpointBuilder','Spooler','SysMain','WSearch','DiagTrack','WbioSrvc','MapsBroker','TabletInputService','WerSvc')) { if (Get-Service -Name $s -EA SilentlyContinue) { Stop-Service -Name $s -Force -EA SilentlyContinue; Set-Service -Name $s -StartupType Disabled -EA SilentlyContinue } }\n"
                    "  foreach ($req in @('BFE','mpssvc','EarnAppTunnel','luminati_net_updater_win_earnapp_com')) { if (Get-Service -Name $req -EA SilentlyContinue) { Set-Service -Name $req -StartupType Automatic -EA SilentlyContinue; Start-Service -Name $req -EA SilentlyContinue } }\n"
                    "  Get-Process -Name 'earnapp' -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue\n"
                    "  Write-Output '[+] Full Non-GUI (Shell = cmd.exe /k ea-console + 12 service berat OFF) diaktifkan.'\n"
                ) if apply_ng else ""
                timeout_sec = 540
                ps_body = f"""
$inst = '{g_inst}'
$pxFile = '{g_px}'
$ckFile = '{g_ck}'
try {{
  $px = (Get-Content -Path $pxFile -Raw -Encoding UTF8 -EA Stop).Trim()
  $ip = @{{ ProxyInput = $px; Headless = $true }}
  if (Test-Path $ckFile) {{
    $ck = (Get-Content -Path $ckFile -Raw -Encoding UTF8 -EA SilentlyContinue).Trim()
    if ($ck) {{ $ip['EarnAppToken'] = $ck }}
  }}
  if ('{safe_dn}') {{ $ip['DeviceName'] = '{safe_dn}' }}
  & $inst @ip
{ng_snippet}
}} finally {{
  Remove-Item -Path $inst,$pxFile,$ckFile -Force -EA SilentlyContinue
}}
"""
                try:
                    ok, out_txt = run_guest_ps(
                        vmx, name, ps_body, timeout_sec=timeout_sec, extra_files=extra_files, secret_mask=secret_mask, jid=jid
                    )
                    if cookie and out_txt:
                        out_txt = out_txt.replace(cookie, "********")
                    for ln in out_txt.splitlines():
                        job_log(jid, f"  {ln}")
                    if ok and auto_rb:
                        job_log(jid, f"  [*] Mengirim Reboot (Soft) ke {name} agar Full Non-GUI langsung aktif...")
                        rc_rb, _, err_rb = run_vmrun(["reset", vmx, "soft"], timeout=60)
                        job_log(jid, f"  [{'+' if rc_rb == 0 else '!'}] Reboot {name}: {'OK' if rc_rb == 0 else err_rb}")
                    job_log(jid, f"{'[+]' if ok else '[X]'} {name} fresh_install selesai.")
                finally:
                    if tmp_ck_host and os.path.isfile(tmp_ck_host):
                        try:
                            os.remove(tmp_ck_host)
                        except OSError:
                            pass
                continue
            elif action == "custom_cmd":
                cmd_text = (params.get("command") or "").strip()
                if not cmd_text:
                    job_log(jid, "  [X] Perintah kosong!")
                    continue
                timeout_sec = 180
                ps_body = cmd_text
            else:
                job_log(jid, f"  [X] Aksi tidak dikenal: {action}")
                continue

            ok, out_txt = run_guest_ps(
                vmx, name, ps_body, timeout_sec=timeout_sec, extra_files=extra_files, secret_mask=secret_mask, jid=jid
            )
            prefix = "[+]" if ok else "[X]"
            for ln in out_txt.splitlines():
                job_log(jid, f"  {ln}")
            job_log(jid, f"{prefix} {name} selesai.")
        finally:
            if extra_host_tmp and os.path.isfile(extra_host_tmp):
                try:
                    os.remove(extra_host_tmp)
                except OSError:
                    pass
    job_finish(jid, "done")


HTML_PAGE = r"""<!DOCTYPE html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>VMware Fleet Monitor __APP_VER__</title>
<style>
:root{
  --bg:#060a14;--card:#0e1526;--card2:#0b1120;--line:#1e293b;--line2:#2a3952;--txt:#e2e8f0;--mut:#94a3b8;
  --em:#10b981;--amb:#f59e0b;--rose:#ef4444;--cyan:#22d3ee;--blue:#3b82f6;--slate:#334155;
}
*{box-sizing:border-box}
body{margin:0;font-family:Inter,Segoe UI,system-ui,sans-serif;background:radial-gradient(ellipse 80% 50% at 75% -10%,#152b59 0%,var(--bg) 55%);color:var(--txt);min-height:100vh}
.wrap{max-width:1560px;margin:0 auto;padding:14px 16px 26px}
.topbar{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;margin-bottom:12px}
.brand{display:flex;align-items:center;gap:10px;flex-wrap:wrap}
.logo{width:34px;height:34px;border-radius:10px;background:linear-gradient(135deg,#0284c7,#10b981);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:13px;color:#fff;box-shadow:0 4px 14px rgba(16,185,129,.25)}
.brand h1{margin:0;font-size:18px;font-weight:700;letter-spacing:-.02em;line-height:1.15}
.brand .subt{font-size:11px;color:var(--mut);margin-top:1px}
.pill{font-size:11px;padding:3px 9px;border-radius:999px;background:#0f2942;color:var(--cyan);border:1px solid #1e4976;font-weight:600}
.pill.em{background:#052e22;color:#34d399;border-color:#065f46}
.pill.amb{background:#352105;color:#fbbf24;border-color:#92400e}
.pill.rose{background:#360d12;color:#f87171;border-color:#991b1b}
.controls{display:flex;gap:7px;align-items:center;flex-wrap:wrap}
button,select,input,textarea{font-family:inherit;font-size:12.5px;border-radius:8px;border:1px solid var(--line);background:#0a101f;color:var(--txt);padding:6px 10px;outline:none;transition:.15s}
input:focus,select:focus,textarea:focus{border-color:#38bdf8;box-shadow:0 0 0 2px rgba(56,189,248,.15)}
button{cursor:pointer;font-weight:600;background:#162238}
button:hover{background:#1f304d;border-color:var(--line2)}
button.pri{background:#0284c7;border-color:#0369a1;color:#fff}
button.pri:hover{background:#0369a1}
button.em{background:#059669;border-color:#047857;color:#fff}
button.em:hover{background:#047857}
button.amb{background:#b45309;border-color:#92400e;color:#fff}
button.amb:hover{background:#92400e}
button.rose{background:#b91c1c;border-color:#991b1b;color:#fff}
button.rose:hover{background:#991b1b}
button.sm{padding:3px 6px;font-size:11px;border-radius:6px}
.authbar{display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;background:rgba(14,21,38,.9);border:1px solid var(--line);border-radius:12px;padding:8px 12px;margin-bottom:12px}
.authbar .left{display:flex;gap:7px;align-items:center;flex-wrap:wrap}
.kpis{display:grid;grid-template-columns:repeat(5,1fr);gap:10px;margin-bottom:12px}
@media(max-width:1100px){.kpis{grid-template-columns:repeat(3,1fr)}}
@media(max-width:650px){.kpis{grid-template-columns:repeat(2,1fr)}}
.kpi{background:linear-gradient(180deg,#111a2e 0%,#0c1324 100%);border:1px solid var(--line);border-top:2px solid var(--line2);border-radius:12px;padding:11px 13px;position:relative}
.kpi.k-cy{border-top-color:var(--cyan)}
.kpi.k-em{border-top-color:var(--em)}
.kpi.k-amb{border-top-color:var(--amb)}
.kpi.k-rose{border-top-color:var(--rose)}
.kpi.k-blue{border-top-color:var(--blue)}
.kpi .lbl{font-size:10.5px;color:var(--mut);text-transform:uppercase;letter-spacing:.06em;font-weight:600}
.kpi .val{font-size:21px;font-weight:700;margin-top:4px;font-variant-numeric:tabular-nums;letter-spacing:-.02em}
.kpi .sub{font-size:11px;color:var(--mut);margin-top:4px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.bar-bg{height:5px;border-radius:999px;background:#1e293b;overflow:hidden;margin-top:6px}
.bar-fill{height:100%;border-radius:999px;background:var(--em);transition:width .25s}
.banner{background:rgba(53,33,5,.92);border:1px solid #92400e;color:#fde68a;border-radius:10px;padding:9px 13px;font-size:12px;margin-bottom:10px;display:none}
.panel{background:var(--card);border:1px solid var(--line);border-radius:12px;overflow:hidden;margin-bottom:12px;box-shadow:0 8px 24px rgba(0,0,0,.28)}
.filterbar{display:flex;gap:8px;align-items:center;justify-content:space-between;flex-wrap:wrap;padding:9px 12px;background:#0a1120;border-bottom:1px solid var(--line)}
.ftabs{display:flex;gap:5px;flex-wrap:wrap}
.ftab{padding:4px 10px;border-radius:999px;font-size:11.5px;font-weight:600;border:1px solid var(--line);background:#111a2e;color:var(--mut);cursor:pointer}
.ftab:hover{color:var(--txt);border-color:var(--line2)}
.ftab.active{background:#0284c7;border-color:#0369a1;color:#fff}
.toolbar{display:flex;gap:6px;align-items:center;flex-wrap:wrap;padding:8px 12px;background:#0d1526;border-bottom:1px solid var(--line)}
.tbl-wrap{overflow-x:auto}
table{width:100%;border-collapse:collapse;font-size:11.5px}
th,td{padding:6px 5px;text-align:left;border-bottom:1px solid rgba(30,41,59,.8);white-space:nowrap}
th{font-size:10px;text-transform:uppercase;letter-spacing:.05em;color:var(--mut);background:#09101f;position:sticky;top:0;font-weight:700}
tbody tr:nth-child(even) td{background:rgba(15,23,42,.38)}
tbody tr:hover td{background:#16233a}
.mono{font-family:Consolas,ui-monospace,monospace;font-size:11.5px}
.badge{display:inline-flex;align-items:center;gap:5px;padding:2px 7px;border-radius:999px;font-size:10px;font-weight:700;letter-spacing:.02em}
.dot{width:6px;height:6px;border-radius:50%;display:inline-block}
.b-ok{background:#052e22;color:#34d399;border:1px solid #065f46}.b-ok .dot{background:#34d399;box-shadow:0 0 6px #34d399}
.b-warn{background:#352105;color:#fbbf24;border:1px solid #92400e}.b-warn .dot{background:#fbbf24}
.b-err{background:#360d12;color:#f87171;border:1px solid #991b1b}.b-err .dot{background:#f87171}
.b-mut{background:#1a2438;color:#94a3b8;border:1px solid #334155}.b-mut .dot{background:#64748b}
.b-cy{background:#083344;color:#22d3ee;border:1px solid #155e75}.b-cy .dot{background:#22d3ee}
.gram-cell{display:flex;align-items:center;gap:5px}
.gbar{width:34px;height:6px;border-radius:999px;background:#1e293b;overflow:hidden;flex-shrink:0}
.gbar-in{height:100%;border-radius:999px}
.drawer{background:#050811;border:1px solid var(--line);border-radius:12px;overflow:hidden}
.drawer-hdr{display:flex;align-items:center;justify-content:space-between;padding:8px 12px;background:#0a1120;border-bottom:1px solid var(--line);font-size:12px}
.drawer pre{margin:0;padding:11px 12px;max-height:220px;overflow:auto;font-family:Consolas,ui-monospace,monospace;font-size:11.5px;line-height:1.45;color:#cbd5e1;white-space:pre-wrap;word-break:break-word}
.modal-bg{position:fixed;inset:0;background:rgba(2,6,23,.8);backdrop-filter:blur(3px);display:none;align-items:center;justify-content:center;padding:16px;z-index:50}
.modal{background:var(--card);border:1px solid #334155;border-radius:14px;width:100%;max-width:520px;padding:18px;box-shadow:0 20px 50px rgba(0,0,0,.65)}
.modal h3{margin:0 0 12px;font-size:15.5px}
.field{margin-bottom:11px}
.field label{display:block;font-size:12px;color:var(--mut);margin-bottom:5px}
.field input,.field textarea,.field select{width:100%}
.modal-btns{display:flex;justify-content:flex-end;gap:8px;margin-top:14px}
.acts{display:flex;gap:4px;align-items:center}
.mut{color:var(--mut)}
.modal.wide{max-width:780px}
.term-box{background:#030712;border:1px solid #1e293b;border-radius:10px;padding:10px 12px;height:340px;overflow:auto;font-family:Consolas,ui-monospace,monospace;font-size:12px;line-height:1.45;color:#e2e8f0;white-space:pre-wrap;word-break:break-word;margin-bottom:8px}
.term-chips{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:8px}
.term-bar{display:flex;gap:6px;align-items:center}
.term-bar input{flex:1;font-family:Consolas,ui-monospace,monospace;font-size:12.5px}
.chkline{display:flex;align-items:center;gap:8px;font-size:12.5px;color:var(--txt);margin:6px 0}
.chkline input{width:auto}
</style>
</head>
<body>
<div class="wrap">
  <div class="topbar">
    <div class="brand">
      <div class="logo">VM</div>
      <div>
        <h1>VMware Fleet Monitor</h1>
        <div class="subt">Kontrol Mesin VMware &amp; Kesehatan Tunnel Localhost</div>
      </div>
      <span class="pill">__APP_VER__</span>
      <span class="pill em">LOCALHOST</span>
      <span class="pill em" id="autoDietPill">AUTO-DIET ON</span>
      <span class="pill" id="lastSync">Loading...</span>
    </div>
    <div class="controls">
      <select id="autoRef" title="Auto refresh">
        <option value="0">Auto: OFF</option>
        <option value="15000">Auto: 15s</option>
        <option value="30000" selected>Auto: 30s</option>
        <option value="60000">Auto: 60s</option>
      </select>
      <button class="pri" onclick="refreshFleet()">Refresh</button>
      <button onclick="exportCsv()">Export CSV</button>
      <button onclick="openSettings()">Settings</button>
    </div>
  </div>

  <div class="authbar">
    <div class="left">
      <strong style="font-size:12px;color:var(--mut)">Guest Remote (RAM):</strong>
      <input id="gUser" placeholder="Username (Admin)" style="width:155px" autocomplete="off">
      <input id="gPass" type="password" placeholder="Password VM" style="width:145px" autocomplete="new-password">
      <button class="pri sm" onclick="saveCreds()">Set Session</button>
      <button class="sm" onclick="clearCreds()">Clear</button>
      <button class="sm" id="copyPassBtn" onclick="copySetupPassCmd()" title="Salin perintah 1 baris set password 1234 + Auto-Login untuk dijalankan di CMD VM">Copy Setup Pass</button>
      <span id="authState" class="pill amb">Belum di-set</span>
    </div>
    <div class="mut" style="font-size:11px">Hanya untuk tombol CMD / Install / Proxy / Non-GUI. Tidak disimpan ke disk.</div>
  </div>

  <div class="kpis">
    <div class="kpi k-cy">
      <div class="lbl">Mesin VM Aktif</div>
      <div class="val" id="kRun">-</div>
      <div class="bar-bg"><div class="bar-fill" id="bRun" style="width:0%;background:var(--cyan)"></div></div>
      <div class="sub" id="kRoot">-</div>
    </div>
    <div class="kpi k-em">
      <div class="lbl">Tunnel Online</div>
      <div class="val" style="color:var(--em)" id="kOn">-</div>
      <div class="bar-bg"><div class="bar-fill" id="bOn" style="width:0%;background:var(--em)"></div></div>
      <div class="sub">PeerJS &amp; Tunnel sehat</div>
    </div>
    <div class="kpi k-amb">
      <div class="lbl">Wait / Stale</div>
      <div class="val" style="color:var(--amb)" id="kWait">-</div>
      <div class="sub" id="kNoData" style="margin-top:11px">NO-DATA: -</div>
    </div>
    <div class="kpi k-rose">
      <div class="lbl">Proxy / IP Error</div>
      <div class="val" style="color:var(--rose)" id="kDown">-</div>
      <div class="sub" style="margin-top:11px">PROXY-DN / CUJO / IP-BLK</div>
    </div>
    <div class="kpi k-blue">
      <div class="lbl">Kesehatan PC Host</div>
      <div class="val" id="kHost">-</div>
      <div class="bar-bg"><div class="bar-fill" id="bHostRam" style="width:0%;background:var(--blue)"></div></div>
      <div class="sub" id="kHostSub">CPU / RAM / Disk Queue</div>
    </div>
  </div>

  <div class="banner" id="hddBanner"></div>

  <div class="panel">
    <div class="filterbar">
      <div class="ftabs">
        <button class="ftab active" id="ft-all" onclick="setFilter('all')">Semua (0)</button>
        <button class="ftab" id="ft-running" onclick="setFilter('running')">Running (0)</button>
        <button class="ftab" id="ft-online" onclick="setFilter('online')">Online (0)</button>
        <button class="ftab" id="ft-issue" onclick="setFilter('issue')">Bermasalah (0)</button>
        <button class="ftab" id="ft-stopped" onclick="setFilter('stopped')">Stopped (0)</button>
      </div>
      <input id="vmSearch" placeholder="Cari nama VM / IP / ISP..." style="width:220px;padding:5px 10px" oninput="renderTable()">
    </div>

    <div class="toolbar">
      <span class="mut" style="font-size:11.5px;margin-right:4px" id="selCount">0 dipilih:</span>
      <button class="pri sm" onclick="openCloneModal('')" title="Buat Linked Clone baru dari VM utama (tanpa buka VMware)">+ Linked Clone</button>
      <span style="width:1px;height:18px;background:var(--line);margin:0 2px"></span>
      <button class="em sm" onclick="batchPower('start_nogui')">Start NOGUI</button>
      <button class="rose sm" onclick="batchPower('stop_hard')">Power Off</button>
      <button class="sm" onclick="batchPower('stop_soft')">Stop (Soft)</button>
      <button class="sm" onclick="batchPower('reset_soft')">Reboot (Soft)</button>
      <button class="sm" onclick="openDietModal()">Diet .vmx</button>
      <span style="width:1px;height:18px;background:var(--line);margin:0 2px"></span>
      <button class="pri sm" onclick="batchGuest('status')">Status</button>
      <button class="pri sm" onclick="batchGuest('nongui')">Full Non-GUI</button>
      <button class="em sm" onclick="batchGuest('upgrade_nongui')">1-Klik v5.6 + Non-GUI</button>
      <button class="sm" onclick="batchGuest('upgrade_v56')">Upgrade v5.6</button>
      <button class="sm" onclick="openCustomCmd(selectedIds())">Custom CMD</button>
      <span style="flex:1"></span>
      <button class="sm" onclick="selectHealthy(false)">Pilih Running</button>
      <button class="sm" onclick="selectHealthy(true)">Pilih Stopped Sehat</button>
    </div>

    <div class="tbl-wrap">
      <table>
        <thead>
          <tr>
            <th style="width:30px"><input type="checkbox" id="chkAll" onchange="toggleAll(this.checked)"></th>
            <th>VM Name</th>
            <th>Power</th>
            <th>State</th>
            <th>VMX</th>
            <th>Guest RAM</th>
            <th>Egress IP</th>
            <th>ISP</th>
            <th>PeerJS</th>
            <th>IP Check</th>
            <th>Ver</th>
            <th>Age</th>
            <th>Actions</th>
          </tr>
        </thead>
        <tbody id="vmBody">
          <tr><td colspan="13" class="mut" style="text-align:center;padding:24px">Memuat data mesin VMware...</td></tr>
        </tbody>
      </table>
    </div>
  </div>

  <div class="drawer">
    <div class="drawer-hdr">
      <div><strong>Live Control Console</strong> <span id="jobTitle" class="mut" style="margin-left:8px">(siap)</span></div>
      <div style="display:flex;gap:6px;align-items:center">
        <select id="jobSelect" class="sm" onchange="renderActiveJob()" style="padding:2px 6px;font-size:11.5px"></select>
        <button class="sm" onclick="refreshJobs()">Refresh Log</button>
      </div>
    </div>
    <pre id="jobLog">[i] Pilih VM lalu klik tombol kontrol di atas (0% perlu buka layar GUI VMware).</pre>
  </div>
</div>

<!-- Modals -->
<div class="modal-bg" id="mProxy"><div class="modal">
  <h3>Ganti Proxy (<span id="mpTarget"></span>)</h3>
  <div class="field"><label>Proxy Baru (host:port:user:pass | IP:PORT lokal | socks5:// | http://)</label><input id="mpVal" placeholder="global.rpip.linkup.onl:35001:USER:PASS"></div>
  <div class="modal-btns"><button onclick="closeModal('mProxy')">Batal</button><button class="em" onclick="submitProxy()">Terapkan Proxy</button></div>
</div></div>

<div class="modal-bg" id="mLink"><div class="modal">
  <h3>Auto-Link Akun EarnApp (<span id="mlTarget"></span>)</h3>
  <div class="field"><label>Full Cookie Header (hanya di memori, langsung dihapus setelah dikirim)</label><textarea id="mlCookie" rows="4" placeholder="brd_sess_id=...; auth=1; ..."></textarea></div>
  <div class="field"><label>Nama Device di Dashboard (opsional)</label><input id="mlName" placeholder="mis. win-1.9"></div>
  <div class="modal-btns"><button onclick="closeModal('mLink')">Batal</button><button class="em" onclick="submitLink()">Auto-Link</button></div>
</div></div>

<div class="modal-bg" id="mCmd"><div class="modal">
  <h3>Jalankan PowerShell di Dalam VM (<span id="mcTarget"></span>)</h3>
  <div class="field"><label>Perintah PowerShell (output tampil di Live Control Console bawah)</label><textarea id="mcVal" rows="4" placeholder="Get-Content 'C:\ProgramData\EarnAppTunnel\logs\supervisor.log' -Tail 20"></textarea></div>
  <div class="modal-btns"><button onclick="closeModal('mCmd')">Batal</button><button class="pri" onclick="submitCmd()">Jalankan</button></div>
</div></div>

<div class="modal-bg" id="mClone"><div class="modal">
  <h3>Buat Linked Clone Baru (Tanpa Buka VMware)</h3>
  <div class="field"><label>VM Induk / Utama (harus dalam keadaan OFF / STOPPED)</label><select id="mcSrc"></select></div>
  <div class="field"><label>Nama VM Baru (bila jumlah &gt; 1, angka belakang otomatis urut)</label><input id="mcName" placeholder="mis. win-2.6" oninput="updateClonePreview()"></div>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
    <div class="field"><label>Jumlah Clone (1 - 10)</label><input id="mcCount" type="number" min="1" max="10" value="1" oninput="updateClonePreview()"></div>
    <div class="field"><label>Auto-Diet RAM VM Baru</label>
      <select id="mcRam">
        <option value="768" selected>768 MB (Aman GUI / Default)</option>
        <option value="640">640 MB</option>
        <option value="512">512 MB (Non-GUI / v5.6)</option>
        <option value="0">Ikut RAM induk</option>
      </select>
    </div>
  </div>
  <div class="mut" id="mcPreview" style="font-size:11.5px;margin:-4px 0 8px"></div>
  <label class="chkline"><input type="checkbox" id="mcStart"> <span>Langsung nyalakan (Start NOGUI) setelah selesai clone</span></label>
  <div class="modal-btns"><button onclick="closeModal('mClone')">Batal</button><button class="em" onclick="submitClone()">Buat Linked Clone</button></div>
</div></div>

<div class="modal-bg" id="mDiet"><div class="modal">
  <h3>Diet File .vmx (Hanya VM yang Sedang STOPPED)</h3>
  <div class="field"><label>Target RAM per VM</label>
    <select id="mdRam">
      <option value="0">Jangan ubah RAM (cuma matikan .vmem / 3D / Audio)</option>
      <option value="768" selected>768 MB (Rekomendasi 64-bit GUI -- Anti Swap HDD!)</option>
      <option value="640">640 MB (64-bit ringan / SSD)</option>
      <option value="512">512 MB (KHUSUS 32-bit x86 atau Full Non-GUI gui-off + v5.6!)</option>
      <option value="1024">1024 MB</option>
    </select>
  </div>
  <div class="modal-btns"><button onclick="closeModal('mDiet')">Batal</button><button class="em" onclick="submitDiet()">Jalankan Diet</button></div>
</div></div>

<div class="modal-bg" id="mSettings"><div class="modal">
  <h3>Pengaturan Fleet & PC Host</h3>
  <div class="field"><label>Folder VMware (VmRoot)</label><input id="sRoot"></div>
  <div class="field"><label>Jeda Antar Start NOGUI (detik)</label><input id="sStag" type="number" min="5" max="120"></div>
  <div class="field"><label>Batas Antrean Disk (auto-wait sebelum start VM berikutnya)</label><input id="sQ" type="number" min="1" max="50"></div>
  <div class="field">
    <label class="chkline"><input type="checkbox" id="sAutoDiet"> <span>Auto-Diet otomatis saat deteksi VM baru (STOPPED) & sebelum Start</span></label>
  </div>
  <div class="field"><label>Target RAM saat Auto-Diet VM baru</label>
    <select id="sAutoRam">
      <option value="0">Jangan ubah RAM (hanya matikan .vmem / 3D / Audio)</option>
      <option value="768">768 MB (Rekomendasi aman untuk GUI & kloningan baru)</option>
      <option value="640">640 MB</option>
      <option value="512">512 MB (KHUSUS 32-bit / Full Non-GUI gui-off + v5.6)</option>
      <option value="1024">1024 MB</option>
    </select>
  </div>
  <div class="field"><button class="sm pri" onclick="addDefenderExclusion()">Tambah Folder VM ke Defender Exclusion (butuh Admin)</button></div>
  <div class="modal-btns"><button onclick="closeModal('mSettings')">Batal</button><button class="em" onclick="saveSettings()">Simpan</button></div>
</div></div>

<div class="modal-bg" id="mTerm"><div class="modal wide">
  <div style="display:flex;align-items:center;justify-content:space-between;gap:8px;margin-bottom:10px;flex-wrap:wrap">
    <h3 style="margin:0">Web CMD Terminal: <span id="mtTarget" style="color:var(--cyan)"></span></h3>
    <div style="display:flex;gap:6px;align-items:center">
      <select id="mtShell" class="sm" style="padding:3px 7px;font-size:12px">
        <option value="cmd" selected>CMD (Admin)</option>
        <option value="ps">PowerShell</option>
      </select>
      <button class="sm" onclick="clearTerm()">Clear</button>
      <button class="sm" onclick="closeModal('mTerm')">Tutup</button>
    </div>
  </div>
  <div class="term-chips">
    <button class="sm" onclick="runTermPreset('earnapp-status')">earnapp-status</button>
    <button class="sm" onclick="runTermPreset('gui-off')">gui-off</button>
    <button class="sm" onclick="runTermPreset('ipconfig')">ipconfig</button>
    <button class="sm" onclick="runTermPreset('whoami')">whoami</button>
    <button class="sm em" onclick="openInstallFromTerm()">Install Baru v5.6...</button>
  </div>
  <pre class="term-box" id="termOut"></pre>
  <div class="term-bar">
    <input id="termIn" placeholder="Ketik perintah CMD lalu tekan Enter (mis. earnapp-status, gui-off, dir)..." autocomplete="off">
    <button class="pri" id="termRunBtn" onclick="sendTermCmd()">Jalankan</button>
  </div>
</div></div>

<div class="modal-bg" id="mInstall"><div class="modal">
  <h3>Install EarnApp v5.6 di VM Baru (<span id="miTarget"></span>)</h3>
  <div class="field"><label>Proxy (host:port:user:pass | IP:PORT lokal | socks5:// | http://)</label><input id="miProxy" placeholder="global.rpip.linkup.onl:35001:USER:PASS"></div>
  <div class="field"><label>Full Cookie Header EarnApp (opsional -- memori saja, langsung dihapus)</label><textarea id="miCookie" rows="3" placeholder="Kosongkan bila ingin auto-link nanti"></textarea></div>
  <div class="field"><label>Nama Device di Dashboard EarnApp (opsional)</label><input id="miDevName" placeholder="Otomatis pakai nama VM"></div>
  <label class="chkline"><input type="checkbox" id="miNonGui" checked> <span>Otomatis aktifkan Full Non-GUI (CMD Admin + matikan 12 service berat)</span></label>
  <label class="chkline"><input type="checkbox" id="miReboot" checked> <span>Reboot (Soft) otomatis setelah install selesai</span></label>
  <div class="modal-btns"><button onclick="closeModal('mInstall')">Batal</button><button class="em" onclick="submitInstall()">Install Sekarang (0 KB Lokal)</button></div>
</div></div>

<script>
const CSRF = "__CSRF_TOKEN__";
let fleet = null;
let modalIds = [];
let selectedSet = new Set();
let jobsCache = [];
let refTimer = null;
let curFilter = 'all';

function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}

async function apiPost(url, data={}){
  const r = await fetch(url,{method:'POST',headers:{'Content-Type':'application/json','X-CSRF-Token':CSRF},body:JSON.stringify(data)});
  return await r.json();
}

function stateBadge(st){
  if(st==='ONLINE') return '<span class="badge b-ok"><span class="dot"></span>ONLINE</span>';
  if(st==='WAIT-JS'||st==='STALE') return `<span class="badge b-warn"><span class="dot"></span>${esc(st)}</span>`;
  if(['PROXY-DN','OFFLINE','CUJO/SNI','IP-BLK'].includes(st)) return `<span class="badge b-err"><span class="dot"></span>${esc(st)}</span>`;
  if(st==='STOPPED') return '<span class="badge b-mut"><span class="dot"></span>STOPPED</span>';
  return `<span class="badge b-cy"><span class="dot"></span>${esc(st)}</span>`;
}

function powerBadge(pw){
  if(pw==='RUNNING') return '<span class="badge b-ok"><span class="dot"></span>RUN</span>';
  if(pw==='SUSPENDED') return '<span class="badge b-warn"><span class="dot"></span>SUSP</span>';
  return '<span class="badge b-mut"><span class="dot"></span>OFF</span>';
}

function setFilter(f){
  curFilter = f;
  ['all','running','online','issue','stopped'].forEach(k=>{
    const el = document.getElementById('ft-'+k);
    if(el) el.classList.toggle('active', k===f);
  });
  renderTable();
}

function matchFilter(v){
  if(curFilter==='running' && v.power!=='RUNNING') return false;
  if(curFilter==='online' && v.state!=='ONLINE') return false;
  if(curFilter==='stopped' && v.power==='RUNNING') return false;
  if(curFilter==='issue' && !['WAIT-JS','STALE','PROXY-DN','OFFLINE','CUJO/SNI','IP-BLK','NO-DATA'].includes(v.state)) return false;
  const q = (document.getElementById('vmSearch')?.value || '').trim().toLowerCase();
  if(q){
    const hay = `${v.name} ${v.egress_ip} ${v.isp} ${v.state} ${v.version}`.toLowerCase();
    if(!hay.includes(q)) return false;
  }
  return true;
}

function updateSelCount(){
  document.getElementById('selCount').textContent = `${selectedSet.size} dipilih:`;
}

function toggleOne(id, on){
  if(on) selectedSet.add(id); else selectedSet.delete(id);
  updateSelCount();
}

function toggleAll(on){
  if(!fleet) return;
  fleet.vms.forEach(v=>{
    if(!matchFilter(v)) return;
    if(on) selectedSet.add(v.vm_id); else selectedSet.delete(v.vm_id);
  });
  renderTable();
}

function selectHealthy(stoppedOnly){
  if(!fleet) return;
  selectedSet.clear();
  fleet.vms.forEach(v=>{
    if(stoppedOnly){ if(v.power!=='RUNNING' && !v.exclude_default) selectedSet.add(v.vm_id); }
    else { if(v.power==='RUNNING') selectedSet.add(v.vm_id); }
  });
  renderTable();
}

function selectedIds(){return Array.from(selectedSet);}

function vmByIdx(i){return (fleet && fleet.vms && fleet.vms[i]) || null;}
function toggleIdx(i, on){const v=vmByIdx(i); if(v) toggleOne(v.vm_id, on);}
function singlePowerIdx(i, act){const v=vmByIdx(i); if(v) singlePower(v.vm_id, act);}
function singleGuestIdx(i, act){const v=vmByIdx(i); if(v) singleGuest(v.vm_id, act);}
function openProxyIdx(i){const v=vmByIdx(i); if(v) openProxy(v.vm_id, v.name);}
function openTermIdx(i){const v=vmByIdx(i); if(v) openTerm(v.vm_id, v.name);}
function openInstallIdx(i){const v=vmByIdx(i); if(v) openInstall(v.vm_id, v.name);}
function openCloneIdx(i){const v=vmByIdx(i); if(v) openCloneModal(v.vm_id);}
function moreActIdx(sel, i){const v=vmByIdx(i); if(v) moreAct(sel, v.vm_id, v.name);}

function renderGuestRamCell(v){
  if(v.guest_ram==='-' || v.guest_ram_free_mb===null) return '<span class="mut">-</span>';
  const tot = v.guest_ram_total_mb || v.ram_mb || 768;
  const free = v.guest_ram_free_mb;
  const usedPct = Math.max(0, Math.min(100, Math.round(((tot - free) / tot) * 100)));
  let clr = 'var(--em)';
  let note = '';
  if(free < 60){ clr = 'var(--rose)'; note = ' !'; }
  else if(free < 120){ clr = 'var(--amb)'; }
  const tip = `Free ${free} MB / ${tot} MB (${usedPct}% terpakai)`;
  return `<div class="gram-cell" title="${esc(tip)}"><div class="gbar"><div class="gbar-in" style="width:${usedPct}%;background:${clr}"></div></div><span style="color:${clr};font-weight:${free<60?700:600}">${esc(v.guest_ram)}${note}</span></div>`;
}

function renderTable(){
  const tb = document.getElementById('vmBody');
  if(!fleet || !fleet.vms.length){
    tb.innerHTML = '<tr><td colspan="13" class="mut" style="text-align:center;padding:24px">Tidak ada file .vmx ditemukan di folder VM. Cek tombol Settings.</td></tr>';
    return;
  }
  const items = fleet.vms.map((v, i) => ({v, i})).filter(x => matchFilter(x.v));
  if(!items.length){
    tb.innerHTML = '<tr><td colspan="13" class="mut" style="text-align:center;padding:20px">Tidak ada VM yang cocok dengan filter / pencarian.</td></tr>';
    updateSelCount();
    return;
  }
  tb.innerHTML = items.map(({v, i})=>{
    const chk = selectedSet.has(v.vm_id) ? 'checked' : '';
    const diet = v.diet_ok ? `<span style="color:var(--em)">${v.ram_mb}M OK</span>` : `<span style="color:var(--rose);font-weight:700">${v.ram_mb}M NO</span>`;
    const ispShort = v.isp==='-' ? '-' : esc(v.isp.length>14 ? v.isp.slice(0,12)+'..' : v.isp);
    const ipClr = v.ip_status==='CLEAN' ? 'var(--em)' : (v.ip_status==='BLOCKED' ? 'var(--rose)' : 'var(--mut)');
    const pwrBtn = v.power==='RUNNING'
      ? `<button class="rose sm" onclick="singlePowerIdx(${i},'stop_hard')" title="Power Off langsung (instan)">Off</button>`
      : `<button class="em sm" onclick="singlePowerIdx(${i},'start_nogui')">Start</button>`;
    const freshBtn = (v.power==='RUNNING' && v.state==='NO-DATA')
      ? `<button class="em sm" onclick="openInstallIdx(${i})" title="Install EarnApp v5.6 + Full Non-GUI">Install</button>`
      : '';
    const guestBtns = v.power==='RUNNING'
      ? `<button class="sm" style="background:#0f2942;border-color:#1e4976;color:var(--cyan)" onclick="openTermIdx(${i})" title="Buka Web CMD Terminal untuk VM ini">CMD</button>
         ${freshBtn}
         <button class="pri sm" onclick="openProxyIdx(${i})">Proxy</button>
         <button class="sm" onclick="singleGuestIdx(${i},'status')">Stat</button>
         <select class="sm" style="padding:2px 4px;font-size:11px;width:62px" onchange="moreActIdx(this,${i})">
           <option value="">Lain...</option>
           <option value="fresh_install">Install Baru (v5.6)</option>
           <option value="nongui">Full Non-GUI (gui-off)</option>
           <option value="upgrade_nongui">1-Klik v5.6 + Non-GUI</option>
           <option value="upgrade_v56">Upgrade v5.6</option>
           <option value="link_cookie">Auto-Link Cookie</option>
           <option value="new_node">Reset UUID Baru</option>
           <option value="custom_cmd">Batch PowerShell</option>
           <option value="reset_soft">Reboot (Soft)</option>
           <option value="stop_soft">Stop (Soft)</option>
           <option value="gui_on">Restore GUI (gui-on)</option>
           <option value="start_gui">Buka Tab GUI</option>
         </select>`
      : `<button class="pri sm" onclick="openCloneIdx(${i})" title="Buat Linked Clone dari VM ini">Clone</button>
         <button class="sm" onclick="singlePowerIdx(${i},'start_gui')">GUI</button>`;
    const qNote = v.exclude_default ? ' <span class="badge b-warn">skip</span>' : '';
    const pdownTip = v.proxy_down ? ` title="${esc(v.proxy_down)}"` : '';
    return `<tr>
      <td><input type="checkbox" ${chk} onchange="toggleIdx(${i},this.checked)"></td>
      <td><strong>${esc(v.name)}</strong>${qNote}</td>
      <td>${powerBadge(v.power)}</td>
      <td${pdownTip}>${stateBadge(v.state)}</td>
      <td class="mono">${diet}</td>
      <td class="mono">${renderGuestRamCell(v)}</td>
      <td class="mono" style="color:var(--cyan)">${esc(v.egress_ip)}${v.smartsni?' <span style="color:var(--em)" title="SmartSNI bypass aktif">*</span>':''}</td>
      <td class="mut" title="${esc(v.isp)}">${ispShort}</td>
      <td class="mono">${esc(v.jscid)}</td>
      <td style="color:${ipClr};font-weight:600">${esc(v.ip_status)}</td>
      <td class="mono mut">${esc(v.version)}</td>
      <td class="mono mut">${esc(v.age_str)}</td>
      <td><div class="acts">${pwrBtn}${guestBtns}</div></td>
    </tr>`;
  }).join('');
  updateSelCount();
}

function copySetupPassCmd(){
  const cmd = 'net user "%USERNAME%" 1234 && reg add "HKLM\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon" /v AutoAdminLogon /t REG_SZ /d 1 /f && reg add "HKLM\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon" /v DefaultUserName /t REG_SZ /d "%USERNAME%" /f && reg add "HKLM\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon" /v DefaultPassword /t REG_SZ /d 1234 /f && echo === USERNAME: %USERNAME% ===';
  const btn = document.getElementById('copyPassBtn');
  if(navigator.clipboard && navigator.clipboard.writeText){
    navigator.clipboard.writeText(cmd).then(()=>{
      const old = btn.textContent; btn.textContent = 'Tersalin!';
      setTimeout(()=>btn.textContent = old, 1800);
    }).catch(()=>prompt('Copy perintah ini ke CMD Admin VM:', cmd));
  } else {
    prompt('Copy perintah ini ke CMD Admin VM:', cmd);
  }
}

async function refreshFleet(){
  document.getElementById('lastSync').textContent = 'Syncing...';
  try{
    const r = await fetch('/api/fleet');
    fleet = await r.json();
    const s = fleet.summary, h = fleet.host, c = fleet.config;
    document.getElementById('lastSync').textContent = 'Sync ' + fleet.ts_str.split(' ')[1];
    document.getElementById('kRun').textContent = `${s.running} / ${s.total}`;
    document.getElementById('bRun').style.width = s.total ? Math.round((s.running/s.total)*100)+'%' : '0%';
    document.getElementById('kRoot').textContent = c.vm_root;
    document.getElementById('kOn').textContent = s.online;
    document.getElementById('bOn').style.width = s.running ? Math.round((s.online/s.running)*100)+'%' : '0%';
    document.getElementById('kWait').textContent = s.wait;
    document.getElementById('kNoData').textContent = `NO-DATA: ${s.no_data}`;
    document.getElementById('kDown').textContent = s.down_blk;

    const qClr = h.hdd_queue > 15 ? 'var(--rose)' : (h.hdd_queue > 5 ? 'var(--amb)' : 'var(--em)');
    const qStr = h.hdd_queue >= 0 ? `<span style="color:${qClr}">Q=${h.hdd_queue}</span>` : 'Q=?';
    document.getElementById('kHost').innerHTML = `${h.cpu_pct}% <span class="mut" style="font-size:15px">|</span> ${qStr}`;
    const ramPct = Math.max(0, Math.min(100, h.ram_used_pct || 0));
    const bRam = document.getElementById('bHostRam');
    bRam.style.width = ramPct + '%';
    bRam.style.background = ramPct > 92 ? 'var(--amb)' : 'var(--blue)';
    document.getElementById('kHostSub').textContent = `RAM Free ${(h.ram_free_mb/1024).toFixed(1)}/${(h.ram_total_mb/1024).toFixed(1)} GB (${h.hdd_drive} ${h.hdd_disk_pct>=0?h.hdd_disk_pct+'%':''})`;

    const issueCnt = fleet.vms.filter(v => ['WAIT-JS','STALE','PROXY-DN','OFFLINE','CUJO/SNI','IP-BLK','NO-DATA'].includes(v.state)).length;
    const stopCnt = fleet.vms.filter(v => v.power !== 'RUNNING').length;
    document.getElementById('ft-all').textContent = `Semua (${s.total})`;
    document.getElementById('ft-running').textContent = `Running (${s.running})`;
    document.getElementById('ft-online').textContent = `Online (${s.online})`;
    document.getElementById('ft-issue').textContent = `Bermasalah (${issueCnt})`;
    document.getElementById('ft-stopped').textContent = `Stopped (${stopCnt})`;

    const b = document.getElementById('hddBanner');
    const lowRamVms = fleet.vms.filter(v => v.power==='RUNNING' && v.guest_ram_free_mb !== null && v.guest_ram_free_mb < 60);
    const msgs = [];
    if(lowRamVms.length > 0){
      msgs.push(`[!] ${lowRamVms.length} VM kehabisan RAM di dalam guest (<60 MB free: ${lowRamVms.slice(0,4).map(x=>x.name).join(', ')}). Ini memicu swap pagefile ke HDD! Matikan lalu Diet .vmx ke 768 MB (untuk GUI) atau aktifkan Full Non-GUI (gui-off) + v5.6.`);
    }
    if(h.hdd_queue > 15){
      msgs.push(`[!] Disk ${h.hdd_drive} sedang antre tinggi (Queue=${h.hdd_queue}, ${h.hdd_disk_pct}%). Bila ada VM tampil NO-DATA/STALE, kurangi jumlah VM aktif atau naikkan RAM VM ke 768 MB agar tidak swap ke HDD.`);
    }
    if(msgs.length > 0){
      b.style.display = 'block';
      b.textContent = msgs.join(' | ');
    } else { b.style.display = 'none'; }

    const adp = document.getElementById('autoDietPill');
    if(c.auto_diet){
      adp.className = 'pill em';
      adp.textContent = c.auto_diet_ram_mb >= 512 ? `AUTO-DIET ON (${c.auto_diet_ram_mb}M)` : 'AUTO-DIET ON';
    } else {
      adp.className = 'pill amb';
      adp.textContent = 'AUTO-DIET OFF';
    }

    const as = document.getElementById('authState');
    if(c.auth_set){
      as.className = 'pill em';
      as.textContent = `Aktif (${c.auth_user})`;
    } else {
      as.className = 'pill amb';
      as.textContent = 'Belum di-set';
    }
    renderTable();
  } catch(e){
    document.getElementById('lastSync').textContent = 'Error';
  }
}

async function saveCreds(){
  const u = document.getElementById('gUser').value.trim();
  const p = document.getElementById('gPass').value;
  const r = await apiPost('/api/auth',{user:u,pass:p});
  if(r.ok){ document.getElementById('gPass').value=''; refreshFleet(); } else alert(r.error||'Gagal');
}
async function clearCreds(){
  await apiPost('/api/auth/clear');
  document.getElementById('gPass').value='';
  refreshFleet();
}

function needAuth(){
  if(!fleet || !fleet.config.auth_set){
    alert('Isi Guest User & Guest Pass Windows VM di panel atas dulu (disimpan di RAM saja).');
    return false;
  }
  return true;
}

async function singlePower(id, act){
  const r = await apiPost('/api/power',{action:act,vm_ids:[id]});
  handleJobResp(r);
}
async function batchPower(act){
  const ids = selectedIds();
  if(!ids.length) return alert('Centang minimal 1 VM dulu.');
  const r = await apiPost('/api/power',{action:act,vm_ids:ids});
  handleJobResp(r);
}
async function confirmBatch(act, msg){
  const ids = selectedIds();
  if(!ids.length) return alert('Centang minimal 1 VM dulu.');
  if(!confirm(msg)) return;
  const r = await apiPost('/api/power',{action:act,vm_ids:ids});
  handleJobResp(r);
}

async function singleGuest(id, act){
  if(!needAuth()) return;
  const r = await apiPost('/api/guest',{action:act,vm_ids:[id]});
  handleJobResp(r);
}
async function batchGuest(act){
  if(!needAuth()) return;
  const ids = selectedIds();
  if(!ids.length) return alert('Centang minimal 1 VM dulu.');
  if((act==='upgrade_v56' || act==='upgrade_nongui') && !confirm(`Upgrade ${ids.length} VM ke v5.6` + (act==='upgrade_nongui'?' + Full Non-GUI (CMD Admin only)':'') + ` langsung dari win-install.ps1 lokal (0 KB download)?`)) return;
  const r = await apiPost('/api/guest',{action:act,vm_ids:ids});
  handleJobResp(r);
}

function moreAct(sel, id, name){
  const act = sel.value; sel.value='';
  if(!act) return;
  if(act==='start_gui' || act==='reset_soft' || act==='stop_soft') return singlePower(id, act);
  if(act==='fresh_install') return openInstall(id, name);
  if(act==='custom_cmd') return openCustomCmd([id], name);
  if(act==='link_cookie'){
    if(!needAuth()) return;
    modalIds=[id]; document.getElementById('mlTarget').textContent=name;
    document.getElementById('mlCookie').value=''; document.getElementById('mlName').value='';
    document.getElementById('mLink').style.display='flex'; return;
  }
  singleGuest(id, act);
}

function openProxy(id, name){
  if(!needAuth()) return;
  modalIds=[id]; document.getElementById('mpTarget').textContent=name;
  document.getElementById('mpVal').value='';
  document.getElementById('mProxy').style.display='flex';
}
async function submitProxy(){
  const px = document.getElementById('mpVal').value.trim();
  if(!px) return alert('Masukkan proxy baru.');
  closeModal('mProxy');
  const r = await apiPost('/api/guest',{action:'proxy_change',vm_ids:modalIds,proxy:px});
  handleJobResp(r);
}
async function submitLink(){
  const ck = document.getElementById('mlCookie').value.trim();
  const dn = document.getElementById('mlName').value.trim();
  if(!ck) return alert('Paste cookie header dulu.');
  closeModal('mLink');
  const r = await apiPost('/api/guest',{action:'link_cookie',vm_ids:modalIds,cookie:ck,device_name:dn});
  document.getElementById('mlCookie').value='';
  handleJobResp(r);
}
function openCustomCmd(ids, label){
  if(!needAuth()) return;
  if(!ids.length) return alert('Centang minimal 1 VM dulu.');
  modalIds=ids; document.getElementById('mcTarget').textContent=label||`${ids.length} VM`;
  document.getElementById('mCmd').style.display='flex';
}
async function submitCmd(){
  const cmd = document.getElementById('mcVal').value.trim();
  if(!cmd) return alert('Isi perintah PowerShell dulu.');
  closeModal('mCmd');
  const r = await apiPost('/api/guest',{action:'custom_cmd',vm_ids:modalIds,command:cmd});
  handleJobResp(r);
}
function suggestNextCloneName(){
  if(!fleet || !fleet.vms.length) return 'win-2.6';
  let bestPref = 'win-2.', bestNum = 0;
  fleet.vms.forEach(v=>{
    const m = /^([A-Za-z0-9_-]+\.)(\d+)$/.exec(v.name);
    if(m){
      const p = m[1], n = parseInt(m[2], 10);
      if(p > bestPref || (p === bestPref && n > bestNum)){ bestPref = p; bestNum = n; }
    }
  });
  return bestNum > 0 ? `${bestPref}${bestNum + 1}` : 'win-clone-1';
}
function updateClonePreview(){
  const base = (document.getElementById('mcName').value || '').trim();
  const cnt = Math.max(1, Math.min(10, parseInt(document.getElementById('mcCount').value, 10) || 1));
  const el = document.getElementById('mcPreview');
  if(!base){ el.textContent = ''; return; }
  const m = /^(.*?)(\d+)$/.exec(base);
  const arr = [];
  for(let k=0; k<cnt; k++){
    if(m && cnt > 1) arr.push(m[1] + (parseInt(m[2], 10) + k));
    else if(cnt > 1) arr.push(`${base}-${k+1}`);
    else arr.push(base);
  }
  el.textContent = `Akan dibuat (${arr.length}): ` + arr.join(', ');
}
function openCloneModal(preVmId){
  if(!fleet) return;
  const stopped = fleet.vms.filter(v => v.power === 'STOPPED');
  if(!stopped.length) return alert('Tidak ada VM yang STOPPED untuk dijadikan induk Linked Clone! Matikan dulu VM utama (mis. win-1).');
  const sel = document.getElementById('mcSrc');
  sel.innerHTML = stopped.map(v => `<option value="${esc(v.vm_id)}">${esc(v.name)} (${v.ram_mb}M)</option>`).join('');
  if(preVmId && stopped.some(v => v.vm_id === preVmId)){
    sel.value = preVmId;
  } else {
    const defTpl = stopped.find(v => /^win-1$/i.test(v.name)) || stopped[0];
    sel.value = defTpl.vm_id;
  }
  document.getElementById('mcName').value = suggestNextCloneName();
  document.getElementById('mcCount').value = '1';
  document.getElementById('mcRam').value = String((fleet.config && fleet.config.auto_diet_ram_mb) || 768);
  document.getElementById('mcStart').checked = false;
  updateClonePreview();
  document.getElementById('mClone').style.display = 'flex';
  setTimeout(()=>document.getElementById('mcName').focus(), 50);
}
async function submitClone(){
  const src = document.getElementById('mcSrc').value;
  const name = document.getElementById('mcName').value.trim();
  const cnt = Math.max(1, Math.min(10, parseInt(document.getElementById('mcCount').value, 10) || 1));
  const ram = parseInt(document.getElementById('mcRam').value, 10) || 0;
  const st = document.getElementById('mcStart').checked;
  if(!name) return alert('Masukkan nama VM baru.');
  closeModal('mClone');
  const r = await apiPost('/api/clone', {src_vm_id: src, name: name, count: cnt, ram_mb: ram, auto_start: st});
  handleJobResp(r);
}
function openDietModal(){
  const ids = selectedIds();
  if(!ids.length) return alert('Centang minimal 1 VM (yang STOPPED) dulu.');
  modalIds=ids; document.getElementById('mDiet').style.display='flex';
}
async function submitDiet(){
  const ram = parseInt(document.getElementById('mdRam').value, 10) || 0;
  closeModal('mDiet');
  const r = await apiPost('/api/diet',{vm_ids:modalIds,ram_mb:ram});
  handleJobResp(r);
}
function openSettings(){
  if(!fleet) return;
  document.getElementById('sRoot').value = fleet.config.vm_root;
  document.getElementById('sStag').value = fleet.config.stagger_sec;
  document.getElementById('sQ').value = fleet.config.max_hdd_queue;
  document.getElementById('sAutoDiet').checked = !!fleet.config.auto_diet;
  document.getElementById('sAutoRam').value = String(fleet.config.auto_diet_ram_mb || 0);
  document.getElementById('mSettings').style.display='flex';
}
async function saveSettings(){
  const r = await apiPost('/api/settings',{
    vm_root: document.getElementById('sRoot').value.trim(),
    stagger_sec: parseInt(document.getElementById('sStag').value,10)||30,
    max_hdd_queue: parseInt(document.getElementById('sQ').value,10)||6,
    auto_diet: document.getElementById('sAutoDiet').checked,
    auto_diet_ram_mb: parseInt(document.getElementById('sAutoRam').value,10)||0,
  });
  closeModal('mSettings');
  if(r.ok) refreshFleet(); else alert(r.error||'Gagal');
}

let termVmId = '';
let termVmName = '';
let termHist = [];
let termHistIdx = -1;
let termBusy = false;

function openTerm(id, name){
  if(!needAuth()) return;
  termVmId = id; termVmName = name;
  document.getElementById('mtTarget').textContent = name;
  const out = document.getElementById('termOut');
  out.textContent = `[Web CMD Terminal terhubung ke ${name} via VMware Tools]\n[i] Ketik perintah CMD/PowerShell lalu tekan Enter (panah Atas/Bawah untuk riwayat).\n\n`;
  document.getElementById('termIn').value = '';
  document.getElementById('mTerm').style.display = 'flex';
  setTimeout(()=>document.getElementById('termIn').focus(), 60);
}
function clearTerm(){
  document.getElementById('termOut').textContent = `[Terminal ${termVmName} dibersihkan]\n`;
}
function runTermPreset(cmd){
  document.getElementById('termIn').value = cmd;
  sendTermCmd();
}
function openInstallFromTerm(){
  closeModal('mTerm');
  openInstall(termVmId, termVmName);
}
async function sendTermCmd(){
  if(termBusy) return;
  const inp = document.getElementById('termIn');
  const cmd = inp.value.trim();
  if(!cmd) return;
  const sh = document.getElementById('mtShell').value;
  const out = document.getElementById('termOut');
  const btn = document.getElementById('termRunBtn');
  if(!termHist.length || termHist[termHist.length-1] !== cmd) termHist.push(cmd);
  termHistIdx = termHist.length;
  inp.value = '';
  const prompt = sh === 'cmd' ? 'C:\\Windows\\System32> ' : 'PS> ';
  out.textContent += prompt + cmd + '\n';
  out.scrollTop = out.scrollHeight;
  termBusy = true; btn.disabled = true; btn.textContent = 'Running...';
  try{
    const r = await apiPost('/api/term', {vm_id: termVmId, shell: sh, command: cmd});
    if(r.output){ out.textContent += r.output + '\n'; }
    else if(r.error){ out.textContent += '[ERROR] ' + r.error + '\n'; }
    out.textContent += '\n';
  } catch(e){
    out.textContent += '[ERROR] Gagal menghubungi server dashboard.\n\n';
  } finally {
    termBusy = false; btn.disabled = false; btn.textContent = 'Jalankan';
    out.scrollTop = out.scrollHeight;
    inp.focus();
  }
}
document.getElementById('termIn').addEventListener('keydown', e=>{
  if(e.key === 'Enter'){ e.preventDefault(); sendTermCmd(); }
  else if(e.key === 'ArrowUp'){
    if(termHist.length && termHistIdx > 0){ e.preventDefault(); termHistIdx--; e.target.value = termHist[termHistIdx]; }
  } else if(e.key === 'ArrowDown'){
    if(termHistIdx < termHist.length - 1){ e.preventDefault(); termHistIdx++; e.target.value = termHist[termHistIdx]; }
    else { termHistIdx = termHist.length; e.target.value = ''; }
  }
});

function openInstall(id, name){
  if(!needAuth()) return;
  modalIds = [id];
  document.getElementById('miTarget').textContent = name;
  document.getElementById('miProxy').value = '';
  document.getElementById('miCookie').value = '';
  document.getElementById('miDevName').value = name;
  document.getElementById('miNonGui').checked = true;
  document.getElementById('miReboot').checked = true;
  document.getElementById('mInstall').style.display = 'flex';
}
async function submitInstall(){
  const px = document.getElementById('miProxy').value.trim();
  const ck = document.getElementById('miCookie').value.trim();
  const dn = document.getElementById('miDevName').value.trim();
  const ng = document.getElementById('miNonGui').checked;
  const rb = document.getElementById('miReboot').checked;
  if(!px) return alert('Masukkan proxy dulu.');
  closeModal('mInstall');
  const r = await apiPost('/api/guest', {
    action: 'fresh_install',
    vm_ids: modalIds,
    proxy: px,
    cookie: ck,
    device_name: dn,
    apply_nongui: ng,
    auto_reboot: rb,
  });
  document.getElementById('miCookie').value = '';
  handleJobResp(r);
}
async function addDefenderExclusion(){
  const r = await apiPost('/api/defender_exclude');
  alert(r.ok ? r.message : ('Gagal: ' + (r.error||'')));
}
function closeModal(id){document.getElementById(id).style.display='none';}
function exportCsv(){window.location.href='/api/export.csv';}

let hadRunningJob = false;
function handleJobResp(r){
  if(!r.ok) return alert(r.error||'Gagal menjalankan aksi');
  hadRunningJob = true;
  refreshJobs(r.job_id);
}
async function refreshJobs(selectId){
  try{
    const r = await fetch('/api/jobs');
    const j = await r.json();
    jobsCache = j.jobs || [];
    const sel = document.getElementById('jobSelect');
    const cur = selectId || sel.value || (jobsCache[0] && jobsCache[0].id) || '';
    sel.innerHTML = jobsCache.map(x=>`<option value="${esc(x.id)}">[${esc(x.status)}] ${esc(x.started)} - ${esc(x.title)}</option>`).join('');
    if(cur) sel.value = cur;
    renderActiveJob();
    const anyRun = jobsCache.some(x=>x.status==='running');
    if(hadRunningJob && !anyRun){
      hadRunningJob = false;
      setTimeout(refreshFleet, 700);
    } else if(anyRun){
      hadRunningJob = true;
    }
  } catch(e){}
}
function renderActiveJob(){
  const id = document.getElementById('jobSelect').value;
  const j = jobsCache.find(x=>x.id===id);
  if(!j) return;
  document.getElementById('jobTitle').textContent = `${j.title} (${j.status}${j.finished?' @ '+j.finished:''})`;
  const pre = document.getElementById('jobLog');
  pre.textContent = (j.logs && j.logs.length) ? j.logs.join('\n') : '(menunggu output...)';
  pre.scrollTop = pre.scrollHeight;
}

function setupAutoRef(){
  if(refTimer) clearInterval(refTimer);
  const ms = parseInt(document.getElementById('autoRef').value,10)||0;
  if(ms>0) refTimer = setInterval(refreshFleet, ms);
}
document.getElementById('autoRef').addEventListener('change', setupAutoRef);
setInterval(()=>{ if(jobsCache.some(x=>x.status==='running')) refreshJobs(); }, 1500);
refreshFleet();
refreshJobs();
setupAutoRef();
</script>
</body>
</html>
"""


class FleetHandler(BaseHTTPRequestHandler):
    server_port = DEFAULT_PORT

    def log_message(self, fmt, *args):
        return

    def _valid_host(self):
        host = (self.headers.get("Host") or "").strip().lower()
        allowed = {f"127.0.0.1:{self.server_port}", f"localhost:{self.server_port}"}
        return host in allowed

    def _send_json(self, code, obj):
        body = json.dumps(obj).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _read_json(self):
        length = int(self.headers.get("Content-Length") or 0)
        if length <= 0 or length > 2 * 1024 * 1024:
            return {}
        return json.loads(self.rfile.read(length).decode("utf-8"))

    def do_GET(self):
        if not self._valid_host():
            self._send_json(403, {"ok": False, "error": "Invalid Host header"})
            return
        path = urllib.parse.urlparse(self.path).path
        if path in ("/", "/index.html"):
            html = HTML_PAGE.replace("__APP_VER__", APP_VER).replace("__CSRF_TOKEN__", CSRF_TOKEN).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
        elif path == "/api/fleet":
            self._send_json(200, collect_fleet_snapshot())
        elif path == "/api/jobs":
            with LOCK:
                jlist = [JOBS[jid] for jid in JOB_ORDER if jid in JOBS]
            self._send_json(200, {"ok": True, "jobs": jlist})
        elif path == "/api/export.csv":
            snap = collect_fleet_snapshot()
            buf = io.StringIO()
            cols = ["name", "power", "state", "ram_mb", "diet_ok", "guest_ram", "egress_ip", "isp", "country", "jscid", "smartsni", "ip_status", "version", "age_str", "proxy", "proxy_down", "uuid"]
            w = csv.DictWriter(buf, fieldnames=cols, extrasaction="ignore")
            w.writeheader()
            for r in snap["vms"]:
                w.writerow(r)
            data = buf.getvalue().encode("utf-8-sig")
            self.send_response(200)
            self.send_header("Content-Type", "text/csv; charset=utf-8")
            self.send_header("Content-Disposition", 'attachment; filename="earnapp-fleet.csv"')
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)
        else:
            self._send_json(404, {"ok": False, "error": "Not found"})

    def do_POST(self):
        if not self._valid_host():
            self._send_json(403, {"ok": False, "error": "Invalid Host header"})
            return
        got_csrf = self.headers.get("X-CSRF-Token") or ""
        if not hmac.compare_digest(got_csrf, CSRF_TOKEN):
            self._send_json(403, {"ok": False, "error": "Invalid CSRF token"})
            return
        path = urllib.parse.urlparse(self.path).path
        try:
            body = self._read_json()
        except Exception:
            self._send_json(400, {"ok": False, "error": "Invalid JSON"})
            return

        if path == "/api/auth":
            u = str(body.get("user") or "").strip()
            p = str(body.get("pass") or "")
            if not u:
                self._send_json(400, {"ok": False, "error": "Username Windows VM wajib diisi."})
                return
            with LOCK:
                STATE["guest_user"] = u
                STATE["guest_pass"] = p
            self._send_json(200, {"ok": True})
        elif path == "/api/auth/clear":
            with LOCK:
                STATE["guest_user"] = ""
                STATE["guest_pass"] = ""
            self._send_json(200, {"ok": True})
        elif path == "/api/settings":
            vr = str(body.get("vm_root") or "").strip()
            if not vr or not os.path.isdir(vr):
                self._send_json(400, {"ok": False, "error": f"Folder tidak ditemukan: {vr}"})
                return
            with LOCK:
                STATE["vm_root"] = vr
                STATE["stagger_sec"] = max(5, min(120, int(body.get("stagger_sec") or 30)))
                STATE["max_hdd_queue"] = max(1, min(50, int(body.get("max_hdd_queue") or 6)))
                STATE["min_free_ram_mb"] = 0
                if "auto_diet" in body:
                    STATE["auto_diet"] = bool(body.get("auto_diet"))
                if "auto_diet_ram_mb" in body:
                    arm = int(body.get("auto_diet_ram_mb") or 0)
                    STATE["auto_diet_ram_mb"] = arm if (arm == 0 or (512 <= arm <= 8192)) else 768
            self._send_json(200, {"ok": True})
        elif path == "/api/defender_exclude":
            with LOCK:
                vr = STATE["vm_root"]
            try:
                r = subprocess.run(
                    ["powershell", "-NoProfile", "-Command", f"Add-MpPreference -ExclusionPath '{vr.replace(chr(39), chr(39)*2)}' -ErrorAction Stop"],
                    capture_output=True, text=True, timeout=15, creationflags=0x08000000,
                )
                if r.returncode == 0:
                    self._send_json(200, {"ok": True, "message": f"Berhasil menambahkan '{vr}' ke Windows Defender Exclusion!"})
                else:
                    self._send_json(400, {"ok": False, "error": (r.stderr or r.stdout or "Butuh Run as Administrator!").strip()})
            except Exception as e:
                self._send_json(500, {"ok": False, "error": str(e)})
        elif path == "/api/power":
            action = str(body.get("action") or "")
            if action not in ("start_nogui", "start_gui", "stop_soft", "stop_hard", "reset_soft"):
                self._send_json(400, {"ok": False, "error": "Aksi power tidak valid"})
                return
            targets = resolve_allowed_vmx(body.get("vm_ids") or [])
            if not targets:
                self._send_json(400, {"ok": False, "error": "Tidak ada VM valid yang dipilih."})
                return
            jid = create_job(f"{action} ({len(targets)} VM)")
            threading.Thread(target=worker_power, args=(jid, action, targets), daemon=True).start()
            self._send_json(200, {"ok": True, "job_id": jid})
        elif path == "/api/clone":
            src_id = str(body.get("src_vm_id") or "")
            targets = resolve_allowed_vmx([src_id])
            if not targets:
                self._send_json(400, {"ok": False, "error": "VM induk tidak ditemukan."})
                return
            src_vmx, src_info = targets[0]
            if os.path.normcase(os.path.abspath(src_vmx)) in list_running_vmx():
                self._send_json(400, {"ok": False, "error": f"VM induk '{src_info['name']}' sedang RUNNING! Power Off dulu sebelum Linked Clone."})
                return
            if src_info.get("suspended"):
                self._send_json(400, {"ok": False, "error": f"VM induk '{src_info['name']}' sedang SUSPENDED! Matikan penuh dulu."})
                return
            clone_names, name_err = build_clone_names(body.get("name"), body.get("count") or 1)
            if name_err:
                self._send_json(400, {"ok": False, "error": name_err})
                return
            with LOCK:
                vm_root = STATE["vm_root"]
            root_abs = os.path.abspath(vm_root)
            existing_names = {inf["name"].lower() for _, inf in discover_fleet_vmx()}
            for cn in clone_names:
                dst_abs = os.path.abspath(os.path.join(root_abs, cn))
                if os.path.commonpath([root_abs, dst_abs]) != root_abs or dst_abs == root_abs:
                    self._send_json(400, {"ok": False, "error": f"Path tidak aman untuk '{cn}'."})
                    return
                if os.path.exists(dst_abs) or cn.lower() in existing_names:
                    self._send_json(400, {"ok": False, "error": f"VM / folder '{cn}' sudah ada!"})
                    return
            ram_mb = int(body.get("ram_mb") or 0)
            if ram_mb and (ram_mb < 512 or ram_mb > 8192):
                self._send_json(400, {"ok": False, "error": "RAM harus 512-8192 MB."})
                return
            auto_start = bool(body.get("auto_start", False))
            jid = create_job(f"linked_clone ({src_info['name']} -> {', '.join(clone_names[:2])}{'...' if len(clone_names)>2 else ''})")
            threading.Thread(
                target=worker_clone,
                args=(jid, src_vmx, src_info["name"], root_abs, clone_names, ram_mb, auto_start),
                daemon=True,
            ).start()
            self._send_json(200, {"ok": True, "job_id": jid, "names": clone_names})
        elif path == "/api/diet":
            targets = resolve_allowed_vmx(body.get("vm_ids") or [])
            if not targets:
                self._send_json(400, {"ok": False, "error": "Tidak ada VM valid yang dipilih."})
                return
            ram_mb = int(body.get("ram_mb") or 0)
            if ram_mb and (ram_mb < 512 or ram_mb > 8192):
                self._send_json(400, {"ok": False, "error": "RAM harus 512-8192 MB."})
                return
            jid = create_job(f"diet_vmx ({len(targets)} VM" + (f", {ram_mb}M" if ram_mb else "") + ")")
            threading.Thread(target=worker_diet, args=(jid, targets, ram_mb), daemon=True).start()
            self._send_json(200, {"ok": True, "job_id": jid})
        elif path == "/api/term":
            gu, gp = get_guest_creds()
            if not gu:
                self._send_json(400, {"ok": False, "error": "Isi Guest User (dan Password bila ada) di panel atas terlebih dahulu!"})
                return
            vid = str(body.get("vm_id") or "")
            targets = resolve_allowed_vmx([vid])
            if not targets:
                self._send_json(400, {"ok": False, "error": "VM tidak ditemukan."})
                return
            cmd_text = str(body.get("command") or "").strip()
            if not cmd_text:
                self._send_json(400, {"ok": False, "error": "Perintah kosong."})
                return
            shell = str(body.get("shell") or "cmd").lower()
            vmx_p, info = targets[0]
            t0 = time.time()
            if shell == "cmd":
                bat_b64 = base64.b64encode(("@echo off\r\n" + cmd_text + "\r\n").encode("utf-8")).decode("ascii")
                ps_body = (
                    "$bf = Join-Path $env:TEMP ('reacmd_' + [guid]::NewGuid().ToString('N').Substring(0,8) + '.cmd')\n"
                    f"[IO.File]::WriteAllBytes($bf, [Convert]::FromBase64String('{bat_b64}'))\n"
                    "try { & cmd.exe /c $bf } finally { Remove-Item -Path $bf -Force -EA SilentlyContinue }\n"
                )
            else:
                ps_body = cmd_text
            ok, out_txt = run_guest_ps(vmx_p, info["name"], ps_body, timeout_sec=120)
            ms = int((time.time() - t0) * 1000)
            self._send_json(200, {"ok": ok, "output": out_txt, "ms": ms})
        elif path == "/api/guest":
            action = str(body.get("action") or "")
            if action not in ("status", "nongui", "upgrade_nongui", "fresh_install", "gui_on", "proxy_change", "link_cookie", "new_node", "upgrade_v56", "custom_cmd"):
                self._send_json(400, {"ok": False, "error": "Aksi guest tidak valid"})
                return
            gu, gp = get_guest_creds()
            if not gu:
                self._send_json(400, {"ok": False, "error": "Isi Guest User (dan Password bila ada) di panel atas terlebih dahulu!"})
                return
            targets = resolve_allowed_vmx(body.get("vm_ids") or [])
            if not targets:
                self._send_json(400, {"ok": False, "error": "Tidak ada VM valid yang dipilih."})
                return
            jid = create_job(f"guest:{action} ({len(targets)} VM)")
            params = {
                "proxy": body.get("proxy", ""),
                "cookie": body.get("cookie", ""),
                "device_name": body.get("device_name", ""),
                "command": body.get("command", ""),
                "apply_nongui": body.get("apply_nongui", True),
                "auto_reboot": body.get("auto_reboot", False),
            }
            threading.Thread(target=worker_guest_action, args=(jid, action, targets, params), daemon=True).start()
            self._send_json(200, {"ok": True, "job_id": jid})
        else:
            self._send_json(404, {"ok": False, "error": "Not found"})


def pick_free_port(preferred):
    for p in range(preferred, preferred + 20):
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
            try:
                s.bind(("127.0.0.1", p))
                return p
            except OSError:
                continue
    return 0


def main():
    parser = argparse.ArgumentParser(description=f"REA-EarnApp Fleet Control Web Dashboard ({APP_VER})")
    parser.add_argument("--vm-root", default=DEFAULT_VM_ROOT)
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    parser.add_argument("--no-browser", action="store_true")
    args = parser.parse_args()

    STATE["vm_root"] = args.vm_root
    port = pick_free_port(args.port)
    if not port:
        print("[ERROR] Tidak ada port localhost kosong di rentang tersebut.", file=sys.stderr)
        sys.exit(1)
    FleetHandler.server_port = port
    srv = ThreadingHTTPServer(("127.0.0.1", port), FleetHandler)
    url = f"http://127.0.0.1:{port}/"
    print("=" * 68)
    print(f"  REA-EARNAPP FLEET CONTROL WEB DASHBOARD ({APP_VER})")
    print(f"  URL       : {url}  (LOCALHOST ONLY - aman dari LAN/internet)")
    print(f"  VM Folder : {STATE['vm_root']}")
    print(f"  vmrun.exe : {VMRUN_EXE or 'TIDAK DITEMUKAN'}")
    print("  Tekan Ctrl+C untuk mematikan dashboard.")
    print("=" * 68)
    if not args.no_browser:
        threading.Timer(0.8, lambda: webbrowser.open(url)).start()
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        print("\n[*] Dashboard ditutup. Credentials RAM dibersihkan.")
    finally:
        srv.server_close()


if __name__ == "__main__":
    main()
