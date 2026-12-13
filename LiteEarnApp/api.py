"""
EarnApp Lite - API Layer
Reverse engineered from earnapp-setup-1.761.692.exe
Endpoints discovered via REA + binary analysis
"""

import requests
import json
import threading
from http.cookies import SimpleCookie

DASHBOARD_API = "https://earnapp.com/dashboard/api/"
CLIENT_API    = "https://client.earnapp.com/"
APP_ID        = "earnapp"


class EarnAppAPI:
    def __init__(self):
        self.session = requests.Session()
        self.session.headers.update({
            "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
            "Accept": "application/json, text/plain, */*",
            "Accept-Language": "en-US,en;q=0.9",
            "Origin": "https://earnapp.com",
            "Referer": "https://earnapp.com/dashboard",
        })
        self.xsrf_token = None
        self.authenticated = False
        self.token = None
        self._lock = threading.Lock()

    # ─── Auth ────────────────────────────────────────────────────────────────

    def _rotate_xsrf(self) -> str:
        """Fetch a fresh XSRF token from EarnApp."""
        resp = self.session.get(
            f"{DASHBOARD_API}sec/rotate_xsrf",
            params={"appid": APP_ID},
            timeout=10
        )
        resp.raise_for_status()
        cookie = SimpleCookie()
        raw = resp.headers.get("Set-Cookie", "")
        cookie.load(raw)
        token = cookie.get("xsrf-token")
        if token:
            return token.value
        # fallback: check response cookies
        return resp.cookies.get("xsrf-token", "")

    def login(self, oauth_refresh_token: str) -> dict:
        """
        Authenticate with EarnApp using the oauth-refresh-token.
        Token is found at earnapp.com/dashboard → DevTools → Application → Cookies.
        """
        with self._lock:
            self.xsrf_token = self._rotate_xsrf()
            self.session.cookies.set("xsrf-token", self.xsrf_token, domain="earnapp.com")
            self.session.cookies.set("auth-method", "google", domain="earnapp.com")
            self.session.cookies.set("oauth-refresh-token", oauth_refresh_token, domain="earnapp.com")
            self.session.headers["xsrf-token"] = self.xsrf_token

            resp = self._get("user_data")
            self.authenticated = True
            self.token = oauth_refresh_token
            return resp

    def logout(self):
        self.session.cookies.clear()
        self.session.headers.pop("xsrf-token", None)
        self.authenticated = False
        self.token = None
        self.xsrf_token = None

    # ─── Internal request helpers ────────────────────────────────────────────

    def _get(self, endpoint: str, **kwargs) -> dict:
        url = DASHBOARD_API + endpoint
        resp = self.session.get(url, params={"appid": APP_ID}, timeout=15, **kwargs)
        resp.raise_for_status()
        return resp.json()

    def _post(self, endpoint: str, data: dict = None, **kwargs) -> dict:
        url = DASHBOARD_API + endpoint
        resp = self.session.post(url, json=data, params={"appid": APP_ID}, timeout=15, **kwargs)
        resp.raise_for_status()
        return resp.json()

    def _put(self, endpoint: str, data: dict = None, **kwargs) -> dict:
        url = DASHBOARD_API + endpoint
        resp = self.session.put(url, json=data, params={"appid": APP_ID}, timeout=15, **kwargs)
        resp.raise_for_status()
        return resp.json()

    def _delete(self, endpoint: str, **kwargs) -> dict:
        url = DASHBOARD_API + endpoint
        resp = self.session.delete(url, params={"appid": APP_ID}, timeout=15, **kwargs)
        resp.raise_for_status()
        return resp.json()

    # ─── Dashboard API ───────────────────────────────────────────────────────

    def get_user_data(self) -> dict:
        """GET /user_data — name, email, onboarding timestamp"""
        return self._get("user_data")

    def get_money(self) -> dict:
        """GET /money — balance, earnings_total, multiplier, redeem_details"""
        return self._get("money")

    def get_devices(self) -> dict:
        """GET /devices — all linked devices with stats"""
        return self._get("devices")

    def get_device_statuses(self, device_list: list) -> dict:
        """POST /device_statuses — online/offline status for a list of devices"""
        payload = {"list": [{"uuid": d, "appid": "node_earnapp.com"} for d in device_list]}
        return self._post("device_statuses", payload)

    def get_transactions(self) -> dict:
        """GET /transactions — past payouts"""
        return self._get("transactions")

    def get_referrals(self) -> dict:
        """GET /referees — referral info and bonuses"""
        return self._get("referees")

    def get_counters(self) -> dict:
        """GET /counters — time until next refresh/withdraw"""
        return self._get("counters")

    def get_downloads(self) -> dict:
        """GET /downloads — latest app versions"""
        return self._get("downloads")

    def get_payment_methods(self) -> dict:
        """GET /payment_methods — available payment methods"""
        return self._get("payment_methods")

    def get_usage(self, step: str = "daily") -> dict:
        """GET /usage — bandwidth usage stats (daily/weekly/monthly)"""
        assert step in ("daily", "weekly", "monthly"), "step must be daily/weekly/monthly"
        return self._get(f"usage?step={step}")

    def link_device(self, uuid: str) -> dict:
        """POST /link_device — add a new device to this account"""
        return self._post("link_device", {"uuid": uuid})

    def delete_device(self, uuid: str) -> dict:
        """DELETE /device/<uuid> — remove a device"""
        return self._delete(f"device/{uuid}")

    def hide_device(self, uuid: str) -> dict:
        """PUT /hide_device — hide device from dashboard"""
        return self._put("hide_device", {"uuid": uuid})

    def show_device(self, uuid: str) -> dict:
        """PUT /show_device — show device on dashboard"""
        return self._put("show_device", {"uuid": uuid})

    def rename_device(self, uuid: str, name: str) -> dict:
        """PUT /edit_device/<uuid> — rename a device"""
        return self._put(f"edit_device/{uuid}", {"name": name})

    def redeem(self, to_email: str, payment_method: str = "paypal.com") -> dict:
        """POST /redeem — cash out balance"""
        return self._post("redeem", {"to": to_email, "payment_method": payment_method})

    def set_redeem_details(self, to_email: str, payment_method: str = "paypal.com") -> dict:
        """POST /redeem_details — update payout settings"""
        return self._post("redeem_details", {"to_email": to_email, "payment_method": payment_method})

    def check_ip(self, ip: str) -> dict:
        """GET /check_ip/<ip> — check if an IP is blocked"""
        return self._get(f"check_ip/{ip}")

    # ─── Client API (device-side) ────────────────────────────────────────────

    def client_app_config(self, uuid: str, version: str, arch: str, appid: str = "node_earnapp.com") -> dict:
        """POST client/app_config_win.json — device bandwidth + earnings config"""
        resp = self.session.post(
            CLIENT_API + "app_config_win.json",
            json={"uuid": uuid, "version": version, "arch": arch, "appid": appid},
            timeout=15
        )
        resp.raise_for_status()
        return resp.json()

    def client_bw_stats(self, uuid: str, version: str, arch: str, appid: str = "node_earnapp.com") -> dict:
        """GET client/get_bw_stats — total bandwidth and total earned for a device"""
        resp = self.session.get(
            CLIENT_API + "get_bw_stats",
            params={"uuid": uuid, "version": version, "arch": arch, "appid": appid},
            timeout=15
        )
        resp.raise_for_status()
        return resp.json()

    def client_is_linked(self, uuid: str, version: str, arch: str, appid: str = "node_earnapp.com") -> dict:
        """GET client/is_linked — which account this device is linked to"""
        resp = self.session.get(
            CLIENT_API + "is_linked",
            params={"uuid": uuid, "version": version, "arch": arch, "appid": appid},
            timeout=15
        )
        resp.raise_for_status()
        return resp.json()

    # ─── Helpers ─────────────────────────────────────────────────────────────

    def fmt_bytes(self, b: float) -> str:
        for unit in ("B", "KB", "MB", "GB", "TB"):
            if b < 1024:
                return f"{b:.2f} {unit}"
            b /= 1024
        return f"{b:.2f} PB"

    def fmt_money(self, amount: float) -> str:
        return f"${amount:.4f}"
