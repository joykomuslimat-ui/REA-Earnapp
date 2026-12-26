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

APP_VER = "v6.3"
SCRIPT_DIR = Path(__file__).resolve().parent
WIN_INSTALL_LOCAL = SCRIPT_DIR / "win-install.ps1"
DIET_VMX_LOCAL = SCRIPT_DIR / "diet-vmx.ps1"
DEFAULT_VM_ROOT = r"E:\Virtual Machine"
DEFAULT_PORT = 18787
CSRF_TOKEN = secrets.token_urlsafe(24)

LOCK = threading.Lock()
AUTO_DIET_LOCK = threading.Lock()
AUTO_DIET_COOLDOWN = {}
LAST_GOOD_GUESTVAR = {}
WD_SESSIONS = {}
STATE = {
    "vm_root": DEFAULT_VM_ROOT,
    "stagger_sec": 30,
    "max_hdd_queue": 6,
    "min_free_ram_mb": 0,
    "auto_diet": True,
    "auto_diet_ram_mb": 768,
    "wd_return_ram_mb": 768,
    "guest_user": "",
    "guest_pass": "",
}
JOBS = {}
JOB_ORDER = []
JOB_CANCEL = {}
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


def run_vmrun(args, timeout=15, host_type="ws", secret_mask="", cancel_event=None):
    if not VMRUN_EXE:
        return (-1, "", "vmrun.exe not found on Host PC")
    cmd = [VMRUN_EXE, "-T", host_type] + list(args)
    if cancel_event is None:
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

    if cancel_event.is_set():
        return (-4, "", "dibatalkan oleh pengguna")
    p = None
    t0 = time.time()
    try:
        p = subprocess.Popen(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            creationflags=0x08000000,
        )
        while True:
            if cancel_event.is_set():
                try:
                    p.kill()
                except Exception:
                    pass
                try:
                    p.communicate(timeout=2)
                except Exception:
                    pass
                return (-4, "", "dibatalkan oleh pengguna")
            rem = timeout - (time.time() - t0)
            if rem <= 0:
                try:
                    p.kill()
                except Exception:
                    pass
                try:
                    p.communicate(timeout=2)
                except Exception:
                    pass
                return (-2, "", f"vmrun timeout after {timeout}s")
            try:
                out_raw, err_raw = p.communicate(timeout=min(0.4, rem))
                out = (out_raw or "").strip()
                err = (err_raw or "").strip()
                if secret_mask:
                    out = out.replace(secret_mask, "********")
                    err = err.replace(secret_mask, "********")
                return (p.returncode, out, err)
            except subprocess.TimeoutExpired:
                continue
    except Exception as e:
        if p is not None:
            try:
                p.kill()
            except Exception:
                pass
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
    vm_id = os.path.normcase(os.path.abspath(vmx_path))
    exclude_def = bool(re.search(r"(?i)rusak|broken|corrupt|template|base-clean", name))
    with LOCK:
        in_wd = vm_id in WD_SESSIONS
    row = {
        "vm_id": vm_id,
        "vmx_path": vmx_path,
        "name": name,
        "power": "RUNNING" if is_running else ("SUSPENDED" if info["suspended"] else "STOPPED"),
        "ram_mb": info["ram_mb"],
        "diet_ok": info["diet_ok"],
        "wd_mode": bool(in_wd or info["ram_mb"] >= 1536),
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
    for tout in (9, 8):
        rc, out, _ = run_vmrun(["readVariable", vmx_path, "guestVar", "earnapp"], timeout=tout, host_type="ws")
        if rc == 0 and out:
            dec = decode_guestinfo(out)
            if dec:
                return dec
    rc2, out2, _ = run_vmrun(["readVariable", vmx_path, "guestVar", "earnapp"], timeout=5, host_type="player")
    if rc2 == 0 and out2:
        return decode_guestinfo(out2)
    return None


def collect_fleet_snapshot():
    discovered = discover_fleet_vmx()
    running_set = list_running_vmx()
    running_paths = [p for p, _ in discovered if os.path.normcase(os.path.abspath(p)) in running_set]

    payload_map = {}
    if running_paths:
        max_w = min(6, max(2, len(running_paths)))
        with concurrent.futures.ThreadPoolExecutor(max_workers=max_w) as ex:
            futs = {ex.submit(read_guestvar_single, p): p for p in running_paths}
            for fut in concurrent.futures.as_completed(futs):
                p = futs[fut]
                norm_p = os.path.normcase(os.path.abspath(p))
                try:
                    payload_map[norm_p] = fut.result()
                except Exception:
                    payload_map[norm_p] = None

    now_ts = time.time()
    with LOCK:
        for k in list(LAST_GOOD_GUESTVAR.keys()):
            if k not in running_set:
                LAST_GOOD_GUESTVAR.pop(k, None)
        for norm_p, val in list(payload_map.items()):
            if val:
                LAST_GOOD_GUESTVAR[norm_p] = (now_ts, val)
            elif norm_p in LAST_GOOD_GUESTVAR:
                prev_ts, prev_val = LAST_GOOD_GUESTVAR[norm_p]
                if now_ts - prev_ts <= 600:
                    payload_map[norm_p] = prev_val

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
            "wd_return_ram_mb": int(STATE["wd_return_ram_mb"]),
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


ACTION_LABELS = {
    "start_nogui": "Start NOGUI",
    "start_gui": "Buka GUI",
    "stop_soft": "Stop Soft",
    "stop_hard": "Power Off",
    "reset_soft": "Reboot",
    "status": "Status Detail",
    "nongui": "Full Non-GUI",
    "upgrade_nongui": "Upgrade v5.6 + Non-GUI",
    "fresh_install": "Install Baru v5.6",
    "gui_on": "Pulihkan GUI",
    "proxy_change": "Ganti Proxy",
    "link_cookie": "Auto-Link Akun",
    "new_node": "Reset UUID Baru",
    "upgrade_v56": "Upgrade v5.6",
    "custom_cmd": "Batch PowerShell",
}


def target_label(targets):
    if not targets:
        return "0 VM"
    if len(targets) == 1:
        return targets[0][1]["name"]
    if len(targets) == 2:
        return f"{targets[0][1]['name']}, {targets[1][1]['name']}"
    return f"{len(targets)} VM"


def create_job(title):
    jid = uuid.uuid4().hex[:10]
    now = time.time()
    with LOCK:
        JOBS[jid] = {
            "id": jid,
            "title": title,
            "status": "running",
            "started": time.strftime("%H:%M:%S"),
            "started_ts": round(now, 1),
            "finished": "",
            "finished_ts": 0,
            "logs": [],
        }
        JOB_CANCEL[jid] = threading.Event()
        JOB_ORDER.insert(0, jid)
        while len(JOB_ORDER) > MAX_JOBS:
            old_id = JOB_ORDER.pop()
            JOBS.pop(old_id, None)
            JOB_CANCEL.pop(old_id, None)
    return jid


def get_job_cancel(jid):
    if not jid:
        return None
    with LOCK:
        return JOB_CANCEL.get(jid)


def is_job_cancelled(jid):
    ev = get_job_cancel(jid)
    return bool(ev and ev.is_set())


def cancel_job(jid):
    with LOCK:
        j = JOBS.get(jid)
        ev = JOB_CANCEL.get(jid)
        if not j:
            return (False, "Job tidak ditemukan.")
        if j.get("status") != "running":
            return (False, "Proses ini sudah selesai.")
        if ev is not None:
            ev.set()
    job_log(jid, "[!] Permintaan hentikan proses diterima -- membatalkan & membersihkan proses di VM...")
    return (True, "OK")


def job_log(jid, msg):
    line = f"[{time.strftime('%H:%M:%S')}] {msg}"
    with LOCK:
        if jid in JOBS:
            JOBS[jid]["logs"].append(line)
            if len(JOBS[jid]["logs"]) > 800:
                JOBS[jid]["logs"] = JOBS[jid]["logs"][-800:]


def job_finish(jid, status="done"):
    with LOCK:
        if jid in JOBS:
            ev = JOB_CANCEL.get(jid)
            if ev is not None and ev.is_set():
                status = "cancelled"
            JOBS[jid]["status"] = status
            JOBS[jid]["finished"] = time.strftime("%H:%M:%S")
            JOBS[jid]["finished_ts"] = round(time.time(), 1)


def get_guest_creds():
    with LOCK:
        return (STATE["guest_user"], STATE["guest_pass"])


def run_guest_ps(
    vmx_path,
    vm_name,
    ps_body,
    timeout_sec=120,
    extra_files=None,
    secret_mask="",
    jid=None,
    extra_masks=None,
    stream_live=False,
):
    gu, gp = get_guest_creds()
    masks = [m for m in ([gp, secret_mask] + list(extra_masks or [])) if m]

    def _mask(txt):
        if not txt:
            return txt
        for m in masks:
            txt = txt.replace(m, "********")
        return txt

    def _fail(msg):
        m = _mask(msg)
        if stream_live and jid:
            job_log(jid, f"  [X] {m}")
        return (False, m)

    if not gu:
        return _fail("Guest Auth belum diisi! Klik tombol 'Guest Auth' di kanan atas lalu isi Username & Password Windows VM.")

    tag = uuid.uuid4().hex[:8]
    g_script = rf"C:\Windows\Temp\reafw_{tag}.ps1"
    g_out = rf"C:\Windows\Temp\reafw_{tag}.out.txt"
    h_script_fd, h_script = tempfile.mkstemp(prefix=f"reafw_{tag}_", suffix=".ps1")
    h_out = os.path.join(tempfile.gettempdir(), f"reafw_{tag}_out.txt")
    h_poll = os.path.join(tempfile.gettempdir(), f"reafw_{tag}_poll.txt")
    uploaded_extras = []

    # Capture ALL PowerShell streams (*>&1 includes Write-Host stream 6) and flush line-by-line immediately
    wrapper = (
        "$ErrorActionPreference = 'Continue'\n"
        "$ProgressPreference = 'SilentlyContinue'\n"
        "$InformationPreference = 'Continue'\n"
        f"$__out = '{g_out}'\n"
        "$__u8 = New-Object System.Text.UTF8Encoding($false)\n"
        "$__last = ''\n"
        "try {\n"
        "  & {\n"
        + ps_body
        + "\n  } *>&1 | Out-String -Stream -Width 160 | ForEach-Object {\n"
        "    $__clean = ($_ -replace '^\\r+', '').TrimEnd(\"`r\", ' ')\n"
        "    if ($__clean -eq '' -and $__last -eq '') { return }\n"
        "    $__last = $__clean\n"
        "    [System.IO.File]::AppendAllText($__out, $__clean + \"`r`n\", $__u8)\n"
        "  }\n"
        "} catch {\n"
        "  [System.IO.File]::AppendAllText($__out, ('[ERROR] ' + $_.ToString() + \"`r`n\"), $__u8)\n"
        "} finally {\n"
        f"  Remove-Item -Path '{g_script}' -Force -EA SilentlyContinue\n"
        "}\n"
    )
    try:
        with os.fdopen(h_script_fd, "w", encoding="utf-8", newline="\r\n") as f:
            f.write(wrapper)

        if extra_files:
            if stream_live and jid:
                job_log(jid, f"  [*] Mengirim {len(extra_files)} file pendukung ke {vm_name}...")
            for h_src, g_dst in extra_files:
                rc_up, out_up, err_up = run_vmrun(
                    ["-gu", gu, "-gp", gp, "copyFileFromHostToGuest", vmx_path, h_src, g_dst],
                    timeout=90,
                    secret_mask=gp,
                )
                if rc_up != 0:
                    hint = ""
                    if re.search(r"(?i)invalid user|authentication|login", err_up + out_up):
                        hint = " -- Cek Guest Auth atau set password VM via CMD Admin (net user Admin 1234)."
                    return _fail(f"Gagal upload file ke {vm_name}: {err_up or out_up}{hint}")
                uploaded_extras.append(g_dst)

        rc, out, err = run_vmrun(
            ["-gu", gu, "-gp", gp, "copyFileFromHostToGuest", vmx_path, h_script, g_script],
            timeout=30,
            secret_mask=gp,
        )
        if rc != 0:
            hint = ""
            if re.search(r"(?i)invalid user|authentication|login", err + out):
                hint = " -- Cek Guest Auth atau set password VM via CMD Admin (net user Admin 1234)."
            return _fail(f"Gagal upload script ke {vm_name}: {err or out}{hint}")

        if jid:
            job_log(jid, f"  [*] Menjalankan perintah di dalam {vm_name} (streaming log aktif)...")

        sent_lines = [0]
        tail_stop = threading.Event()
        tail_thread = None
        cancel_ev = get_job_cancel(jid) if jid else None

        def _read_guest_lines(dest_path, copy_timeout=12):
            rc_c, _, _ = run_vmrun(
                ["-gu", gu, "-gp", gp, "copyFileFromGuestToHost", vmx_path, g_out, dest_path],
                timeout=copy_timeout,
                secret_mask=gp,
            )
            if rc_c != 0 or not os.path.isfile(dest_path):
                return None
            raw = Path(dest_path).read_text(encoding="utf-8", errors="replace")
            return raw.splitlines()

        if stream_live and jid:
            def _tail_worker():
                while not tail_stop.wait(2.5):
                    if cancel_ev and cancel_ev.is_set():
                        break
                    lns = _read_guest_lines(h_poll, copy_timeout=10)
                    if not lns:
                        continue
                    if len(lns) > sent_lines[0]:
                        for ln in lns[sent_lines[0]:]:
                            cl = _mask(ln.rstrip())
                            if cl:
                                job_log(jid, f"  {cl}")
                        sent_lines[0] = len(lns)

            tail_thread = threading.Thread(target=_tail_worker, daemon=True)
            tail_thread.start()

        try:
            rc2, out2, err2 = run_vmrun(
                [
                    "-gu", gu, "-gp", gp, "runProgramInGuest", vmx_path,
                    r"C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe",
                    "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", g_script,
                ],
                timeout=timeout_sec,
                secret_mask=gp,
                cancel_event=cancel_ev,
            )
        finally:
            if tail_thread is not None:
                tail_stop.set()
                tail_thread.join(timeout=15)

        if rc2 == -4:
            if stream_live and jid:
                job_log(jid, f"  [!] Menghentikan script di dalam {vm_name} (Kill-Switch & EarnAppTunnel tetap aman)...")
            kill_ps = (
                f"Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" -EA SilentlyContinue | ForEach-Object {{ "
                f"if ($_.ProcessId -ne $PID -and $_.CommandLine -match 'reafw_{tag}|win-install-') {{ "
                f"Stop-Process -Id $_.ProcessId -Force -EA SilentlyContinue }} }}"
            )
            run_vmrun(
                [
                    "-gu", gu, "-gp", gp, "runProgramInGuest", vmx_path,
                    r"C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe",
                    "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command", kill_ps,
                ],
                timeout=20,
                secret_mask=gp,
            )
            run_vmrun(["-gu", gu, "-gp", gp, "deleteFileInGuest", vmx_path, g_script], timeout=10, secret_mask=gp)
            run_vmrun(["-gu", gu, "-gp", gp, "deleteFileInGuest", vmx_path, g_out], timeout=10, secret_mask=gp)
            for g_extra in uploaded_extras:
                run_vmrun(["-gu", gu, "-gp", gp, "deleteFileInGuest", vmx_path, g_extra], timeout=10, secret_mask=gp)
            if stream_live and jid:
                job_log(jid, f"  [!] Proses pada {vm_name} berhasil dibatalkan.")
            return (False, "Dibatalkan oleh pengguna")

        final_lines = _read_guest_lines(h_out, copy_timeout=25) or []
        output_text = _mask("\n".join(final_lines).strip())

        if stream_live and jid:
            if len(final_lines) > sent_lines[0]:
                for ln in final_lines[sent_lines[0]:]:
                    cl = _mask(ln.rstrip())
                    if cl:
                        job_log(jid, f"  {cl}")
                sent_lines[0] = len(final_lines)
            if rc2 == -2:
                job_log(jid, f"  [X] Batas waktu {timeout_sec}s tercapai ({vm_name} lambat / RAM terlalu kecil atau HDD sibuk). Pastikan RAM VM minimal 768 MB saat install lalu ulangi.")
            elif rc2 != 0 and sent_lines[0] == 0:
                job_log(jid, f"  [X] vmrun error ({rc2}): {_mask(err2 or out2)}")
            elif sent_lines[0] == 0:
                job_log(jid, "  [i] Perintah selesai (tidak ada output teks tambahan).")

        # Best-effort delete guest output & any leftover uploaded files
        run_vmrun(["-gu", gu, "-gp", gp, "deleteFileInGuest", vmx_path, g_out], timeout=10, secret_mask=gp)
        for g_extra in uploaded_extras:
            run_vmrun(["-gu", gu, "-gp", gp, "deleteFileInGuest", vmx_path, g_extra], timeout=10, secret_mask=gp)

        if rc2 != 0 and not output_text:
            return (False, f"vmrun error ({rc2}): {_mask(err2 or out2)}")
        return (rc2 == 0, output_text or "(Selesai tanpa output)")
    finally:
        for p in (h_script, h_out, h_poll):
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
        jid = create_job(f"Auto-Diet - {len(items)} VM baru")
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
        gu, gp = get_guest_creds()
        mode = "hard" if action == "stop_hard" else "soft"
        verb = "reset" if action == "reset_soft" else "stop"
        tout = 25 if mode == "hard" else 25
        def _do_pwr(item):
            idx, vmx, info = item
            nm = info["name"]
            if action == "reset_soft":
                job_log(jid, f"[{idx}/{len(targets)}] REBOOT {nm}...")
                if gu:
                    rc_r, _, _ = run_vmrun(
                        ["-gu", gu, "-gp", gp, "runProgramInGuest", vmx, "-noWait", r"C:\Windows\System32\shutdown.exe", "/r", "/t", "0", "/f"],
                        timeout=15, secret_mask=gp,
                    )
                    if rc_r == 0:
                        job_log(jid, f"  [+] {nm}: Reboot bersih (shutdown /r /f) terkirim -- Registry & NTFS tersimpan aman!")
                        return True
                rc, out, err = run_vmrun(["reset", vmx, "soft"], timeout=25)
                if rc == 0:
                    job_log(jid, f"  [+] {nm}: REBOOT (soft) OK")
                    return True
                job_log(jid, f"  [!] {nm}: Reboot soft macet -> fallback Power Off + Start NOGUI...")
                rc_s, _, err_s = run_vmrun(["stop", vmx, "hard"], timeout=25)
                if rc_s == 0:
                    time.sleep(2)
                    rc_u, _, err_u = run_vmrun(["start", vmx, "nogui"], timeout=60)
                    if rc_u == 0:
                        job_log(jid, f"  [+] {nm}: Power Off + Start NOGUI OK")
                        return True
                    job_log(jid, f"  [X] {nm}: Gagal start ulang ({err_u})")
                    return False
                job_log(jid, f"  [X] {nm}: {err_s or err or out}")
                return False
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
        if is_job_cancelled(jid):
            job_log(jid, "[!] Proses dibatalkan -- sisa VM dilewati.")
            break
        name = info["name"]
        if action == "start_nogui":
            ensure_diet_before_start(jid, vmx, name)
            free_mb, _, _ = get_host_ram_mb()
            if idx > 1:
                q = get_hdd_queue_fast()
                waited = 0
                while q > max_q and waited < 60 and not is_job_cancelled(jid):
                    time.sleep(5)
                    waited += 5
                    q = get_hdd_queue_fast()
                if is_job_cancelled(jid):
                    job_log(jid, "[!] Proses dibatalkan.")
                    break
                job_log(jid, f"  [HDD-wait {waited}s] Queue={q} | Host RAM Free={free_mb}MB")
            job_log(jid, f"[{idx}/{len(targets)}] Starting {name} (nogui)...")
            rc, out, err = run_vmrun(["start", vmx, "nogui"], timeout=60, cancel_event=get_job_cancel(jid))
            if rc == 0:
                ok_cnt += 1
                job_log(jid, f"  [+] {name}: STARTED (nogui)")
            elif rc == -4:
                job_log(jid, f"  [!] {name}: dibatalkan.")
                break
            else:
                job_log(jid, f"  [X] {name}: GAGAL ({err or out})")
            if idx < len(targets):
                for _ in range(max(3, stagger)):
                    if is_job_cancelled(jid):
                        break
                    time.sleep(1)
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


def wait_vm_stopped(vm_id, max_sec=15):
    for _ in range(max_sec):
        if vm_id not in list_running_vmx():
            return True
        time.sleep(1)
    return vm_id not in list_running_vmx()


def worker_wd(jid, mode, vmx_path, vm_name, vm_id, return_ram_mb):
    gu, gp = get_guest_creds()
    if mode == "enter":
        was_nongui = False
        is_run = vm_id in list_running_vmx()
        if is_run:
            if gu:
                job_log(jid, f"[1/4] Cek mode shell {vm_name} sebelum Power Off...")
                ok_sh, out_sh = run_guest_ps(
                    vmx_path, vm_name,
                    "$sh=(Get-ItemProperty 'HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon' -Name Shell -EA SilentlyContinue).Shell; "
                    "if($sh -and $sh -notmatch '(?i)explorer\\.exe'){ "
                    "  Set-ItemProperty 'HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon' -Name Shell -Value 'explorer.exe' -EA SilentlyContinue; "
                    "  Write-Output 'WAS_NONGUI_RESTORED' "
                    "} else { Write-Output 'ALREADY_GUI' }",
                    timeout_sec=20,
                )
                if ok_sh and "WAS_NONGUI_RESTORED" in out_sh:
                    was_nongui = True
                    job_log(jid, f"  [+] {vm_name} sebelumnya Full Non-GUI -> Desktop dipulihkan sementara untuk WD.")
                    run_vmrun(["-gu", gu, "-gp", gp, "runProgramInGuest", vmx_path, "-noWait", r"C:\Windows\System32\shutdown.exe", "/s", "/t", "0", "/f"], timeout=12, secret_mask=gp)
                    wait_vm_stopped(vm_id, 12)
            if vm_id in list_running_vmx():
                job_log(jid, f"[1/4] Power Off {vm_name} (hard)...")
                rc_p, out_p, err_p = run_vmrun(["stop", vmx_path, "hard"], timeout=25)
                if rc_p != 0 and not wait_vm_stopped(vm_id, 5):
                    job_log(jid, f"  [X] Gagal Power Off {vm_name}: {err_p or out_p}")
                    job_finish(jid, "error")
                    return
                wait_vm_stopped(vm_id, 12)
            job_log(jid, f"  [+] {vm_name} sudah Power Off.")
        else:
            job_log(jid, f"[1/4] {vm_name} sudah dalam keadaan mati.")

        job_log(jid, f"[2/4] Menaikkan RAM {vm_name} ke 2048 MB (tetap DIET tanpa .vmem)...")
        ok_d, d_lines = run_diet_single(vmx_path, 2048)
        if not ok_d:
            job_log(jid, f"  [X] Gagal set RAM 2048 MB: {' | '.join(d_lines[:3])}")
            job_finish(jid, "error")
            return
        with LOCK:
            WD_SESSIONS[vm_id] = {"was_nongui": was_nongui, "entered_at": time.time()}
        job_log(jid, f"  [+] RAM {vm_name} = 2048 MB (DIET OK).")

        job_log(jid, f"[3/4] Menyalakan {vm_name} dalam mode GUI (layar desktop)...")
        rc_s, out_s, err_s = run_vmrun(["start", vmx_path, "gui"], timeout=60)
        if rc_s != 0:
            job_log(jid, f"  [X] Gagal start GUI: {err_s or out_s}")
            job_finish(jid, "error")
            return
        job_log(jid, f"  [+] Layar VMware GUI {vm_name} terbuka (2048 MB)!")

        if gu:
            job_log(jid, f"[4/4] Menunggu Windows {vm_name} siap untuk auto-buka Chrome -> earnapp.com/dashboard...")
            tools_ok = False
            for _ in range(22):
                rc_t, out_t, _ = run_vmrun(["checkToolsState", vmx_path], timeout=8)
                if rc_t == 0 and "running" in out_t.lower():
                    tools_ok = True
                    break
                time.sleep(4)
            if tools_ok:
                time.sleep(10)
                chrome_cands = [
                    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
                    r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
                    rf"C:\Users\{gu}\AppData\Local\Google\Chrome\Application\chrome.exe",
                ]
                chrome_exe = ""
                auth_fail = False
                for cand in chrome_cands:
                    rc_f, out_f, err_f = run_vmrun(
                        ["-gu", gu, "-gp", gp, "fileExistsInGuest", vmx_path, cand],
                        timeout=12, secret_mask=gp,
                    )
                    if rc_f == 0 and "exists" in out_f.lower():
                        chrome_exe = cand
                        break
                    if re.search(r"(?i)invalid user|empty password|authentication", out_f + err_f):
                        auth_fail = True
                        break
                if auth_fail:
                    job_log(jid, f"  [i] Password Windows {vm_name} belum cocok/belum dipasang -- silakan klik ikon Chrome manual di layar VM.")
                elif chrome_exe:
                    rc_c, out_c, err_c = run_vmrun(
                        [
                            "-gu", gu, "-gp", gp, "runProgramInGuest", vmx_path,
                            "-noWait", "-activeWindow", "-interactive",
                            chrome_exe, "--new-window", "https://earnapp.com/dashboard",
                        ],
                        timeout=20, secret_mask=gp,
                    )
                    if rc_c == 0:
                        job_log(jid, f"  [+] Chrome otomatis terbuka ke https://earnapp.com/dashboard!")
                    else:
                        job_log(jid, f"  [i] Auto-buka Chrome dilewati ({err_c or out_c}) -- silakan klik Chrome manual di layar VM.")
                else:
                    rc_c, out_c, err_c = run_vmrun(
                        [
                            "-gu", gu, "-gp", gp, "runProgramInGuest", vmx_path,
                            "-noWait", "-activeWindow", "-interactive",
                            r"C:\Windows\System32\cmd.exe", "/c", "start", "", "chrome", "https://earnapp.com/dashboard",
                        ],
                        timeout=20, secret_mask=gp,
                    )
                    if rc_c == 0:
                        job_log(jid, f"  [+] Perintah buka Chrome dikirim ke desktop {vm_name}!")
                    else:
                        job_log(jid, f"  [i] Chrome tidak terdeteksi di path standar -- silakan buka browser manual di desktop {vm_name}.")
            else:
                job_log(jid, f"  [i] VMware Tools masih loading -- silakan buka Chrome manual di layar {vm_name}.")
        else:
            job_log(jid, f"[4/4] Guest Auth belum diisi -- silakan buka Chrome manual di layar {vm_name} (isi Guest Auth di kanan atas agar Chrome terbuka otomatis).")

        job_log(jid, f"[+] MODE WD AKTIF di {vm_name}! Setelah selesai WD, klik tombol hijau 'Selesai WD' di baris {vm_name}.")
        job_finish(jid, "done")
        return

    # mode == "exit" (Selesai WD -> Power Off -> Diet 768M -> Start NOGUI)
    with LOCK:
        sess = WD_SESSIONS.get(vm_id) or {}
        was_nongui = bool(sess.get("was_nongui", False))
    is_run = vm_id in list_running_vmx()
    if is_run:
        if was_nongui and gu:
            job_log(jid, f"[1/3] Mengembalikan shell {vm_name} ke Full Non-GUI (cmd.exe /k ea-console)...")
            run_guest_ps(
                vmx_path, vm_name,
                "Set-ItemProperty 'HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon' -Name Shell -Value 'cmd.exe /k ea-console' -EA SilentlyContinue; "
                "[Microsoft.Win32.Registry]::LocalMachine.Flush()",
                timeout_sec=15,
            )
            run_vmrun(["-gu", gu, "-gp", gp, "runProgramInGuest", vmx_path, "-noWait", r"C:\Windows\System32\shutdown.exe", "/s", "/t", "0", "/f"], timeout=12, secret_mask=gp)
            wait_vm_stopped(vm_id, 12)
        if vm_id in list_running_vmx():
            job_log(jid, f"[1/3] Power Off {vm_name} (hard)...")
            rc_p, out_p, err_p = run_vmrun(["stop", vmx_path, "hard"], timeout=25)
            if rc_p != 0 and not wait_vm_stopped(vm_id, 5):
                job_log(jid, f"  [X] Gagal Power Off {vm_name}: {err_p or out_p}")
                job_finish(jid, "error")
                return
            wait_vm_stopped(vm_id, 12)
        job_log(jid, f"  [+] {vm_name} sudah Power Off.")
    else:
        job_log(jid, f"[1/3] {vm_name} sudah dalam keadaan mati.")

    tgt_ram = return_ram_mb if (512 <= int(return_ram_mb or 0) <= 8192) else 768
    job_log(jid, f"[2/3] Diet .vmx {vm_name} -> kembalikan RAM ke {tgt_ram} MB (.vmem OFF, 3D/Audio OFF)...")
    ok_d, d_lines = run_diet_single(vmx_path, tgt_ram)
    if not ok_d:
        job_log(jid, f"  [X] Gagal Diet {vm_name}: {' | '.join(d_lines[:3])}")
        job_finish(jid, "error")
        return
    with LOCK:
        WD_SESSIONS.pop(vm_id, None)
    job_log(jid, f"  [+] {vm_name} kembali ke {tgt_ram} MB (DIET OK)!")

    job_log(jid, f"[3/3] Menyalakan kembali {vm_name} dalam mode NOGUI (background)...")
    rc_s, out_s, err_s = run_vmrun(["start", vmx_path, "nogui"], timeout=60)
    if rc_s == 0:
        job_log(jid, f"  [+] {vm_name} STARTED (NOGUI, {tgt_ram} MB) -- kembali earning 24/7!")
        job_finish(jid, "done")
    else:
        job_log(jid, f"  [X] Gagal start NOGUI {vm_name}: {err_s or out_s}")
        job_finish(jid, "warn")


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
    act_lbl = ACTION_LABELS.get(action, action)
    ok_cnt = 0
    fail_cnt = 0
    for idx, (vmx, info) in enumerate(targets, 1):
        if is_job_cancelled(jid):
            job_log(jid, "[!] Proses dibatalkan -- sisa VM dilewati.")
            break
        name = info["name"]
        job_log(jid, f"=== [{idx}/{len(targets)}] {name} - {act_lbl} ===")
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
  $rawBytes = [System.IO.File]::ReadAllBytes($cf)
  if ($rawBytes.Length -gt 10 -and ($rawBytes | Where-Object { $_ -ne 0 }).Count -gt 10) {
    Copy-Item -Path $cf -Destination ($cf + '.bak') -Force -EA SilentlyContinue
    $lines = @(Get-Content $cf -Encoding UTF8 -EA SilentlyContinue)
    $out = @(); $hasAh = $false
    foreach ($l in $lines) {
      $c = $l.TrimStart([char]0xFEFF).TrimEnd("`r")
      if ($c -match '^AUTO_HEADLESS=') { $out += 'AUTO_HEADLESS=1'; $hasAh = $true } else { $out += $c }
    }
    if (-not $hasAh) { $out += 'AUTO_HEADLESS=1' }
    $u8 = New-Object System.Text.UTF8Encoding($false)
    $tmpCf = $cf + '.tmp'
    $fs = [System.IO.File]::Open($tmpCf, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
    try {
      $bytes = $u8.GetBytes(($out -join "`r`n") + "`r`n")
      $fs.Write($bytes, 0, $bytes.Length)
      $fs.Flush($true)
    } finally { $fs.Dispose() }
    Move-Item -Path $tmpCf -Destination $cf -Force
    [System.IO.File]::WriteAllText('C:\ProgramData\EarnAppTunnel\.reload', "reload`n", $u8)
  }
}
[Microsoft.Win32.Registry]::LocalMachine.Flush()
Get-Process -Name 'earnapp' -EA SilentlyContinue | Stop-Process -Force -EA SilentlyContinue
Write-Output "[+] Full Non-GUI aktif (Shell = cmd.exe /k ea-console, autostart GUI EarnApp dihapus, $offCnt service berat dimatikan, AUTO_HEADLESS=1, Kill-Switch & EarnApp Service Automatic, Registry & config di-flush ke disk)."
Write-Output "[i] Klik tombol 'Reboot' agar Desktop explorer.exe hilang total & VM boot langsung ke CMD Administrator."
"""
            elif action == "upgrade_nongui":
                if not WIN_INSTALL_LOCAL.is_file():
                    job_log(jid, f"  [X] win-install.ps1 lokal tidak ditemukan di {WIN_INSTALL_LOCAL}")
                    continue
                if int(info.get("ram_mb") or 0) < 700:
                    job_log(jid, f"  [!] PERINGATAN: RAM {name} hanya {info.get('ram_mb')} MB. Saat masih mode GUI, proses install bisa sangat lambat (swap HDD) -- disarankan Power Off -> Diet .vmx ke 768 MB dulu!")
                tag_u = uuid.uuid4().hex[:8]
                g_inst = rf"C:\Windows\Temp\win-install-{tag_u}.ps1"
                extra_files = [(str(WIN_INSTALL_LOCAL), g_inst)]
                timeout_sec = 900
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
  if (-not (Test-Path 'C:\\ProgramData\\EarnAppTunnel\\proxy-change.ps1')) {{
    Write-Output '[X] EarnAppTunnel belum terpasang di VM ini! Gunakan tombol hijau Install terlebih dulu.'
    exit 1
  }}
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
                if int(info.get("ram_mb") or 0) < 700:
                    job_log(jid, f"  [!] PERINGATAN: RAM {name} hanya {info.get('ram_mb')} MB. Saat masih mode GUI, proses install bisa sangat lambat (swap HDD) -- disarankan Power Off -> Diet .vmx ke 768 MB dulu!")
                tag_u = uuid.uuid4().hex[:8]
                g_inst = rf"C:\Windows\Temp\win-install-{tag_u}.ps1"
                extra_files = [(str(WIN_INSTALL_LOCAL), g_inst)]
                timeout_sec = 900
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
                if int(info.get("ram_mb") or 0) < 700:
                    job_log(jid, f"  [!] PERINGATAN: RAM {name} hanya {info.get('ram_mb')} MB. Saat masih mode GUI, proses install bisa sangat lambat (swap HDD) -- disarankan Power Off -> Diet .vmx ke 768 MB dulu!")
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
                timeout_sec = 1200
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
                    ok, _ = run_guest_ps(
                        vmx,
                        name,
                        ps_body,
                        timeout_sec=timeout_sec,
                        extra_files=extra_files,
                        secret_mask=secret_mask,
                        jid=jid,
                        extra_masks=[cookie] if cookie else None,
                        stream_live=True,
                    )
                    if ok:
                        ok_cnt += 1
                    else:
                        fail_cnt += 1
                    if ok and auto_rb:
                        job_log(jid, f"  [*] Mengirim Reboot bersih (shutdown /r /f) ke {name} agar Full Non-GUI langsung aktif...")
                        gu_rb, gp_rb = get_guest_creds()
                        rc_rb, _, err_rb = run_vmrun(
                            ["-gu", gu_rb, "-gp", gp_rb, "runProgramInGuest", vmx, "-noWait", r"C:\Windows\System32\shutdown.exe", "/r", "/t", "0", "/f"],
                            timeout=15, secret_mask=gp_rb,
                        )
                        if rc_rb != 0:
                            rc_rb, _, err_rb = run_vmrun(["reset", vmx, "soft"], timeout=30)
                        job_log(jid, f"  [{'+' if rc_rb == 0 else '!'}] Reboot {name}: {'OK' if rc_rb == 0 else err_rb}")
                    job_log(jid, f"{'[+]' if ok else '[X]'} {name} Install v5.6 {'berhasil' if ok else 'gagal'}.")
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
                    fail_cnt += 1
                    continue
                timeout_sec = 180
                ps_body = cmd_text
            else:
                job_log(jid, f"  [X] Aksi tidak dikenal: {action}")
                fail_cnt += 1
                continue

            ok, _ = run_guest_ps(
                vmx,
                name,
                ps_body,
                timeout_sec=timeout_sec,
                extra_files=extra_files,
                secret_mask=secret_mask,
                jid=jid,
                stream_live=True,
            )
            if ok:
                ok_cnt += 1
            else:
                fail_cnt += 1
            job_log(jid, f"{'[+]' if ok else '[X]'} {name} {act_lbl} {'berhasil' if ok else 'gagal'}.")
        finally:
            if extra_host_tmp and os.path.isfile(extra_host_tmp):
                try:
                    os.remove(extra_host_tmp)
                except OSError:
                    pass
    final_st = "done" if fail_cnt == 0 else ("warn" if ok_cnt > 0 else "error")
    job_finish(jid, final_st)


HTML_PAGE = r"""<!DOCTYPE html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>VMware Fleet __APP_VER__</title>
<style>
:root{
  --bg:#09090b;--surf:#111217;--surf2:#161820;--surf3:#1c1f29;
  --bdr:rgba(255,255,255,.075);--bdr2:rgba(255,255,255,.15);
  --txt:#f4f4f5;--txt2:#a1a1aa;--mut:#71717a;
  --em:#10b981;--em-bg:rgba(16,185,129,.12);--em-bdr:rgba(16,185,129,.28);
  --amb:#f59e0b;--amb-bg:rgba(245,158,11,.12);--amb-bdr:rgba(245,158,11,.28);
  --rose:#f43f5e;--rose-bg:rgba(244,63,94,.12);--rose-bdr:rgba(244,63,94,.28);
  --sky:#38bdf8;--sky-bg:rgba(56,189,248,.12);--sky-bdr:rgba(56,189,248,.28);
  --ind:#6366f1;--ind-bg:rgba(99,102,241,.14);--ind-bdr:rgba(99,102,241,.32);
}
*{box-sizing:border-box}
html,body{margin:0;padding:0;background:var(--bg);color:var(--txt);font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Inter,system-ui,sans-serif;font-size:13px;-webkit-font-smoothing:antialiased}
body{min-height:100vh;background-image:radial-gradient(ellipse 70% 42% at 50% -12%,rgba(56,189,248,.085),transparent 70%)}
.wrap{max-width:1860px;margin:0 auto;padding:18px 20px 32px}
.mono{font-family:"Cascadia Mono","JetBrains Mono",Consolas,ui-monospace,monospace}
.mut{color:var(--mut)}
.txt2{color:var(--txt2)}

/* Header */
.hdr{display:flex;align-items:center;justify-content:space-between;gap:14px;flex-wrap:wrap;margin-bottom:18px}
.brand{display:flex;align-items:center;gap:12px}
.brand-ic{width:36px;height:36px;border-radius:10px;background:linear-gradient(145deg,#181a24,#0d0e13);border:1px solid var(--bdr2);display:grid;place-items:center;color:var(--sky);box-shadow:0 4px 16px rgba(0,0,0,.4)}
.brand-t{display:flex;align-items:center;gap:8px}
.brand h1{margin:0;font-size:17px;font-weight:700;letter-spacing:-.025em;color:var(--txt)}
.ver-tag{font-size:10.5px;font-weight:600;padding:2px 7px;border-radius:6px;background:var(--surf2);border:1px solid var(--bdr);color:var(--txt2)}
.meta-line{display:flex;align-items:center;gap:8px;margin-top:2px;font-size:11.5px;color:var(--mut)}
.meta-dot{width:6px;height:6px;border-radius:50%;background:var(--em);display:inline-block;box-shadow:0 0 8px rgba(16,185,129,.7)}
.hdr-acts{display:flex;align-items:center;gap:8px;flex-wrap:wrap}

/* Controls & Buttons */
button,select,input,textarea{font-family:inherit;font-size:12.5px;color:var(--txt);background:var(--surf);border:1px solid var(--bdr);border-radius:8px;outline:none;transition:background .15s,border-color .15s,color .15s,box-shadow .15s}
input,textarea,select{padding:7px 11px}
input::placeholder,textarea::placeholder{color:var(--mut)}
input:focus,textarea:focus,select:focus{border-color:rgba(56,189,248,.55);box-shadow:0 0 0 3px rgba(56,189,248,.12)}
button{cursor:pointer;font-weight:500;padding:7px 12px;display:inline-flex;align-items:center;justify-content:center;gap:6px;background:var(--surf2);border:1px solid var(--bdr)}
button:hover{background:var(--surf3);border-color:var(--bdr2)}
button:disabled{opacity:.5;cursor:not-allowed}
button svg{width:14px;height:14px;flex-shrink:0}
.btn-ic{padding:7px 9px}
.btn-pri{background:var(--txt);color:#09090b;border-color:var(--txt);font-weight:600}
.btn-pri:hover{background:#e4e4e7;border-color:#e4e4e7}
.btn-em{background:var(--em-bg);color:#34d399;border-color:var(--em-bdr);font-weight:600}
.btn-em:hover{background:rgba(16,185,129,.22);border-color:rgba(16,185,129,.45)}
.btn-sky{background:var(--sky-bg);color:#7dd3fc;border-color:var(--sky-bdr);font-weight:600}
.btn-sky:hover{background:rgba(56,189,248,.22);border-color:rgba(56,189,248,.45)}
.btn-rose{background:var(--rose-bg);color:#fda4af;border-color:var(--rose-bdr);font-weight:600}
.btn-rose:hover{background:rgba(244,63,94,.22);border-color:rgba(244,63,94,.45)}
.btn-ghost{background:transparent;border-color:transparent;color:var(--txt2);padding:5px 8px;font-size:12px}
.btn-ghost:hover{background:rgba(255,255,255,.06);border-color:var(--bdr);color:var(--txt)}
.btn-ghost.danger:hover{background:var(--rose-bg);border-color:var(--rose-bdr);color:#fda4af}
.btn-ghost.ok:hover{background:var(--em-bg);border-color:var(--em-bdr);color:#34d399}
.btn-ghost.sky:hover{background:var(--sky-bg);border-color:var(--sky-bdr);color:#7dd3fc}
.btn-ghost.ind:hover{background:var(--ind-bg);border-color:var(--ind-bdr);color:#a5b4fc}
.btn-sm{padding:5px 10px;font-size:12px;border-radius:7px}
.auth-pill{padding:6px 11px;border-radius:999px;font-size:12px;background:var(--surf);border:1px solid var(--bdr)}
.auth-pill.ok{border-color:var(--em-bdr);background:rgba(16,185,129,.08);color:#6ee7b7}
.auth-pill.warn{border-color:var(--amb-bdr);background:rgba(245,158,11,.08);color:#fcd34d}
.sdot{width:7px;height:7px;border-radius:50%;display:inline-block}

/* Custom Dark Checkbox */
input[type="checkbox"].cb{
  appearance:none;-webkit-appearance:none;width:16px;height:16px;padding:0;margin:0;
  border-radius:5px;border:1px solid rgba(255,255,255,.2);background:#09090b;
  cursor:pointer;display:inline-grid;place-items:center;vertical-align:middle;transition:.14s;
}
input[type="checkbox"].cb:hover{border-color:rgba(255,255,255,.38)}
input[type="checkbox"].cb:checked{
  background:var(--sky);border-color:var(--sky);
  background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='none' stroke='%2309090b' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M3.5 8.5l3 3 6-6.5'/%3E%3C/svg%3E");
  background-repeat:no-repeat;background-position:center;background-size:12px 12px;
}

/* Bento KPI Grid */
.kpis{display:grid;grid-template-columns:repeat(5,1fr);gap:12px;margin-bottom:16px}
@media(max-width:1120px){
  .kpis{grid-template-columns:repeat(3,1fr)}
  th,td{padding:8px 7px}
  .ram-box{min-width:86px}
  .btn-ghost{padding:4px 5px;font-size:11px;gap:4px}
}
@media(max-width:680px){.kpis{grid-template-columns:repeat(2,1fr)}}
.kpi{background:var(--surf);border:1px solid var(--bdr);border-radius:13px;padding:14px 16px;display:flex;flex-direction:column;justify-content:space-between;min-height:102px}
.kpi-top{display:flex;align-items:center;justify-content:space-between;gap:8px}
.kpi-lbl{font-size:11.5px;font-weight:500;color:var(--txt2)}
.kpi-ic{width:26px;height:26px;border-radius:7px;background:rgba(255,255,255,.035);border:1px solid var(--bdr);display:grid;place-items:center;color:var(--mut)}
.kpi-ic svg{width:14px;height:14px}
.kpi-val{font-size:24px;font-weight:700;letter-spacing:-.03em;margin-top:6px;font-variant-numeric:tabular-nums;line-height:1.1;display:flex;align-items:baseline;gap:8px}
.kpi-val .sm-u{font-size:13px;font-weight:500;color:var(--mut)}
.kpi-sub{font-size:11.5px;color:var(--mut);margin-top:6px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.track{height:4px;border-radius:999px;background:rgba(255,255,255,.07);overflow:hidden;margin-top:8px}
.fill{height:100%;border-radius:999px;transition:width .3s ease}

/* Alert Banner */
.banner{background:rgba(245,158,11,.09);border:1px solid var(--amb-bdr);color:#fde68a;border-radius:11px;padding:10px 14px;font-size:12px;margin-bottom:14px;display:none;line-height:1.45}

/* Main Workspace (Table + Sticky Right Live Console) */
.workspace{display:grid;grid-template-columns:minmax(0,1fr) 420px;gap:14px;align-items:start}
.workspace.no-console{grid-template-columns:minmax(0,1fr)}
.workspace.no-console .drawer{display:none}
.workspace .panel{margin-bottom:0;min-width:0}

/* Main Fleet Panel */
.panel{background:var(--surf);border:1px solid var(--bdr);border-radius:14px;overflow:visible;margin-bottom:16px;box-shadow:0 12px 36px rgba(0,0,0,.35)}
.p-head{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;padding:12px 14px;border-bottom:1px solid var(--bdr)}
.seg{display:inline-flex;gap:3px;padding:3px;background:#09090b;border:1px solid var(--bdr);border-radius:10px;flex-wrap:wrap}
.seg button{border:none;background:transparent;color:var(--txt2);padding:5px 11px;border-radius:7px;font-size:12px;font-weight:500}
.seg button:hover{color:var(--txt);background:rgba(255,255,255,.05)}
.seg button.active{background:var(--surf3);color:var(--txt);box-shadow:0 1px 4px rgba(0,0,0,.4)}
.seg .cnt{font-size:11px;color:var(--mut);margin-left:3px;font-variant-numeric:tabular-nums}
.seg button.active .cnt{color:var(--sky)}
.p-right{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
.search-box{position:relative;display:flex;align-items:center}
.search-box svg{position:absolute;left:10px;width:14px;height:14px;color:var(--mut);pointer-events:none}
.search-box input{padding:6px 10px 6px 31px;width:205px;background:#09090b;border-radius:9px;font-size:12.5px}

/* Contextual Bulk Action Bar */
.bulkbar{display:none;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap;padding:9px 14px;background:linear-gradient(90deg,rgba(56,189,248,.09),rgba(99,102,241,.07));border-bottom:1px solid rgba(56,189,248,.22)}
.bulkbar.show{display:flex}
.bulk-grp{display:flex;align-items:center;gap:6px;flex-wrap:wrap}
.bulk-sep{width:1px;height:18px;background:var(--bdr2);margin:0 2px}
.bulk-cnt{font-size:12px;font-weight:600;color:var(--sky);padding-right:4px}

/* Table */
.tbl-wrap{overflow-x:auto}
table{width:100%;border-collapse:collapse}
th{padding:10px 12px;font-size:10.5px;font-weight:600;text-transform:uppercase;letter-spacing:.06em;color:var(--mut);text-align:left;background:#0c0d12;border-bottom:1px solid var(--bdr);white-space:nowrap}
th.r,td.r{text-align:right}
td{padding:10px 12px;border-bottom:1px solid rgba(255,255,255,.045);vertical-align:middle;white-space:nowrap}
tbody tr{transition:background .12s}
tbody tr:hover td{background:rgba(255,255,255,.025)}
tbody tr.sel td{background:rgba(56,189,248,.055)}
tbody tr:last-child td{border-bottom:none}

.cell-main{font-size:13px;font-weight:600;color:var(--txt);display:flex;align-items:center;gap:7px;line-height:1.25}
.cell-sub{font-size:11px;color:var(--mut);margin-top:2px;line-height:1.25}
.tag-xs{font-size:9.5px;font-weight:600;padding:1px 6px;border-radius:4px;background:var(--surf3);color:var(--txt2);border:1px solid var(--bdr);text-transform:uppercase;letter-spacing:.03em}
.tag-xs.em{background:var(--em-bg);color:#34d399;border-color:var(--em-bdr)}
.tag-xs.rose{background:var(--rose-bg);color:#fda4af;border-color:var(--rose-bdr)}
.tag-xs.amb{background:var(--amb-bg);color:#fcd34d;border-color:var(--amb-bdr)}
.tag-xs.ind{background:var(--ind-bg);color:#a5b4fc;border-color:var(--ind-bdr)}

/* Status Badge */
.st{display:inline-flex;align-items:center;gap:6px;padding:3px 9px;border-radius:999px;font-size:11px;font-weight:600;border:1px solid transparent}
.st-ok{background:var(--em-bg);color:#34d399;border-color:var(--em-bdr)}
.st-ok .sdot{background:#10b981;box-shadow:0 0 8px rgba(16,185,129,.85)}
.st-warn{background:var(--amb-bg);color:#fcd34d;border-color:var(--amb-bdr)}
.st-warn .sdot{background:#f59e0b}
.st-err{background:var(--rose-bg);color:#fda4af;border-color:var(--rose-bdr)}
.st-err .sdot{background:#f43f5e}
.st-cy{background:var(--sky-bg);color:#7dd3fc;border-color:var(--sky-bdr)}
.st-cy .sdot{background:#38bdf8}
.st-off{background:rgba(255,255,255,.04);color:var(--mut);border-color:var(--bdr)}
.st-off .sdot{background:#52525b}

/* Guest RAM Mini Meter */
.ram-box{min-width:118px}
.ram-top{display:flex;justify-content:space-between;align-items:baseline;font-size:11.5px;gap:8px}
.ram-track{height:4px;border-radius:999px;background:rgba(255,255,255,.07);overflow:hidden;margin-top:5px}
.ram-fill{height:100%;border-radius:999px}

/* Row Actions */
.acts{display:inline-flex;align-items:center;justify-content:flex-end;gap:4px}

/* Floating Dropdown Menu */
.menu-pop{position:fixed;min-width:210px;background:#161822;border:1px solid var(--bdr2);border-radius:11px;padding:5px;box-shadow:0 16px 40px rgba(0,0,0,.65);z-index:80;display:none}
.menu-pop.open{display:block}
.menu-item{width:100%;justify-content:flex-start;background:transparent;border:none;border-radius:7px;padding:7px 10px;font-size:12px;color:var(--txt2);font-weight:500}
.menu-item:hover{background:rgba(255,255,255,.07);color:var(--txt)}
.menu-item.em{color:#34d399}.menu-item.em:hover{background:var(--em-bg)}
.menu-item.rose{color:#fda4af}.menu-item.rose:hover{background:var(--rose-bg)}
.menu-div{height:1px;background:var(--bdr);margin:4px 6px}

/* Live Console Right Sidebar (Obsidian Pro) */
@keyframes progSlide{0%{background-position:200% 0}100%{background-position:-200% 0}}
@keyframes dotPulse{0%,100%{opacity:1;transform:scale(1)}50%{opacity:.45;transform:scale(.85)}}
.drawer{background:var(--surf);border:1px solid var(--bdr);border-radius:14px;overflow:hidden;position:sticky;top:14px;display:flex;flex-direction:column;height:clamp(500px,calc(100vh - 228px),820px);box-shadow:0 12px 36px rgba(0,0,0,.38)}
.drawer-prog{height:2px;width:100%;background:transparent;flex-shrink:0;transition:background .25s}
.drawer-prog.running{background:linear-gradient(90deg,transparent,var(--sky),#818cf8,var(--sky),transparent);background-size:200% 100%;animation:progSlide 1.6s linear infinite}
.drawer-prog.done{background:rgba(16,185,129,.65)}
.drawer-prog.warn{background:rgba(245,158,11,.7)}
.drawer-prog.cancelled{background:rgba(245,158,11,.65)}
.drawer-prog.error{background:rgba(244,63,94,.75)}
.drawer-hdr{display:flex;flex-direction:column;gap:9px;padding:12px 13px;background:#0c0d12;border-bottom:1px solid var(--bdr)}
.drawer-top{display:flex;align-items:center;justify-content:space-between;gap:8px}
.drawer-l{display:flex;align-items:center;gap:8px;font-size:13px;min-width:0}
.drawer-l svg{width:15px;height:15px;color:var(--sky);flex-shrink:0}
.drawer-acts{display:flex;align-items:center;gap:3px;flex-shrink:0}
.sdot.pulse{animation:dotPulse 1.2s ease-in-out infinite;box-shadow:0 0 8px rgba(56,189,248,.85)}
.job-card{background:#09090b;border:1px solid var(--bdr);border-radius:9px;padding:8px 10px;display:flex;flex-direction:column;gap:4px}
.job-card-t{font-size:12px;font-weight:600;color:var(--txt);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.job-card-m{font-size:11px;color:var(--mut);display:flex;align-items:center;justify-content:space-between;gap:8px;font-variant-numeric:tabular-nums}
.job-chips{display:flex;gap:5px;flex-wrap:wrap}
.job-chip{font-size:11px;padding:3px 8px;border-radius:6px;background:#09090b;border:1px solid var(--bdr);color:var(--txt2);display:inline-flex;align-items:center;gap:5px;max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.job-chip:hover{border-color:var(--bdr2);color:var(--txt)}
.job-chip.active{background:var(--surf3);border-color:rgba(56,189,248,.4);color:var(--txt)}
.job-chip .cd{width:6px;height:6px;border-radius:50%;flex-shrink:0}
.drawer-ctrl select{width:100%;padding:5px 8px;font-size:11.5px;background:#09090b;border-radius:7px;color:var(--txt2)}
.log-feed{flex:1;overflow:auto;background:#07080b;padding:10px 10px 14px;font-size:11.5px;line-height:1.5;display:flex;flex-direction:column;gap:2px}
.log-ln{display:grid;grid-template-columns:54px minmax(0,1fr);gap:8px;padding:2.5px 6px;border-radius:5px;align-items:start}
.log-ln:hover{background:rgba(255,255,255,.025)}
.log-ts{font-size:10.5px;color:#52525b;font-variant-numeric:tabular-nums;user-select:none;padding-top:1px}
.log-msg{color:#cbd5e1;white-space:pre-wrap;word-break:break-word}
.log-ln.ok .log-msg{color:#34d399}
.log-ln.step .log-msg{color:#7dd3fc}
.log-ln.info .log-msg{color:#a5b4fc}
.log-ln.warn{background:rgba(245,158,11,.07);border-left:2px solid var(--amb)}
.log-ln.warn .log-msg{color:#fcd34d}
.log-ln.err{background:rgba(244,63,94,.09);border-left:2px solid var(--rose)}
.log-ln.err .log-msg{color:#fda4af}
.log-ln.kv .log-k{color:#71717a}
.log-ln.kv .log-v{color:#f4f4f5}
.log-sec{margin:6px 0 4px;padding:6px 9px;border-radius:7px;background:linear-gradient(90deg,rgba(56,189,248,.11),rgba(99,102,241,.06));border:1px solid rgba(56,189,248,.22);color:#e0f2fe;font-size:11.5px;font-weight:600;display:flex;align-items:center;justify-content:space-between;gap:8px}
.log-sec .log-ts{color:#7dd3fc;opacity:.75}
.log-sub{margin:7px 4px 3px;padding:3px 0;border-bottom:1px solid var(--bdr);color:var(--txt2);font-size:10.5px;font-weight:600;text-transform:uppercase;letter-spacing:.05em}
.log-empty{margin:auto;padding:26px 16px;text-align:center;max-width:300px;display:flex;flex-direction:column;align-items:center;gap:10px;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Inter,system-ui,sans-serif}
.log-empty-ic{width:40px;height:40px;border-radius:11px;background:rgba(56,189,248,.08);border:1px solid var(--sky-bdr);display:grid;place-items:center;color:var(--sky)}
.log-empty-ic svg{width:18px;height:18px}
.log-empty h4{margin:0;font-size:13px;font-weight:600;color:var(--txt)}
.log-empty p{margin:0;font-size:11.5px;color:var(--mut);line-height:1.5}
.log-tips{width:100%;text-align:left;background:#0c0d12;border:1px solid var(--bdr);border-radius:9px;padding:9px 11px;display:flex;flex-direction:column;gap:6px;font-size:11px;color:var(--txt2);line-height:1.45}
.drawer-ftr{display:flex;align-items:center;justify-content:space-between;gap:8px;padding:7px 12px;background:#0c0d12;border-top:1px solid var(--bdr);font-size:11px;color:var(--mut)}
.log-feed::-webkit-scrollbar,.term-box::-webkit-scrollbar{width:7px;height:7px}
.log-feed::-webkit-scrollbar-track,.term-box::-webkit-scrollbar-track{background:#07080b}
.log-feed::-webkit-scrollbar-thumb,.term-box::-webkit-scrollbar-thumb{background:rgba(255,255,255,.15);border-radius:999px}
.log-feed::-webkit-scrollbar-thumb:hover,.term-box::-webkit-scrollbar-thumb:hover{background:rgba(255,255,255,.28)}
@media(max-width:1540px){
  .workspace{grid-template-columns:minmax(0,1fr) 340px;gap:12px}
  .workspace:not(.no-console) th,.workspace:not(.no-console) td{padding:8px 7px}
  .workspace:not(.no-console) .ram-box{min-width:92px}
  .workspace:not(.no-console) .cell-main{font-size:12.5px;gap:5px}
  .workspace:not(.no-console) .btn-ghost{padding:4px 5px;font-size:11px;gap:3px}
  .workspace:not(.no-console) .btn-ghost svg{width:12px;height:12px}
  .workspace:not(.no-console) .btn-sm{padding:4px 8px;font-size:11px}
  .workspace:not(.no-console) .search-box input{width:165px}
}
@media(max-width:1160px){
  .workspace{grid-template-columns:minmax(0,1fr)}
  .drawer{position:static;height:auto;min-height:0;max-height:none}
  .log-feed{max-height:320px}
}

/* Modals */
.modal-bg{position:fixed;inset:0;background:rgba(0,0,0,.72);backdrop-filter:blur(5px);display:none;align-items:center;justify-content:center;padding:16px;z-index:90}
.modal{background:var(--surf);border:1px solid var(--bdr2);border-radius:15px;width:100%;max-width:480px;padding:20px;box-shadow:0 24px 60px rgba(0,0,0,.75)}
.modal.wide{max-width:780px}
.modal-h{display:flex;align-items:center;justify-content:space-between;margin-bottom:14px}
.modal-h h3{margin:0;font-size:15.5px;font-weight:600;letter-spacing:-.01em}
.field{margin-bottom:12px}
.field label{display:block;font-size:12px;color:var(--txt2);margin-bottom:5px;font-weight:500}
.field input,.field textarea,.field select{width:100%;background:#09090b}
.modal-btns{display:flex;justify-content:flex-end;gap:8px;margin-top:16px}
.chkline{display:flex;align-items:center;gap:9px;font-size:12.5px;color:var(--txt2);margin:8px 0;cursor:pointer}
.term-box{background:#09090b;border:1px solid var(--bdr);border-radius:10px;padding:12px;height:340px;overflow:auto;font-size:12px;line-height:1.5;color:#e4e4e7;white-space:pre-wrap;word-break:break-word;margin-bottom:10px}
.term-chips{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:10px}
.term-bar{display:flex;gap:8px;align-items:center}
.term-bar input{flex:1;background:#09090b}
.note-box{font-size:11.5px;color:var(--txt2);background:rgba(255,255,255,.03);border:1px solid var(--bdr);border-radius:9px;padding:10px 12px;line-height:1.45;margin-bottom:12px}
</style>
</head>
<body>
<div class="wrap">
  <header class="hdr">
    <div class="brand">
      <div class="brand-ic">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="3" width="20" height="7" rx="2"/><rect x="2" y="14" width="20" height="7" rx="2"/><line x1="6" y1="6.5" x2="6.01" y2="6.5"/><line x1="6" y1="17.5" x2="6.01" y2="17.5"/></svg>
      </div>
      <div>
        <div class="brand-t">
          <h1>VMware Fleet</h1>
          <span class="ver-tag mono">__APP_VER__</span>
        </div>
        <div class="meta-line">
          <span class="meta-dot"></span>
          <span>Localhost</span>
          <span>&middot;</span>
          <span id="autoDietMeta">Auto-Diet ON (768M)</span>
          <span>&middot;</span>
          <span id="lastSync" class="mono">Syncing...</span>
        </div>
      </div>
    </div>

    <div class="hdr-acts">
      <button class="auth-pill warn" id="authPillBtn" onclick="openAuthModal()">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 2l-2 2m-7.61 7.61a5.5 5.5 0 1 1-7.778 7.778 5.5 5.5 0 0 1 7.777-7.777zm0 0L15.5 7.5m0 0l3 3L22 7l-3-3m-3.5 3.5L19 4"/></svg>
        <span id="authPillTxt">Guest Auth</span>
      </button>
      <select id="autoRef" title="Auto refresh" style="padding:6px 9px;font-size:12px">
        <option value="0">Auto: Off</option>
        <option value="15000">Auto: 15s</option>
        <option value="30000" selected>Auto: 30s</option>
        <option value="60000">Auto: 60s</option>
      </select>
      <button class="btn-ic" onclick="refreshFleet()" title="Refresh data">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="23 4 23 10 17 10"/><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/></svg>
      </button>
      <button class="btn-ic" onclick="exportCsv()" title="Export CSV">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
      </button>
      <button class="btn-ic" onclick="openSettings()" title="Pengaturan">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
      </button>
      <button class="btn-sky" id="hdrConsoleBtn" onclick="toggleConsole()" title="Tampilkan / sembunyikan Live Console">
        <span class="sdot" id="hdrJobDot" style="background:var(--mut)"></span>
        <span>Console</span>
      </button>
      <button class="btn-pri" onclick="openCloneModal('')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
        <span>Linked Clone</span>
      </button>
    </div>
  </header>

  <section class="kpis">
    <div class="kpi">
      <div class="kpi-top">
        <span class="kpi-lbl">Mesin Aktif</span>
        <span class="kpi-ic"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="12" rx="2"/><line x1="8" y1="20" x2="16" y2="20"/><line x1="12" y1="16" x2="12" y2="20"/></svg></span>
      </div>
      <div class="kpi-val"><span id="kRun">-</span><span class="sm-u" id="kTot">/ -</span></div>
      <div class="track"><div class="fill" id="bRun" style="width:0%;background:var(--sky)"></div></div>
      <div class="kpi-sub mono" id="kRoot">-</div>
    </div>

    <div class="kpi">
      <div class="kpi-top">
        <span class="kpi-lbl">Tunnel Online</span>
        <span class="kpi-ic" style="color:var(--em)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/></svg></span>
      </div>
      <div class="kpi-val" style="color:var(--em)"><span id="kOn">-</span><span class="sm-u" id="kOnPct"></span></div>
      <div class="track"><div class="fill" id="bOn" style="width:0%;background:var(--em)"></div></div>
      <div class="kpi-sub">PeerJS &amp; tunnel aktif</div>
    </div>

    <div class="kpi">
      <div class="kpi-top">
        <span class="kpi-lbl">Perlu Perhatian</span>
        <span class="kpi-ic" style="color:var(--amb)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg></span>
      </div>
      <div class="kpi-val" id="kIssue">-</div>
      <div class="track"><div class="fill" id="bIssue" style="width:0%;background:var(--amb)"></div></div>
      <div class="kpi-sub" id="kIssueSub">Telat Lapor: - &middot; Error: - &middot; Belum Setup: -</div>
    </div>

    <div class="kpi">
      <div class="kpi-top">
        <span class="kpi-lbl">PC Host &middot; CPU &amp; Disk</span>
        <span class="kpi-ic"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="4" y="4" width="16" height="16" rx="2"/><rect x="9" y="9" width="6" height="6"/><line x1="9" y1="1" x2="9" y2="4"/><line x1="15" y1="1" x2="15" y2="4"/><line x1="9" y1="20" x2="9" y2="23"/><line x1="15" y1="20" x2="15" y2="23"/></svg></span>
      </div>
      <div class="kpi-val"><span id="kCpu">-</span><span class="sm-u" id="kQ">Q=-</span></div>
      <div class="track"><div class="fill" id="bCpu" style="width:0%;background:var(--ind)"></div></div>
      <div class="kpi-sub" id="kDiskSub">Disk: -</div>
    </div>

    <div class="kpi">
      <div class="kpi-top">
        <span class="kpi-lbl">PC Host &middot; Memori</span>
        <span class="kpi-ic"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 19v-3a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v3"/><rect x="2" y="5" width="20" height="9" rx="2"/><line x1="6" y1="9" x2="6.01" y2="9"/><line x1="10" y1="9" x2="10.01" y2="9"/></svg></span>
      </div>
      <div class="kpi-val"><span id="kRamFree">-</span><span class="sm-u" id="kRamTot">GB free</span></div>
      <div class="track"><div class="fill" id="bHostRam" style="width:0%;background:var(--sky)"></div></div>
      <div class="kpi-sub" id="kRamSub">Terpakai -%</div>
    </div>
  </section>

  <div class="banner" id="hddBanner"></div>

  <div class="workspace" id="workspace">
    <section class="panel">
    <div class="p-head">
      <div class="seg">
        <button class="active" id="ft-all" onclick="setFilter('all')">Semua <span class="cnt" id="fc-all">0</span></button>
        <button id="ft-running" onclick="setFilter('running')">Menyala <span class="cnt" id="fc-running">0</span></button>
        <button id="ft-online" onclick="setFilter('online')">Online <span class="cnt" id="fc-online">0</span></button>
        <button id="ft-issue" onclick="setFilter('issue')">Bermasalah <span class="cnt" id="fc-issue">0</span></button>
        <button id="ft-stopped" onclick="setFilter('stopped')">Mati <span class="cnt" id="fc-stopped">0</span></button>
      </div>
      <div class="p-right">
        <div class="search-box">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
          <input id="vmSearch" placeholder="Cari VM, IP, atau ISP..." oninput="renderTable()">
        </div>
        <button class="btn-sm" onclick="toggleSelectMenu(event)">
          <span>Pilih Cepat</span>
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="6 9 12 15 18 9"/></svg>
        </button>
      </div>
    </div>

    <div class="bulkbar" id="bulkBar">
      <div class="bulk-grp">
        <span class="bulk-cnt" id="selCount">0 dipilih</span>
        <span class="bulk-sep"></span>
        <button class="btn-sm btn-em" onclick="batchPower('start_nogui')">Start NOGUI</button>
        <button class="btn-sm btn-rose" onclick="batchPower('stop_hard')">Power Off</button>
        <button class="btn-sm" onclick="batchPower('reset_soft')">Reboot</button>
        <button class="btn-sm" onclick="openDietModal()">Diet .vmx</button>
        <span class="bulk-sep"></span>
        <button class="btn-sm btn-sky" onclick="batchGuest('upgrade_nongui')">1-Klik v5.6 + Non-GUI</button>
        <button class="btn-sm" onclick="batchGuest('nongui')">Full Non-GUI</button>
        <button class="btn-sm" onclick="batchGuest('upgrade_v56')">Upgrade v5.6</button>
        <button class="btn-sm" onclick="batchGuest('status')">Status</button>
        <button class="btn-sm" onclick="openCustomCmd(selectedIds())">Custom CMD</button>
      </div>
      <button class="btn-ghost" onclick="clearSelection()">Batal</button>
    </div>

    <div class="tbl-wrap">
      <table>
        <thead>
          <tr>
            <th style="width:40px"><input type="checkbox" class="cb" id="chkAll" onchange="toggleAll(this.checked)"></th>
            <th>Mesin VM</th>
            <th>Status</th>
            <th>Guest RAM</th>
            <th>Jaringan &amp; ISP</th>
            <th>PeerJS</th>
            <th class="r">Kontrol</th>
          </tr>
        </thead>
        <tbody id="vmBody">
          <tr><td colspan="7" class="mut" style="text-align:center;padding:34px">Memuat data mesin VMware...</td></tr>
        </tbody>
      </table>
    </div>
    </section>

    <aside class="drawer" id="consoleDrawer">
      <div class="drawer-prog" id="jobProg"></div>
      <div class="drawer-hdr">
        <div class="drawer-top">
          <div class="drawer-l">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/></svg>
            <strong style="font-weight:600">Live Console</strong>
            <span class="sdot" id="jobDot" style="background:var(--mut)"></span>
            <span class="tag-xs" id="jobState">SIAP</span>
          </div>
          <div class="drawer-acts">
            <button class="btn-sm btn-rose" id="cancelJobBtn" style="display:none;padding:3px 9px;font-size:11px" onclick="cancelActiveJob()" title="Hentikan proses yang sedang berjalan">Batal</button>
            <button class="btn-ghost" id="copyLogBtn" onclick="copyActiveLog()" title="Salin seluruh log">Copy</button>
            <button class="btn-ghost" onclick="refreshJobs()" title="Refresh log">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="23 4 23 10 17 10"/><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/></svg>
            </button>
            <button class="btn-ghost" id="colBtn" onclick="toggleConsole()" title="Sembunyikan Live Console">&#10005;</button>
          </div>
        </div>
        <div class="job-card" id="jobCard" style="display:none">
          <div class="job-card-t" id="jobTitle">-</div>
          <div class="job-card-m mono"><span id="jobMeta">-</span><span id="jobDur">00:00</span></div>
        </div>
        <div class="job-chips" id="jobChips" style="display:none"></div>
        <div class="drawer-ctrl" id="jobSelWrap" style="display:none">
          <select id="jobSelect" onchange="renderActiveJob(true)"></select>
        </div>
      </div>
      <div class="log-feed mono" id="jobLog"></div>
      <div class="drawer-ftr">
        <span id="jobFoot">Siap menerima perintah</span>
        <button class="btn-ghost" style="padding:2px 7px;font-size:11px" onclick="scrollLogBottom()">Ke Bawah</button>
      </div>
    </aside>
  </div>
</div>

<!-- Floating Action Menu & Select Menu -->
<div class="menu-pop" id="rowMenu"></div>
<div class="menu-pop" id="selMenu">
  <button class="menu-item" onclick="quickSel('running')">Pilih semua VM Menyala</button>
  <button class="menu-item" onclick="quickSel('stopped')">Pilih semua VM Mati (sehat)</button>
  <button class="menu-item" onclick="quickSel('issue')">Pilih semua VM Bermasalah</button>
  <div class="menu-div"></div>
  <button class="menu-item rose" onclick="quickSel('none')">Kosongkan pilihan</button>
</div>

<!-- Guest Auth Modal -->
<div class="modal-bg" id="mAuth"><div class="modal">
  <div class="modal-h"><h3>Guest Remote Login (RAM Only)</h3><button class="btn-ghost" onclick="closeModal('mAuth')">&#10005;</button></div>
  <div class="note-box">Hanya diperlukan untuk tombol <strong>CMD</strong>, <strong>Install</strong>, <strong>Proxy</strong>, <strong>Full Non-GUI</strong>, &amp; <strong>Upgrade</strong>. Disimpan di RAM sementara saja (tidak ditulis ke disk).</div>
  <div class="field"><label>Username Windows VM</label><input id="gUser" placeholder="Admin" autocomplete="off"></div>
  <div class="field"><label>Password Windows VM</label><input id="gPass" type="password" placeholder="1234" autocomplete="new-password"></div>
  <div class="field" style="display:flex;align-items:center;justify-content:space-between;gap:8px;padding-top:2px">
    <span class="mut" style="font-size:11.5px">VM belum punya password?</span>
    <button class="btn-sm" id="copyPassBtn" onclick="copySetupPassCmd()">Copy Perintah Setup Pass + Auto-Login</button>
  </div>
  <div class="modal-btns">
    <button onclick="clearCreds()">Hapus Sesi</button>
    <button onclick="closeModal('mAuth')">Tutup</button>
    <button class="btn-pri" onclick="saveCreds()">Simpan ke RAM</button>
  </div>
</div></div>

<!-- Linked Clone Modal -->
<div class="modal-bg" id="mClone"><div class="modal">
  <div class="modal-h"><h3>Buat Linked Clone Baru</h3><button class="btn-ghost" onclick="closeModal('mClone')">&#10005;</button></div>
  <div class="field"><label>VM Induk / Utama (harus dalam keadaan Stopped)</label><select id="mcSrc"></select></div>
  <div class="field"><label>Nama VM Baru (bila jumlah &gt; 1, angka belakang otomatis urut)</label><input id="mcName" placeholder="win-2.6" oninput="updateClonePreview()"></div>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
    <div class="field"><label>Jumlah Clone (1 - 10)</label><input id="mcCount" type="number" min="1" max="10" value="1" oninput="updateClonePreview()"></div>
    <div class="field"><label>Auto-Diet RAM</label>
      <select id="mcRam">
        <option value="768" selected>768 MB (Aman GUI)</option>
        <option value="640">640 MB</option>
        <option value="512">512 MB (Non-GUI / v5.6)</option>
        <option value="0">Ikut RAM induk</option>
      </select>
    </div>
  </div>
  <div class="mut mono" id="mcPreview" style="font-size:11.5px;margin:-4px 0 8px"></div>
  <label class="chkline"><input type="checkbox" class="cb" id="mcStart"> <span>Langsung nyalakan (Start NOGUI) setelah selesai clone</span></label>
  <div class="modal-btns"><button onclick="closeModal('mClone')">Batal</button><button class="btn-pri" onclick="submitClone()">Buat Linked Clone</button></div>
</div></div>

<!-- Proxy Modal -->
<div class="modal-bg" id="mProxy"><div class="modal">
  <div class="modal-h"><h3>Ganti Proxy &middot; <span id="mpTarget" style="color:var(--sky)"></span></h3><button class="btn-ghost" onclick="closeModal('mProxy')">&#10005;</button></div>
  <div class="field"><label>Proxy Baru (host:port:user:pass | IP:PORT lokal | socks5:// | http://)</label><input id="mpVal" placeholder="global.rpip.linkup.onl:35001:USER:PASS"></div>
  <div class="modal-btns"><button onclick="closeModal('mProxy')">Batal</button><button class="btn-pri" onclick="submitProxy()">Terapkan Proxy</button></div>
</div></div>

<!-- Auto-Link Modal -->
<div class="modal-bg" id="mLink"><div class="modal">
  <div class="modal-h"><h3>Auto-Link Akun &middot; <span id="mlTarget" style="color:var(--sky)"></span></h3><button class="btn-ghost" onclick="closeModal('mLink')">&#10005;</button></div>
  <div class="field"><label>Full Cookie Header (memori saja, langsung dihapus)</label><textarea id="mlCookie" rows="4" placeholder="brd_sess_id=...; auth=1; ..."></textarea></div>
  <div class="field"><label>Nama Device (opsional)</label><input id="mlName" placeholder="mis. win-1.9"></div>
  <div class="modal-btns"><button onclick="closeModal('mLink')">Batal</button><button class="btn-pri" onclick="submitLink()">Auto-Link</button></div>
</div></div>

<!-- Batch PowerShell Modal -->
<div class="modal-bg" id="mCmd"><div class="modal">
  <div class="modal-h"><h3>Batch PowerShell &middot; <span id="mcTarget" style="color:var(--sky)"></span></h3><button class="btn-ghost" onclick="closeModal('mCmd')">&#10005;</button></div>
  <div class="field"><label>Perintah PowerShell (output tampil di Live Console)</label><textarea id="mcVal" class="mono" rows="4" placeholder="Get-Content 'C:\ProgramData\EarnAppTunnel\logs\supervisor.log' -Tail 20"></textarea></div>
  <div class="modal-btns"><button onclick="closeModal('mCmd')">Batal</button><button class="btn-pri" onclick="submitCmd()">Jalankan</button></div>
</div></div>

<!-- Diet Modal -->
<div class="modal-bg" id="mDiet"><div class="modal">
  <div class="modal-h"><h3>Diet File .vmx (VM Stopped)</h3><button class="btn-ghost" onclick="closeModal('mDiet')">&#10005;</button></div>
  <div class="field"><label>Target RAM per VM</label>
    <select id="mdRam">
      <option value="0">Jangan ubah RAM (cuma matikan .vmem / 3D / Audio)</option>
      <option value="768" selected>768 MB (Rekomendasi GUI -- Anti Swap HDD)</option>
      <option value="640">640 MB</option>
      <option value="512">512 MB (Khusus 32-bit / Full Non-GUI + v5.6)</option>
      <option value="1024">1024 MB</option>
    </select>
  </div>
  <div class="modal-btns"><button onclick="closeModal('mDiet')">Batal</button><button class="btn-pri" onclick="submitDiet()">Jalankan Diet</button></div>
</div></div>

<!-- Settings Modal -->
<div class="modal-bg" id="mSettings"><div class="modal">
  <div class="modal-h"><h3>Pengaturan Fleet &amp; PC Host</h3><button class="btn-ghost" onclick="closeModal('mSettings')">&#10005;</button></div>
  <div class="field"><label>Folder VMware (VmRoot)</label><input id="sRoot" class="mono"></div>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
    <div class="field"><label>Jeda Start NOGUI (detik)</label><input id="sStag" type="number" min="5" max="120"></div>
    <div class="field"><label>Batas Antrean Disk (Queue)</label><input id="sQ" type="number" min="1" max="50"></div>
  </div>
  <label class="chkline"><input type="checkbox" class="cb" id="sAutoDiet"> <span>Auto-Diet otomatis saat deteksi VM baru &amp; sebelum Start</span></label>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:8px">
    <div class="field"><label>Target RAM Auto-Diet</label>
      <select id="sAutoRam">
        <option value="0">Jangan ubah RAM</option>
        <option value="768">768 MB (Default)</option>
        <option value="640">640 MB</option>
        <option value="512">512 MB (Non-GUI)</option>
        <option value="1024">1024 MB</option>
      </select>
    </div>
    <div class="field"><label>RAM Kembali Setelah WD</label>
      <select id="sWdRam">
        <option value="768">768 MB (Default)</option>
        <option value="640">640 MB</option>
        <option value="512">512 MB (Non-GUI)</option>
      </select>
    </div>
  </div>
  <div class="field"><button class="btn-sm" style="width:100%" onclick="addDefenderExclusion()">Tambah Folder VM ke Windows Defender Exclusion (Admin)</button></div>
  <div class="modal-btns"><button onclick="closeModal('mSettings')">Batal</button><button class="btn-pri" onclick="saveSettings()">Simpan</button></div>
</div></div>

<!-- Interactive Web CMD Terminal Modal -->
<div class="modal-bg" id="mTerm"><div class="modal wide">
  <div class="modal-h">
    <h3>Web Terminal &middot; <span id="mtTarget" style="color:var(--sky)"></span></h3>
    <div style="display:flex;gap:6px;align-items:center">
      <select id="mtShell" style="padding:4px 8px;font-size:12px">
        <option value="cmd" selected>CMD (Admin)</option>
        <option value="ps">PowerShell</option>
      </select>
      <button class="btn-sm" onclick="clearTerm()">Clear</button>
      <button class="btn-ghost" onclick="closeModal('mTerm')">&#10005;</button>
    </div>
  </div>
  <div class="term-chips">
    <button class="btn-sm" onclick="runTermPreset('earnapp-status')">earnapp-status</button>
    <button class="btn-sm" onclick="runTermPreset('gui-off')">gui-off</button>
    <button class="btn-sm" onclick="runTermPreset('ipconfig')">ipconfig</button>
    <button class="btn-sm" onclick="runTermPreset('whoami')">whoami</button>
    <button class="btn-sm btn-em" onclick="openInstallFromTerm()">Install Baru v5.6...</button>
  </div>
  <pre class="term-box mono" id="termOut"></pre>
  <div class="term-bar">
    <input id="termIn" class="mono" placeholder="Ketik perintah CMD lalu tekan Enter..." autocomplete="off">
    <button class="btn-pri" id="termRunBtn" onclick="sendTermCmd()">Jalankan</button>
  </div>
</div></div>

<!-- Fresh Install Modal -->
<div class="modal-bg" id="mInstall"><div class="modal">
  <div class="modal-h"><h3>Install v5.6 &middot; <span id="miTarget" style="color:var(--sky)"></span></h3><button class="btn-ghost" onclick="closeModal('mInstall')">&#10005;</button></div>
  <div class="field"><label>Proxy (host:port:user:pass | IP:PORT lokal | socks5:// | http://)</label><input id="miProxy" placeholder="global.rpip.linkup.onl:35001:USER:PASS"></div>
  <div class="field"><label>Full Cookie Header (opsional &middot; memori saja)</label><textarea id="miCookie" rows="3" placeholder="Kosongkan bila ingin auto-link nanti"></textarea></div>
  <div class="field"><label>Nama Device (opsional)</label><input id="miDevName" placeholder="Otomatis pakai nama VM"></div>
  <label class="chkline"><input type="checkbox" class="cb" id="miNonGui" checked> <span>Otomatis aktifkan Full Non-GUI (CMD Admin + matikan 12 service berat)</span></label>
  <label class="chkline"><input type="checkbox" class="cb" id="miReboot" checked> <span>Reboot otomatis setelah install selesai</span></label>
  <div class="modal-btns"><button onclick="closeModal('mInstall')">Batal</button><button class="btn-pri" onclick="submitInstall()">Install Sekarang (0 KB Lokal)</button></div>
</div></div>

<script>
const CSRF = "__CSRF_TOKEN__";
let fleet = null;
let modalIds = [];
let selectedSet = new Set();
let jobsCache = [];
let refTimer = null;
let curFilter = 'all';
let hadRunningJob = false;

function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}

async function apiPost(url, data={}){
  const r = await fetch(url,{method:'POST',headers:{'Content-Type':'application/json','X-CSRF-Token':CSRF},body:JSON.stringify(data)});
  return await r.json();
}

function closeMenus(){
  document.getElementById('rowMenu').classList.remove('open');
  document.getElementById('selMenu').classList.remove('open');
}
document.addEventListener('click', e=>{
  if(!e.target.closest('.menu-pop') && !e.target.closest('[data-menu-btn]')) closeMenus();
});
document.addEventListener('keydown', e=>{
  if(e.key === 'Escape'){
    closeMenus();
    document.querySelectorAll('.modal-bg').forEach(m=>{ if(m.style.display==='flex') m.style.display='none'; });
  }
});
document.querySelectorAll('.modal-bg').forEach(bg=>{
  bg.addEventListener('click', e=>{ if(e.target === bg) bg.style.display='none'; });
});

function setFilter(f){
  curFilter = f;
  ['all','running','online','issue','stopped'].forEach(k=>{
    const el = document.getElementById('ft-'+k);
    if(el) el.classList.toggle('active', k===f);
  });
  renderTable();
}

function isIssue(v){
  return ['WAIT-JS','STALE','PROXY-DN','OFFLINE','CUJO/SNI','IP-BLK','NO-DATA'].includes(v.state);
}

function matchFilter(v){
  if(curFilter==='running' && v.power!=='RUNNING') return false;
  if(curFilter==='online' && v.state!=='ONLINE') return false;
  if(curFilter==='stopped' && v.power==='RUNNING') return false;
  if(curFilter==='issue' && !isIssue(v)) return false;
  const q = (document.getElementById('vmSearch')?.value || '').trim().toLowerCase();
  if(q){
    const hay = `${v.name} ${v.egress_ip} ${v.isp} ${v.state} ${v.version}`.toLowerCase();
    if(!hay.includes(q)) return false;
  }
  return true;
}

function updateBulkBar(){
  const n = selectedSet.size;
  document.getElementById('selCount').textContent = `${n} VM dipilih`;
  document.getElementById('bulkBar').classList.toggle('show', n > 0);
}

function clearSelection(){
  selectedSet.clear();
  const ca = document.getElementById('chkAll');
  if(ca) ca.checked = false;
  renderTable();
}

function toggleOne(id, on){
  if(on) selectedSet.add(id); else selectedSet.delete(id);
  renderTable();
}

function toggleAll(on){
  if(!fleet) return;
  fleet.vms.forEach(v=>{
    if(!matchFilter(v)) return;
    if(on) selectedSet.add(v.vm_id); else selectedSet.delete(v.vm_id);
  });
  renderTable();
}

function toggleSelectMenu(ev){
  ev.stopPropagation();
  const m = document.getElementById('selMenu');
  const was = m.classList.contains('open');
  closeMenus();
  if(was) return;
  const r = ev.currentTarget.getBoundingClientRect();
  m.style.top = (r.bottom + 6) + 'px';
  m.style.left = Math.max(12, r.right - 210) + 'px';
  m.classList.add('open');
}

function quickSel(mode){
  closeMenus();
  if(!fleet) return;
  selectedSet.clear();
  if(mode==='running') fleet.vms.forEach(v=>{ if(v.power==='RUNNING') selectedSet.add(v.vm_id); });
  else if(mode==='stopped') fleet.vms.forEach(v=>{ if(v.power!=='RUNNING' && !v.exclude_default) selectedSet.add(v.vm_id); });
  else if(mode==='issue') fleet.vms.forEach(v=>{ if(isIssue(v)) selectedSet.add(v.vm_id); });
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
function triggerWdIdx(i, mode){const v=vmByIdx(i); if(v) triggerWd(v.vm_id, v.name, mode);}

async function triggerWd(id, name, mode){
  const msg = mode === 'enter'
    ? `Masuk Mode WD di ${name}?\n- Power Off -> Naikkan RAM ke 2 GB (2048M)\n- Nyalakan layar GUI + otomatis buka Chrome ke EarnApp`
    : `Selesai WD di ${name}?\n- Power Off -> Diet RAM kembali ke ${(fleet && fleet.config && fleet.config.wd_return_ram_mb) || 768} MB\n- Nyalakan ulang mode NOGUI (background)`;
  if(!confirm(msg)) return;
  const r = await apiPost('/api/wd', {vm_id: id, mode: mode});
  handleJobResp(r);
}

function openRowMenu(ev, i){
  ev.stopPropagation();
  const v = vmByIdx(i);
  if(!v) return;
  const m = document.getElementById('rowMenu');
  const key = 'vm-' + i;
  const was = m.classList.contains('open') && m.dataset.key === key;
  closeMenus();
  if(was) return;
  m.dataset.key = key;
  const wdMenuBtn = v.wd_mode
    ? `<button class="menu-item em" onclick="rowAct(${i},'wd_exit')">Selesai WD (Diet 768M + NOGUI)</button>`
    : `<button class="menu-item" style="color:#a5b4fc" onclick="rowAct(${i},'wd_enter')">Mode WD (2GB + GUI + Chrome)</button>`;
  m.innerHTML = `
    ${wdMenuBtn}
    <div class="menu-div"></div>
    <button class="menu-item" onclick="rowAct(${i},'status')">Status Detail</button>
    <button class="menu-item" onclick="rowAct(${i},'proxy')">Ganti Proxy</button>
    <button class="menu-item em" onclick="rowAct(${i},'upgrade_nongui')">1-Klik v5.6 + Non-GUI</button>
    <button class="menu-item" onclick="rowAct(${i},'fresh_install')">Install Baru / Ulang (v5.6)</button>
    <button class="menu-item" onclick="rowAct(${i},'nongui')">Full Non-GUI (gui-off)</button>
    <button class="menu-item" onclick="rowAct(${i},'upgrade_v56')">Upgrade v5.6 Saja</button>
    <button class="menu-item" onclick="rowAct(${i},'link_cookie')">Auto-Link Cookie</button>
    <button class="menu-item" onclick="rowAct(${i},'new_node')">Reset UUID Baru</button>
    <button class="menu-item" onclick="rowAct(${i},'custom_cmd')">Batch PowerShell</button>
    <div class="menu-div"></div>
    <button class="menu-item" onclick="rowAct(${i},'reset_soft')">Reboot</button>
    <button class="menu-item" onclick="rowAct(${i},'gui_on')">Restore GUI (gui-on)</button>
    <button class="menu-item" onclick="rowAct(${i},'start_gui')">Buka Tab VMware GUI</button>
  `;
  m.classList.add('open');
  const r = ev.currentTarget.getBoundingClientRect();
  const mw = 225, mh = m.offsetHeight || 360;
  const left = Math.max(12, Math.min(window.innerWidth - mw - 12, r.right - mw));
  const top = (r.bottom + 6 + mh > window.innerHeight) ? Math.max(12, r.top - mh - 6) : (r.bottom + 6);
  m.style.left = left + 'px';
  m.style.top = top + 'px';
}

function rowAct(i, act){
  closeMenus();
  const v = vmByIdx(i);
  if(!v) return;
  if(act==='wd_enter') return triggerWd(v.vm_id, v.name, 'enter');
  if(act==='wd_exit') return triggerWd(v.vm_id, v.name, 'exit');
  if(act==='proxy') return openProxy(v.vm_id, v.name);
  if(act==='start_gui' || act==='reset_soft' || act==='stop_soft') return singlePower(v.vm_id, act);
  if(act==='fresh_install') return openInstall(v.vm_id, v.name);
  if(act==='custom_cmd') return openCustomCmd([v.vm_id], v.name);
  if(act==='link_cookie'){
    if(!needAuth()) return;
    modalIds=[v.vm_id]; document.getElementById('mlTarget').textContent=v.name;
    document.getElementById('mlCookie').value=''; document.getElementById('mlName').value=v.name;
    document.getElementById('mLink').style.display='flex'; return;
  }
  singleGuest(v.vm_id, act);
}

function renderStatusCell(v){
  if(v.power !== 'RUNNING'){
    const lbl = v.power === 'SUSPENDED' ? 'Dijeda' : 'Mati';
    const cls = v.power === 'SUSPENDED' ? 'st-warn' : 'st-off';
    return `<span class="st ${cls}"><span class="sdot"></span>${lbl}</span><div class="cell-sub">${v.power === 'SUSPENDED' ? 'Mesin dijeda' : 'Mesin mati'}</div>`;
  }
  let cls = 'st-cy', lbl = v.state;
  if(v.state==='ONLINE'){ cls='st-ok'; lbl='Online'; }
  else if(v.state==='STALE'){ cls='st-warn'; lbl='Telat Lapor'; }
  else if(v.state==='WAIT-JS'){ cls='st-warn'; lbl='Menyambung'; }
  else if(v.state==='PROXY-DN'){ cls='st-err'; lbl='Proxy Mati'; }
  else if(v.state==='OFFLINE'){ cls='st-err'; lbl='Tunnel Mati'; }
  else if(v.state==='CUJO/SNI'){ cls='st-err'; lbl='Diblokir Router'; }
  else if(v.state==='IP-BLK'){ cls='st-err'; lbl='IP Diblokir'; }
  else if(v.state==='NO-DATA'){ cls='st-cy'; lbl='Belum Setup'; }
  const sub = v.proxy_down ? esc(v.proxy_down.slice(0,26)) : (v.age_str && v.age_str !== '-' ? `Kabar ${esc(v.age_str)} lalu` : 'Menunggu kabar');
  const tip = v.proxy_down ? ` title="${esc(v.proxy_down)}"` : (v.state==='STALE' ? ' title="Laporan dari dalam VM belum masuk >15 menit (biasanya bug WMI v5.4; proxy & EarnApp sering tetap aktif)"' : '');
  return `<div${tip}><span class="st ${cls}"><span class="sdot"></span>${esc(lbl)}</span><div class="cell-sub mono">${sub}</div></div>`;
}

function renderGuestRamCell(v){
  if(v.power !== 'RUNNING' || v.guest_ram==='-' || v.guest_ram_free_mb===null) return '<span class="mut">-</span>';
  const tot = v.guest_ram_total_mb || v.ram_mb || 768;
  const free = v.guest_ram_free_mb;
  const usedPct = Math.max(0, Math.min(100, Math.round(((tot - free) / tot) * 100)));
  let clr = 'var(--em)';
  if(free < 60) clr = 'var(--rose)';
  else if(free < 120) clr = 'var(--amb)';
  return `<div class="ram-box" title="Free ${free} MB dari ${tot} MB (${usedPct}% terpakai)">
    <div class="ram-top"><span class="mono" style="color:${clr};font-weight:600">${free}M free</span><span class="mut mono">${usedPct}%</span></div>
    <div class="ram-track"><div class="ram-fill" style="width:${usedPct}%;background:${clr}"></div></div>
  </div>`;
}

function renderNetCell(v){
  if(v.power !== 'RUNNING' || v.egress_ip === '-'){
    return '<span class="mut">-</span>';
  }
  const isp = v.isp === '-' ? '' : (v.isp.length > 22 ? v.isp.slice(0, 20) + '..' : v.isp);
  const ipTag = v.ip_status === 'CLEAN' ? '<span class="tag-xs em">BERSIH</span>'
    : (v.ip_status === 'BLOCKED' ? '<span class="tag-xs rose">BLOKIR</span>' : '');
  const sniTag = v.smartsni ? '<span class="tag-xs" title="SmartSNI bypass aktif">SNI</span>' : '';
  return `<div class="cell-main mono" style="font-size:12.5px;font-weight:500">${esc(v.egress_ip)} ${ipTag}${sniTag}</div>
          <div class="cell-sub" title="${esc(v.isp)}">${esc(isp || '-')}</div>`;
}

function renderTable(){
  const tb = document.getElementById('vmBody');
  if(!fleet || !fleet.vms.length){
    tb.innerHTML = '<tr><td colspan="7" class="mut" style="text-align:center;padding:34px">Tidak ada file .vmx ditemukan di folder VM. Cek tombol Pengaturan.</td></tr>';
    updateBulkBar();
    return;
  }
  const items = fleet.vms.map((v, i) => ({v, i})).filter(x => matchFilter(x.v));
  if(!items.length){
    tb.innerHTML = '<tr><td colspan="7" class="mut" style="text-align:center;padding:30px">Tidak ada mesin VM yang cocok dengan filter / pencarian.</td></tr>';
    updateBulkBar();
    return;
  }
  tb.innerHTML = items.map(({v, i})=>{
    const isSel = selectedSet.has(v.vm_id);
    const dietBadge = v.diet_ok ? `<span style="color:var(--em)">DIET</span>` : `<span style="color:var(--rose);font-weight:600">NO-DIET</span>`;
    const verTxt = v.version && v.version !== '-' ? ` &middot; v${esc(v.version)}` : '';
    const isMaster = /^win-1$/i.test(v.name);
    const wdTag = v.wd_mode ? '<span class="tag-xs ind">MODE WD</span>' : '';
    const extraTag = (v.exclude_default ? '<span class="tag-xs amb">skip</span>' : (isMaster ? '<span class="tag-xs">master</span>' : '')) + (wdTag ? ' ' + wdTag : '');
    const peerTxt = v.power !== 'RUNNING' ? '<span class="mut">-</span>'
      : (v.jscid === 'DOWN' ? '<span class="tag-xs rose mono">PUTUS</span>'
        : (v.jscid === 'WAIT' ? '<span class="tag-xs amb mono">TUNGGU</span>'
          : `<span class="mono txt2">${esc(v.jscid)}</span>`));

    let acts = '';
    if(v.power === 'RUNNING'){
      const isNewVm = v.state === 'NO-DATA';
      const instBtn = isNewVm
        ? `<button class="btn-sm btn-em" onclick="openInstallIdx(${i})">Install</button>`
        : '';
      const wdBtn = v.wd_mode
        ? `<button class="btn-sm btn-em" onclick="triggerWdIdx(${i},'exit')" title="Selesai WD: Power Off -> Diet 768M -> Start NOGUI">Selesai WD</button>`
        : (!isMaster && !isNewVm ? `<button class="btn-ghost ind" onclick="triggerWdIdx(${i},'enter')" title="Mode WD: Power Off -> 2GB -> GUI + Auto-Chrome"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/></svg>WD</button>` : '');
      const proxyBtn = !isNewVm
        ? `<button class="btn-ghost" onclick="openProxyIdx(${i})" title="Ganti Proxy"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/></svg>Proxy</button>`
        : '';
      acts = `${instBtn}${wdBtn}
        <button class="btn-ghost sky" onclick="openTermIdx(${i})" title="Buka Web CMD Terminal"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/></svg>CMD</button>
        ${proxyBtn}
        <button class="btn-ghost danger" onclick="singlePowerIdx(${i},'stop_hard')" title="Power Off instan"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18.36 6.64a9 9 0 1 1-12.73 0"/><line x1="12" y1="2" x2="12" y2="12"/></svg>Off</button>
        <button class="btn-ghost" data-menu-btn="1" onclick="openRowMenu(event,${i})" title="Menu lainnya"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="1.5"/><circle cx="19" cy="12" r="1.5"/><circle cx="5" cy="12" r="1.5"/></svg></button>`;
    } else {
      const wdStopBtn = v.wd_mode
        ? `<button class="btn-sm btn-em" onclick="triggerWdIdx(${i},'exit')" title="Selesai WD: Diet 768M -> Start NOGUI">Selesai WD</button>`
        : (!isMaster && !v.exclude_default ? `<button class="btn-ghost ind" onclick="triggerWdIdx(${i},'enter')" title="Mode WD: 2GB -> GUI + Auto-Chrome"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="5" width="20" height="14" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/></svg>WD</button>` : '');
      acts = `${wdStopBtn}
        <button class="btn-ghost ok" onclick="singlePowerIdx(${i},'start_nogui')" title="Start NOGUI"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polygon points="5 3 19 12 5 21 5 3"/></svg>Start</button>
        <button class="btn-ghost sky" onclick="openCloneIdx(${i})" title="Buat Linked Clone dari VM ini"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="9" y="9" width="13" height="13" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/></svg>Clone</button>
        <button class="btn-ghost" onclick="singlePowerIdx(${i},'start_gui')" title="Buka layar VMware GUI"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/></svg>GUI</button>`;
    }

    return `<tr class="${isSel?'sel':''}">
      <td><input type="checkbox" class="cb" ${isSel?'checked':''} onchange="toggleIdx(${i},this.checked)"></td>
      <td>
        <div class="cell-main">${esc(v.name)} ${extraTag}</div>
        <div class="cell-sub mono">${v.ram_mb}M &middot; ${dietBadge}${verTxt}</div>
      </td>
      <td>${renderStatusCell(v)}</td>
      <td>${renderGuestRamCell(v)}</td>
      <td>${renderNetCell(v)}</td>
      <td>${peerTxt}</td>
      <td class="r"><div class="acts">${acts}</div></td>
    </tr>`;
  }).join('');
  updateBulkBar();
}

async function refreshFleet(){
  document.getElementById('lastSync').textContent = 'Syncing...';
  try{
    const r = await fetch('/api/fleet');
    fleet = await r.json();
    const s = fleet.summary, h = fleet.host, c = fleet.config;
    document.getElementById('lastSync').textContent = 'Sync ' + fleet.ts_str.split(' ')[1];
    document.getElementById('autoDietMeta').textContent = c.auto_diet
      ? (c.auto_diet_ram_mb >= 512 ? `Auto-Diet ON (${c.auto_diet_ram_mb}M)` : 'Auto-Diet ON')
      : 'Auto-Diet OFF';

    document.getElementById('kRun').textContent = s.running;
    document.getElementById('kTot').textContent = `/ ${s.total}`;
    document.getElementById('bRun').style.width = s.total ? Math.round((s.running/s.total)*100)+'%' : '0%';
    document.getElementById('kRoot').textContent = c.vm_root;

    document.getElementById('kOn').textContent = s.online;
    const onPct = s.running ? Math.round((s.online/s.running)*100) : 0;
    document.getElementById('kOnPct').textContent = s.running ? `${onPct}%` : '';
    document.getElementById('bOn').style.width = onPct + '%';

    const issueCnt = fleet.vms.filter(isIssue).length;
    const kIs = document.getElementById('kIssue');
    kIs.textContent = issueCnt;
    kIs.style.color = issueCnt === 0 ? 'var(--em)' : (s.down_blk > 0 ? 'var(--rose)' : 'var(--amb)');
    const bIs = document.getElementById('bIssue');
    bIs.style.width = s.running ? Math.min(100, Math.round((issueCnt/s.running)*100))+'%' : '0%';
    bIs.style.background = s.down_blk > 0 ? 'var(--rose)' : (issueCnt > 0 ? 'var(--amb)' : 'var(--em)');
    document.getElementById('kIssueSub').textContent = `Telat Lapor: ${s.wait}  |  Error: ${s.down_blk}  |  Belum Setup: ${s.no_data}`;

    document.getElementById('kCpu').textContent = `${h.cpu_pct}%`;
    const qEl = document.getElementById('kQ');
    qEl.textContent = h.hdd_queue >= 0 ? `Q=${h.hdd_queue}` : 'Q=?';
    qEl.style.color = h.hdd_queue > 15 ? 'var(--rose)' : (h.hdd_queue > 5 ? 'var(--amb)' : 'var(--em)');
    document.getElementById('bCpu').style.width = Math.min(100, Math.round(h.cpu_pct || 0)) + '%';
    const diskState = h.hdd_queue <= 4 ? 'Lancar' : (h.hdd_queue <= 15 ? 'Sedang' : 'Padat');
    document.getElementById('kDiskSub').textContent = `Disk ${h.hdd_drive} ${h.hdd_disk_pct>=0?h.hdd_disk_pct+'%':''} (${diskState})`;

    const freeGb = (h.ram_free_mb / 1024).toFixed(1);
    const totGb = (h.ram_total_mb / 1024).toFixed(1);
    const ramPct = Math.max(0, Math.min(100, h.ram_used_pct || 0));
    document.getElementById('kRamFree').textContent = freeGb;
    document.getElementById('kRamTot').textContent = `/ ${totGb} GB free`;
    const bRam = document.getElementById('bHostRam');
    bRam.style.width = ramPct + '%';
    bRam.style.background = ramPct > 92 ? 'var(--amb)' : 'var(--sky)';
    document.getElementById('kRamSub').textContent = `Terpakai ${ramPct}% dari ${totGb} GB`;

    const stopCnt = fleet.vms.filter(v => v.power !== 'RUNNING').length;
    document.getElementById('fc-all').textContent = s.total;
    document.getElementById('fc-running').textContent = s.running;
    document.getElementById('fc-online').textContent = s.online;
    document.getElementById('fc-issue').textContent = issueCnt;
    document.getElementById('fc-stopped').textContent = stopCnt;

    const b = document.getElementById('hddBanner');
    const lowRamVms = fleet.vms.filter(v => v.power==='RUNNING' && v.guest_ram_free_mb !== null && v.guest_ram_free_mb < 60);
    const msgs = [];
    if(lowRamVms.length > 0){
      msgs.push(`Perhatian: ${lowRamVms.length} VM sisa RAM guest < 60 MB (${lowRamVms.slice(0,4).map(x=>x.name).join(', ')}). Pertimbangkan upgrade v5.6 + Full Non-GUI atau naikkan RAM ke 768 MB.`);
    }
    if(h.hdd_queue > 15){
      msgs.push(`Antrean disk ${h.hdd_drive} sedang tinggi (Queue=${h.hdd_queue}, ${h.hdd_disk_pct}%).`);
    }
    if(msgs.length){ b.style.display='block'; b.textContent=msgs.join('  |  '); } else { b.style.display='none'; }

    const ap = document.getElementById('authPillBtn');
    const at = document.getElementById('authPillTxt');
    if(c.auth_set){
      ap.className = 'auth-pill ok';
      at.textContent = `Guest: ${c.auth_user}`;
    } else {
      ap.className = 'auth-pill warn';
      at.textContent = 'Guest Auth';
    }
    renderTable();
  } catch(e){
    document.getElementById('lastSync').textContent = 'Offline';
  }
}

function openAuthModal(){
  if(fleet && fleet.config.auth_user) document.getElementById('gUser').value = fleet.config.auth_user;
  document.getElementById('mAuth').style.display = 'flex';
  setTimeout(()=>document.getElementById(document.getElementById('gUser').value ? 'gPass' : 'gUser').focus(), 50);
}
async function saveCreds(){
  const u = document.getElementById('gUser').value.trim();
  const p = document.getElementById('gPass').value;
  const r = await apiPost('/api/auth',{user:u,pass:p});
  if(r.ok){ document.getElementById('gPass').value=''; closeModal('mAuth'); refreshFleet(); } else alert(r.error||'Gagal');
}
async function clearCreds(){
  await apiPost('/api/auth/clear');
  document.getElementById('gPass').value='';
  closeModal('mAuth');
  refreshFleet();
}
function needAuth(){
  if(!fleet || !fleet.config.auth_set){
    openAuthModal();
    return false;
  }
  return true;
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
async function singleGuest(id, act){
  if(!needAuth()) return;
  const r = await apiPost('/api/guest',{action:act,vm_ids:[id]});
  handleJobResp(r);
}
async function batchGuest(act){
  if(!needAuth()) return;
  const ids = selectedIds();
  if(!ids.length) return alert('Centang minimal 1 VM dulu.');
  if((act==='upgrade_v56' || act==='upgrade_nongui') && !confirm(`Jalankan pada ${ids.length} VM dari win-install.ps1 lokal (0 KB download)?`)) return;
  const r = await apiPost('/api/guest',{action:act,vm_ids:ids});
  handleJobResp(r);
}

function openProxy(id, name){
  if(!needAuth()) return;
  modalIds=[id]; document.getElementById('mpTarget').textContent=name;
  document.getElementById('mpVal').value='';
  document.getElementById('mProxy').style.display='flex';
  setTimeout(()=>document.getElementById('mpVal').focus(), 50);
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
  if(!stopped.length) return alert('Tidak ada VM yang Stopped untuk dijadikan induk Linked Clone! Matikan dulu VM utama (mis. win-1).');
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
  if(!ids.length) return alert('Centang minimal 1 VM (yang Stopped) dulu.');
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
  document.getElementById('sWdRam').value = String(fleet.config.wd_return_ram_mb || 768);
  document.getElementById('mSettings').style.display='flex';
}
async function saveSettings(){
  const r = await apiPost('/api/settings',{
    vm_root: document.getElementById('sRoot').value.trim(),
    stagger_sec: parseInt(document.getElementById('sStag').value,10)||30,
    max_hdd_queue: parseInt(document.getElementById('sQ').value,10)||6,
    auto_diet: document.getElementById('sAutoDiet').checked,
    auto_diet_ram_mb: parseInt(document.getElementById('sAutoRam').value,10)||0,
    wd_return_ram_mb: parseInt(document.getElementById('sWdRam').value,10)||768,
  });
  closeModal('mSettings');
  if(r.ok) refreshFleet(); else alert(r.error||'Gagal');
}
async function addDefenderExclusion(){
  const r = await apiPost('/api/defender_exclude');
  alert(r.ok ? r.message : ('Gagal: ' + (r.error||'')));
}

let termVmId = '', termVmName = '', termHist = [], termHistIdx = -1, termBusy = false;
function openTerm(id, name){
  if(!needAuth()) return;
  termVmId = id; termVmName = name;
  document.getElementById('mtTarget').textContent = name;
  document.getElementById('termOut').textContent = `[Web Terminal terhubung ke ${name} via VMware Tools]\n[i] Ketik perintah CMD/PowerShell lalu tekan Enter (panah Atas/Bawah untuk riwayat).\n\n`;
  document.getElementById('termIn').value = '';
  document.getElementById('mTerm').style.display = 'flex';
  setTimeout(()=>document.getElementById('termIn').focus(), 60);
}
function clearTerm(){ document.getElementById('termOut').textContent = `[Terminal ${termVmName} dibersihkan]\n`; }
function runTermPreset(cmd){ document.getElementById('termIn').value = cmd; sendTermCmd(); }
function openInstallFromTerm(){ closeModal('mTerm'); openInstall(termVmId, termVmName); }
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
  out.textContent += (sh === 'cmd' ? 'C:\\Windows\\System32> ' : 'PS> ') + cmd + '\n';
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
  else if(e.key === 'ArrowUp'){ if(termHist.length && termHistIdx > 0){ e.preventDefault(); termHistIdx--; e.target.value = termHist[termHistIdx]; } }
  else if(e.key === 'ArrowDown'){ if(termHistIdx < termHist.length - 1){ e.preventDefault(); termHistIdx++; e.target.value = termHist[termHistIdx]; } else { termHistIdx = termHist.length; e.target.value = ''; } }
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
  setTimeout(()=>document.getElementById('miProxy').focus(), 50);
}
async function submitInstall(){
  const px = document.getElementById('miProxy').value.trim();
  const ck = document.getElementById('miCookie').value.trim();
  const dn = document.getElementById('miDevName').value.trim();
  const ng = document.getElementById('miNonGui').checked;
  const rb = document.getElementById('miReboot').checked;
  if(!px) return alert('Masukkan proxy dulu.');
  closeModal('mInstall');
  const r = await apiPost('/api/guest', {action:'fresh_install',vm_ids:modalIds,proxy:px,cookie:ck,device_name:dn,apply_nongui:ng,auto_reboot:rb});
  document.getElementById('miCookie').value = '';
  handleJobResp(r);
}

function closeModal(id){document.getElementById(id).style.display='none';}
function exportCsv(){window.location.href='/api/export.csv';}
function toggleConsole(forceShow){
  const ws = document.getElementById('workspace');
  const btn = document.getElementById('hdrConsoleBtn');
  const hidden = (forceShow === true) ? (ws.classList.remove('no-console'), false)
    : ws.classList.toggle('no-console');
  if(btn) btn.classList.toggle('btn-sky', !hidden);
}

function fmtDur(sec){
  const s = Math.max(0, Math.floor(sec || 0));
  const m = Math.floor(s / 60), r = s % 60;
  return (m > 0 ? `${m}m ` : '') + String(r).padStart(2, '0') + 's';
}
function statusIndo(st){
  if(st === 'running') return {txt:'PROSES', cls:'ind', clr:'var(--sky)'};
  if(st === 'done') return {txt:'BERHASIL', cls:'em', clr:'var(--em)'};
  if(st === 'warn') return {txt:'PERINGATAN', cls:'amb', clr:'var(--amb)'};
  if(st === 'cancelled') return {txt:'DIBATALKAN', cls:'amb', clr:'var(--amb)'};
  if(st === 'error') return {txt:'GAGAL', cls:'rose', clr:'var(--rose)'};
  return {txt:'SIAP', cls:'', clr:'var(--mut)'};
}
async function cancelActiveJob(){
  const id = document.getElementById('jobSelect')?.value;
  const j = jobsCache.find(x=>x.id===id);
  if(!j || j.status !== 'running') return;
  if(!confirm(`Hentikan proses "${j.title}" sekarang?`)) return;
  const btn = document.getElementById('cancelJobBtn');
  if(btn){ btn.disabled = true; btn.textContent = 'Menghentikan...'; }
  try{
    const r = await apiPost('/api/jobs/cancel', {job_id: j.id});
    if(!r.ok) alert(r.error || 'Gagal membatalkan proses.');
    refreshJobs(j.id);
  } catch(e){
    alert('Gagal menghubungi server.');
    if(btn){ btn.disabled = false; btn.textContent = 'Batal'; }
  }
}
function selectJobById(id){
  const sel = document.getElementById('jobSelect');
  if(sel) sel.value = id;
  renderActiveJob(true);
}
function scrollLogBottom(){
  const box = document.getElementById('jobLog');
  if(box) box.scrollTop = box.scrollHeight;
}
function copyActiveLog(){
  const id = document.getElementById('jobSelect')?.value;
  const j = jobsCache.find(x=>x.id===id);
  const txt = j ? (j.logs || []).join('\n') : '';
  if(!txt) return;
  const btn = document.getElementById('copyLogBtn');
  if(navigator.clipboard && navigator.clipboard.writeText){
    navigator.clipboard.writeText(txt).then(()=>{
      const old = btn.textContent; btn.textContent = 'Tersalin';
      setTimeout(()=>btn.textContent = old, 1400);
    }).catch(()=>{});
  }
}
function renderLogLineHtml(raw){
  const m = /^\[(\d{2}:\d{2}:\d{2})\]\s?(.*)$/.exec(raw);
  const ts = m ? m[1] : '';
  const body = m ? m[2] : raw;
  const trim = body.trim();
  if(!trim) return '';
  if(/^={3,}/.test(trim) && /={3,}$/.test(trim)){
    const clean = trim.replace(/^=+\s*/, '').replace(/\s*=+$/, '');
    if(!clean) return '';
    return `<div class="log-sec"><span>${esc(clean)}</span><span class="log-ts">${esc(ts)}</span></div>`;
  }
  if(/^-{4,}$/.test(trim)) return '';
  const subM = /^---\s*(.+?)\s*---$/.exec(trim);
  if(subM) return `<div class="log-sub">${esc(subM[1])}</div>`;
  let cls = '';
  if(/^\[X\]|^\[ERROR\]|Gagal|Error:|GAGAL|ditolak|Dibatalkan/i.test(trim)) cls = 'err';
  else if(/^\[!\]|WARNING|Peringatan|PERINGATAN|belum/i.test(trim)) cls = 'warn';
  else if(/^\[\+\]|BERHASIL|AKTIF|ONLINE|SUKSES|selesai|\bOK\b|CLEAN/i.test(trim)) cls = 'ok';
  else if(/^\[\*\]|^\[[0-9]+\/[0-9]+\]|^\[AUTO-DIET\]/i.test(trim)) cls = 'step';
  else if(/^\[i\]|^\[HDD-wait/i.test(trim)) cls = 'info';

  const kv = /^([A-Za-z0-9 ._\/()-]{2,26}?)\s+:\s+(.+)$/.exec(trim);
  if(kv && !trim.startsWith('[')){
    const k = kv[1].trim();
    const vCls = cls ? '' : ' log-v';
    return `<div class="log-ln kv ${cls}"><span class="log-ts">${esc(ts)}</span><span class="log-msg"><span class="log-k">${esc(k)}: </span><span class="${vCls.trim()}">${esc(kv[2])}</span></span></div>`;
  }
  return `<div class="log-ln ${cls}"><span class="log-ts">${esc(ts)}</span><span class="log-msg">${esc(trim)}</span></div>`;
}

function handleJobResp(r){
  if(!r.ok) return alert(r.error||'Gagal menjalankan aksi');
  hadRunningJob = true;
  toggleConsole(true);
  refreshJobs(r.job_id);
}
async function refreshJobs(selectId){
  try{
    const r = await fetch('/api/jobs');
    const j = await r.json();
    jobsCache = j.jobs || [];
    const sel = document.getElementById('jobSelect');
    const cur = selectId || sel.value || (jobsCache[0] && jobsCache[0].id) || '';
    sel.innerHTML = jobsCache.map(x=>{
      const st = statusIndo(x.status).txt;
      return `<option value="${esc(x.id)}">${esc(x.started)} - ${esc(x.title)} (${st})</option>`;
    }).join('');
    if(cur && jobsCache.some(x=>x.id===cur)) sel.value = cur;
    else if(jobsCache[0]) sel.value = jobsCache[0].id;
    renderActiveJob(Boolean(selectId));
    const anyRun = jobsCache.some(x=>x.status==='running');
    const topSt = jobsCache[0] ? jobsCache[0].status : '';
    const hdrInfo = anyRun ? statusIndo('running') : statusIndo(topSt);
    const hDot = document.getElementById('hdrJobDot');
    if(hDot){
      hDot.style.background = hdrInfo.clr;
      hDot.classList.toggle('pulse', anyRun);
    }
    if(hadRunningJob && !anyRun){
      hadRunningJob = false;
      setTimeout(refreshFleet, 700);
    } else if(anyRun){
      hadRunningJob = true;
    }
  } catch(e){}
}
function renderActiveJob(forceScroll){
  const sel = document.getElementById('jobSelect');
  const id = sel ? sel.value : '';
  const j = jobsCache.find(x=>x.id===id) || jobsCache[0] || null;
  const box = document.getElementById('jobLog');
  const card = document.getElementById('jobCard');
  const chips = document.getElementById('jobChips');
  const selWrap = document.getElementById('jobSelWrap');
  const prog = document.getElementById('jobProg');
  const dot = document.getElementById('jobDot');
  const stEl = document.getElementById('jobState');
  const foot = document.getElementById('jobFoot');
  const cBtn = document.getElementById('cancelJobBtn');

  if(!j){
    if(cBtn){ cBtn.style.display = 'none'; cBtn.disabled = false; cBtn.textContent = 'Batal'; }
    card.style.display = 'none';
    chips.style.display = 'none';
    selWrap.style.display = 'none';
    prog.className = 'drawer-prog';
    dot.style.background = 'var(--mut)';
    dot.classList.remove('pulse');
    stEl.textContent = 'SIAP';
    stEl.className = 'tag-xs';
    foot.textContent = 'Live stream aktif - siap menerima perintah';
    box.innerHTML = `<div class="log-empty">
      <div class="log-empty-ic"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/></svg></div>
      <h4>Live Console Siap</h4>
      <p>Semua progres perintah VM akan tampil real-time dan berwarna di sini.</p>
      <div class="log-tips">
        <div>&bull; Klik <strong>... &rarr; Status Detail</strong> untuk melihat laporan penuh tunnel &amp; PeerJS VM.</div>
        <div>&bull; Klik <strong>Proxy</strong>, <strong>WD</strong>, atau <strong>Upgrade v5.6</strong> untuk memantau tiap langkah secara live.</div>
        <div>&bull; Klik <strong>Copy</strong> di atas untuk menyalin log bila butuh dibagikan.</div>
      </div>
    </div>`;
    return;
  }

  const info = statusIndo(j.status);
  if(cBtn){
    if(j.status === 'running'){
      cBtn.style.display = 'inline-flex';
      if(cBtn.dataset.jid !== j.id){ cBtn.disabled = false; cBtn.textContent = 'Batal'; cBtn.dataset.jid = j.id; }
    } else {
      cBtn.style.display = 'none';
      cBtn.disabled = false;
      cBtn.textContent = 'Batal';
      cBtn.dataset.jid = '';
    }
  }
  prog.className = 'drawer-prog ' + j.status;
  dot.style.background = info.clr;
  dot.classList.toggle('pulse', j.status === 'running');
  stEl.textContent = info.txt;
  stEl.className = 'tag-xs' + (info.cls ? ' ' + info.cls : '');

  card.style.display = 'flex';
  document.getElementById('jobTitle').textContent = j.title;
  document.getElementById('jobTitle').title = j.title;
  const elapsed = j.finished_ts && j.started_ts
    ? (j.finished_ts - j.started_ts)
    : (j.started_ts ? (Date.now()/1000 - j.started_ts) : 0);
  const cnt = (j.logs && j.logs.length) || 0;
  document.getElementById('jobMeta').textContent = `Mulai ${j.started}` + (j.finished ? ` - Selesai ${j.finished}` : ' - Berjalan...');
  document.getElementById('jobDur').textContent = fmtDur(elapsed);

  if(jobsCache.length > 1){
    chips.style.display = 'flex';
    chips.innerHTML = jobsCache.slice(0, 3).map(x=>{
      const ci = statusIndo(x.status);
      const act = x.id === j.id ? 'active' : '';
      const shortT = x.title.length > 26 ? x.title.slice(0, 24) + '..' : x.title;
      return `<button class="job-chip ${act}" onclick="selectJobById('${esc(x.id)}')" title="${esc(x.started + ' - ' + x.title)}"><span class="cd" style="background:${ci.clr}"></span><span>${esc(shortT)}</span></button>`;
    }).join('');
    selWrap.style.display = jobsCache.length > 3 ? 'block' : 'none';
  } else {
    chips.style.display = 'none';
    selWrap.style.display = 'none';
  }

  const atBottom = forceScroll || (box.scrollHeight - box.scrollTop - box.clientHeight < 48);
  const rowsHtml = (j.logs && j.logs.length)
    ? j.logs.map(renderLogLineHtml).filter(Boolean).join('')
    : '<div class="log-ln step"><span class="log-ts">...</span><span class="log-msg">Menghubungkan ke VM &amp; menunggu output...</span></div>';
  box.innerHTML = rowsHtml;
  if(atBottom) box.scrollTop = box.scrollHeight;
  foot.textContent = (j.status === 'running' ? 'Streaming live' : info.txt) + ` - ${cnt} baris`;
}

function setupAutoRef(){
  if(refTimer) clearInterval(refTimer);
  const ms = parseInt(document.getElementById('autoRef').value,10)||0;
  if(ms>0) refTimer = setInterval(refreshFleet, ms);
}
document.getElementById('autoRef').addEventListener('change', setupAutoRef);
setInterval(()=>{ if(jobsCache.some(x=>x.status==='running')) refreshJobs(); }, 1500);
setInterval(()=>{
  const id = document.getElementById('jobSelect')?.value;
  const j = jobsCache.find(x=>x.id===id);
  if(j && j.status === 'running' && j.started_ts){
    const dEl = document.getElementById('jobDur');
    if(dEl) dEl.textContent = fmtDur(Date.now()/1000 - j.started_ts);
  }
}, 1000);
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
                if "wd_return_ram_mb" in body:
                    wrm = int(body.get("wd_return_ram_mb") or 768)
                    STATE["wd_return_ram_mb"] = wrm if (512 <= wrm <= 8192) else 768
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
            jid = create_job(f"{ACTION_LABELS.get(action, action)} - {target_label(targets)}")
            threading.Thread(target=worker_power, args=(jid, action, targets), daemon=True).start()
            self._send_json(200, {"ok": True, "job_id": jid})
        elif path == "/api/wd":
            mode = str(body.get("mode") or "").strip().lower()
            if mode not in ("enter", "exit"):
                self._send_json(400, {"ok": False, "error": "Mode WD harus 'enter' atau 'exit'."})
                return
            vid = str(body.get("vm_id") or "")
            targets = resolve_allowed_vmx([vid])
            if not targets:
                self._send_json(400, {"ok": False, "error": "VM tidak ditemukan."})
                return
            vmx_p, info = targets[0]
            if info.get("suspended"):
                self._send_json(400, {"ok": False, "error": f"VM '{info['name']}' sedang dijeda (Suspended). Matikan penuh dulu."})
                return
            with LOCK:
                ret_ram = int(STATE.get("wd_return_ram_mb") or 768)
            norm_id = os.path.normcase(os.path.abspath(vmx_p))
            title = f"Mode WD (2GB + Chrome) - {info['name']}" if mode == "enter" else f"Selesai WD ({ret_ram}M NOGUI) - {info['name']}"
            jid = create_job(title)
            threading.Thread(
                target=worker_wd,
                args=(jid, mode, vmx_p, info["name"], norm_id, ret_ram),
                daemon=True,
            ).start()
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
            jid = create_job(f"Linked Clone - {src_info['name']} -> {', '.join(clone_names[:2])}{'...' if len(clone_names)>2 else ''}")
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
            jid = create_job(f"Diet .vmx" + (f" ({ram_mb}M)" if ram_mb else "") + f" - {target_label(targets)}")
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
        elif path == "/api/jobs/cancel":
            jid = str(body.get("job_id") or "").strip()
            if not jid:
                self._send_json(400, {"ok": False, "error": "job_id kosong."})
                return
            ok_c, msg_c = cancel_job(jid)
            if ok_c:
                self._send_json(200, {"ok": True, "job_id": jid})
            else:
                self._send_json(400, {"ok": False, "error": msg_c})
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
            jid = create_job(f"{ACTION_LABELS.get(action, action)} - {target_label(targets)}")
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
