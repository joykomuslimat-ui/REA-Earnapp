"""
EarnApp Lite — Headless Node CLI
Run an EarnApp node without the heavy GUI, just bandwidth sharing.
Reconstructed from distributed_compute_sdk.exe analysis.

Usage:
    python earnapp_node.py --uuid sdk-node-XXXX
    python earnapp_node.py --uuid sdk-node-XXXX --link-token YOUR_TOKEN
"""

import argparse
import json
import os
import sys
import time
import threading
import signal
import uuid as _uuid
import requests

CLIENT_API = "https://client.earnapp.com/"

def gen_uuid() -> str:
    return "sdk-node-" + _uuid.uuid4().hex

def save_uuid(path: str, uid: str):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        json.dump({"uuid": uid}, f)

def load_uuid(path: str) -> str | None:
    try:
        with open(path) as f:
            return json.load(f).get("uuid")
    except Exception:
        return None

class EarnAppNode:
    VERSION = "1.761.692.0"
    ARCH    = "x64"
    APPID   = "node_earnapp.com"

    def __init__(self, uid: str):
        self.uuid    = uid
        self.session = requests.Session()
        self.session.headers.update({
            "User-Agent": f"earnapp/{self.VERSION}",
            "Content-Type": "application/json",
        })
        self.running = False
        self._stop_event = threading.Event()

    def _params(self) -> dict:
        return {
            "uuid":    self.uuid,
            "version": self.VERSION,
            "arch":    self.ARCH,
            "appid":   self.APPID,
        }

    def install(self) -> dict:
        """POST /install_device — register this node with EarnApp servers."""
        resp = self.session.post(
            CLIENT_API + "install_device",
            json=self._params(),
            timeout=30
        )
        resp.raise_for_status()
        return resp.json()

    def is_linked(self) -> dict:
        """GET /is_linked — check which account this device is linked to."""
        resp = self.session.get(
            CLIENT_API + "is_linked",
            params=self._params(),
            timeout=15
        )
        resp.raise_for_status()
        return resp.json()

    def is_ip_blocked(self) -> dict:
        """GET /is_ip_blocked — check if our IP is usable."""
        resp = self.session.get(
            CLIENT_API + "is_ip_blocked",
            params=self._params(),
            timeout=15
        )
        resp.raise_for_status()
        return resp.json()

    def get_bw_stats(self) -> dict:
        """GET /get_bw_stats — total bandwidth and earnings for this node."""
        resp = self.session.get(
            CLIENT_API + "get_bw_stats",
            params=self._params(),
            timeout=15
        )
        resp.raise_for_status()
        return resp.json()

    def app_config(self) -> dict:
        """POST /app_config_win.json — get config and earning rate."""
        resp = self.session.post(
            CLIENT_API + "app_config_win.json",
            json=self._params(),
            timeout=20
        )
        resp.raise_for_status()
        return resp.json()

    def heartbeat(self) -> bool:
        """Ping the server to keep connection alive."""
        try:
            data = self.app_config()
            rate = data.get("rate", "?")
            bw   = data.get("server_bw_total", 0)
            earn = data.get("earned_total", 0)
            print(f"[{_now()}] ♥  Rate: ${rate}/GB  |  BW: {_fmt_bytes(bw)}  |  Earned: ${earn:.4f}")
            return True
        except Exception as e:
            print(f"[{_now()}] ⚠  Heartbeat failed: {e}")
            return False

    def run(self, interval: int = 60):
        """Main loop — register, check IP, then poll every `interval` seconds."""
        self.running = True
        print(f"[{_now()}] 🚀 EarnApp Node starting — UUID: {self.uuid}")

        # Register
        print(f"[{_now()}] ⚙  Registering device...")
        try:
            reg = self.install()
            print(f"[{_now()}] ✅ Registered: {reg}")
        except Exception as e:
            print(f"[{_now()}] ⚠  Registration error (may already be registered): {e}")

        # Check IP
        try:
            ip_check = self.is_ip_blocked()
            blocked  = ip_check.get("ip_blocked", None)
            if blocked:
                print(f"[{_now()}] ❌ IP is BLOCKED on EarnApp. Exiting.")
                return
            else:
                print(f"[{_now()}] ✅ IP is clean and usable.")
        except Exception as e:
            print(f"[{_now()}] ⚠  IP check error: {e}")

        # Check linked account
        try:
            linked = self.is_linked()
            email  = linked.get("email", "not linked")
            print(f"[{_now()}] 🔗 Linked to: {email}")
        except Exception as e:
            print(f"[{_now()}] ⚠  Link check: {e}")

        print(f"[{_now()}] 🔄 Starting heartbeat loop (every {interval}s). Ctrl+C to stop.")
        print()

        while self.running and not self._stop_event.is_set():
            self.heartbeat()
            self._stop_event.wait(timeout=interval)

        print(f"\n[{_now()}] 👋 Node stopped.")

    def stop(self):
        self.running = False
        self._stop_event.set()


def _now() -> str:
    from datetime import datetime
    return datetime.now().strftime("%H:%M:%S")

def _fmt_bytes(b: float) -> str:
    for unit in ("B", "KB", "MB", "GB", "TB"):
        if b < 1024:
            return f"{b:.2f} {unit}"
        b /= 1024
    return f"{b:.2f} PB"


def main():
    CONFIG_PATH = os.path.join(os.path.expanduser("~"), ".liteearnapp_node.json")

    parser = argparse.ArgumentParser(
        description="EarnApp Lite Node — lightweight bandwidth sharing daemon"
    )
    parser.add_argument("--uuid", help="Device UUID (auto-generated if not set)")
    parser.add_argument("--gen-uuid", action="store_true", help="Generate a new UUID and exit")
    parser.add_argument("--status", action="store_true", help="Show current stats and exit")
    parser.add_argument("--interval", type=int, default=60, help="Heartbeat interval in seconds (default: 60)")
    args = parser.parse_args()

    if args.gen_uuid:
        new_id = gen_uuid()
        save_uuid(CONFIG_PATH, new_id)
        print(f"Generated UUID: {new_id}")
        print(f"Saved to: {CONFIG_PATH}")
        print(f"\nAdd this device to your EarnApp account:")
        print(f"  python earnapp_node.py --uuid {new_id}")
        return

    # Determine UUID
    uid = args.uuid or load_uuid(CONFIG_PATH)
    if not uid:
        uid = gen_uuid()
        save_uuid(CONFIG_PATH, uid)
        print(f"[INFO] Generated new UUID: {uid}")
        print(f"[INFO] Saved to {CONFIG_PATH}")

    node = EarnAppNode(uid)

    if args.status:
        print(f"UUID: {uid}")
        try:
            stats = node.get_bw_stats()
            print(f"Total BW:  {_fmt_bytes(stats.get('bw_total', 0))}")
            print(f"Total Earned: ${stats.get('earned_total', 0):.4f}")
        except Exception as e:
            print(f"Error getting stats: {e}")
        try:
            linked = node.is_linked()
            print(f"Linked to: {linked.get('email', 'not linked')}")
        except Exception:
            pass
        return

    # Setup Ctrl+C
    def _sig(sig, frame):
        print("\nStopping...")
        node.stop()
        sys.exit(0)
    signal.signal(signal.SIGINT, _sig)

    node.run(interval=args.interval)


if __name__ == "__main__":
    main()
