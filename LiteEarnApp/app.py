"""
EarnApp Lite — Lightweight EarnApp Dashboard
Reconstructed from reverse engineering earnapp-setup-1.761.692.exe
~5MB vs 180MB original
"""

import tkinter as tk
from tkinter import ttk, messagebox, simpledialog
import ttkbootstrap as ttkb
from ttkbootstrap.constants import *
import threading
import json
import os
import time
from datetime import datetime

from api import EarnAppAPI

CONFIG_FILE = os.path.join(os.path.expanduser("~"), ".liteearnapp_config.json")
VERSION     = "1.0.0"
APP_COLOR   = "#00c775"   # EarnApp green


class LiteEarnApp(ttkb.Window):
    def __init__(self):
        super().__init__(
            title="EarnApp Lite",
            themename="darkly",
            size=(880, 620),
            minsize=(720, 500),
            resizable=(True, True),
        )
        self.api        = EarnAppAPI()
        self.user_data  = {}
        self.money_data = {}
        self.devices    = []
        self._refresh_job = None

        self._setup_style()
        self._build_ui()
        self._load_config()

        # Auto-login if token saved
        saved = self._get_saved_token()
        if saved:
            self._do_login(saved, silent=True)

    # ─── Style ───────────────────────────────────────────────────────────────

    def _setup_style(self):
        style = ttk.Style()
        style.configure("Green.TButton",
                        background=APP_COLOR, foreground="white",
                        font=("Segoe UI", 10, "bold"))
        style.configure("Card.TFrame", relief="flat")

    # ─── UI Build ────────────────────────────────────────────────────────────

    def _build_ui(self):
        # ── Topbar ──
        topbar = ttkb.Frame(self, bootstyle="dark", padding=(12, 8))
        topbar.pack(fill=X, side=TOP)

        ttkb.Label(topbar, text="⚡ EarnApp Lite",
                   font=("Segoe UI", 14, "bold"),
                   foreground=APP_COLOR).pack(side=LEFT)

        self.lbl_status = ttkb.Label(topbar, text="● Not connected",
                                     font=("Segoe UI", 9),
                                     foreground="#888888")
        self.lbl_status.pack(side=LEFT, padx=16)

        ttkb.Button(topbar, text="⟳ Refresh",
                    bootstyle="outline-success",
                    command=self._refresh_all).pack(side=RIGHT, padx=4)

        ttkb.Button(topbar, text="⚙ Settings",
                    bootstyle="outline-secondary",
                    command=self._open_settings).pack(side=RIGHT, padx=4)

        ttkb.Button(topbar, text="Logout",
                    bootstyle="outline-danger",
                    command=self._logout).pack(side=RIGHT, padx=4)

        # ── Notebook ──
        self.nb = ttkb.Notebook(self, bootstyle="dark")
        self.nb.pack(fill=BOTH, expand=True, padx=8, pady=6)

        self._build_tab_overview()
        self._build_tab_devices()
        self._build_tab_transactions()
        self._build_tab_link_device()

        # ── Status bar ──
        self.statusbar = ttkb.Label(self, text="Ready",
                                    font=("Segoe UI", 8),
                                    foreground="#666")
        self.statusbar.pack(side=BOTTOM, fill=X, padx=8, pady=2)

    # ─── Tab: Overview ───────────────────────────────────────────────────────

    def _build_tab_overview(self):
        frame = ttkb.Frame(self.nb)
        self.nb.add(frame, text="  💰 Overview  ")

        # Login panel (shown when not logged in)
        self.login_frame = ttkb.LabelFrame(frame, text="Login",
                                           bootstyle="success", padding=20)
        self.login_frame.place(relx=0.5, rely=0.4, anchor="center")

        ttkb.Label(self.login_frame,
                   text="Paste your oauth-refresh-token from:\nearnapp.com/dashboard → DevTools → Cookies",
                   justify="center", font=("Segoe UI", 9)).pack(pady=(0, 10))

        self.entry_token = ttkb.Entry(self.login_frame, width=52,
                                      show="*", font=("Consolas", 9))
        self.entry_token.pack(pady=4)

        ttkb.Checkbutton(self.login_frame, text="Show token",
                         command=self._toggle_token_visibility).pack()

        ttkb.Button(self.login_frame, text="  Login  ",
                    bootstyle="success",
                    command=self._on_login_click).pack(pady=10)

        ttkb.Label(self.login_frame,
                   text="Token stays on your machine only.",
                   foreground="#888", font=("Segoe UI", 8)).pack()

        # Stats panel (shown when logged in)
        self.stats_frame = ttkb.Frame(frame, padding=16)

        # Row 1: balance cards
        cards_row = ttkb.Frame(self.stats_frame)
        cards_row.pack(fill=X, pady=(0, 12))

        self.card_balance   = self._make_card(cards_row, "Balance",        "$0.0000", "success")
        self.card_total     = self._make_card(cards_row, "Total Earned",   "$0.0000", "info")
        self.card_referral  = self._make_card(cards_row, "Referral Bonus", "$0.0000", "warning")
        self.card_devices   = self._make_card(cards_row, "Devices",        "0",       "secondary")

        for card in (self.card_balance, self.card_total, self.card_referral, self.card_devices):
            card.pack(side=LEFT, padx=6, fill=X, expand=True)

        # Row 2: user info + redeem
        bottom = ttkb.Frame(self.stats_frame)
        bottom.pack(fill=BOTH, expand=True, pady=4)

        # User info
        user_lf = ttkb.LabelFrame(bottom, text="Account", bootstyle="secondary", padding=12)
        user_lf.pack(side=LEFT, fill=BOTH, expand=True, padx=(0, 6))

        self.lbl_name    = ttkb.Label(user_lf, text="—", font=("Segoe UI", 11, "bold"))
        self.lbl_name.pack(anchor=W)
        self.lbl_email   = ttkb.Label(user_lf, text="—", foreground="#aaa", font=("Segoe UI", 9))
        self.lbl_email.pack(anchor=W)
        self.lbl_mult    = ttkb.Label(user_lf, text="Multiplier: —", foreground=APP_COLOR, font=("Segoe UI", 9))
        self.lbl_mult.pack(anchor=W, pady=(6, 0))
        self.lbl_redeem  = ttkb.Label(user_lf, text="Payout: —", foreground="#aaa", font=("Segoe UI", 9))
        self.lbl_redeem.pack(anchor=W)
        self.lbl_lastup  = ttkb.Label(user_lf, text="", foreground="#555", font=("Segoe UI", 8))
        self.lbl_lastup.pack(anchor=W, pady=(8, 0))

        # Redeem
        redeem_lf = ttkb.LabelFrame(bottom, text="Cash Out", bootstyle="success", padding=12)
        redeem_lf.pack(side=LEFT, fill=BOTH, expand=True, padx=(6, 0))

        ttkb.Label(redeem_lf, text="PayPal Email:", font=("Segoe UI", 9)).pack(anchor=W)
        self.entry_paypal = ttkb.Entry(redeem_lf, width=28, font=("Segoe UI", 9))
        self.entry_paypal.pack(fill=X, pady=4)

        ttkb.Button(redeem_lf, text="💸 Redeem Balance",
                    bootstyle="success",
                    command=self._on_redeem).pack(fill=X, pady=4)

        ttkb.Button(redeem_lf, text="✏ Update Payout Email",
                    bootstyle="outline-success",
                    command=self._on_update_redeem).pack(fill=X)

    def _make_card(self, parent, title, value, style):
        frame = ttkb.Frame(parent, bootstyle=f"{style}", padding=12)
        ttkb.Label(frame, text=title, font=("Segoe UI", 8), foreground="#aaa").pack(anchor=W)
        lbl = ttkb.Label(frame, text=value, font=("Segoe UI", 16, "bold"))
        lbl.pack(anchor=W)
        frame._value_label = lbl
        return frame

    # ─── Tab: Devices ────────────────────────────────────────────────────────

    def _build_tab_devices(self):
        frame = ttkb.Frame(self.nb)
        self.nb.add(frame, text="  🖥 Devices  ")

        toolbar = ttkb.Frame(frame, padding=(6, 4))
        toolbar.pack(fill=X)

        ttkb.Button(toolbar, text="⟳ Refresh Devices",
                    bootstyle="outline-success",
                    command=self._refresh_devices).pack(side=LEFT, padx=2)
        ttkb.Button(toolbar, text="🗑 Delete Selected",
                    bootstyle="outline-danger",
                    command=self._delete_selected_device).pack(side=LEFT, padx=2)
        ttkb.Button(toolbar, text="✏ Rename",
                    bootstyle="outline-info",
                    command=self._rename_device).pack(side=LEFT, padx=2)
        ttkb.Button(toolbar, text="👁 Hide/Show",
                    bootstyle="outline-secondary",
                    command=self._toggle_hide_device).pack(side=LEFT, padx=2)

        cols = ("Name", "UUID", "Type", "Status", "BW Used", "Total BW", "Rate", "Earned", "Total Earned", "Country")
        self.tree_devices = ttkb.Treeview(frame, columns=cols, show="headings",
                                          bootstyle="dark", height=18)
        widths = (140, 200, 60, 70, 90, 90, 60, 80, 90, 70)
        for col, w in zip(cols, widths):
            self.tree_devices.heading(col, text=col)
            self.tree_devices.column(col, width=w, minwidth=50)

        sb_y = ttkb.Scrollbar(frame, orient=VERTICAL, command=self.tree_devices.yview)
        sb_x = ttkb.Scrollbar(frame, orient=HORIZONTAL, command=self.tree_devices.xview)
        self.tree_devices.configure(yscrollcommand=sb_y.set, xscrollcommand=sb_x.set)

        sb_y.pack(side=RIGHT, fill=Y)
        self.tree_devices.pack(fill=BOTH, expand=True, padx=6, pady=4)
        sb_x.pack(side=BOTTOM, fill=X, padx=6)

    # ─── Tab: Transactions ───────────────────────────────────────────────────

    def _build_tab_transactions(self):
        frame = ttkb.Frame(self.nb)
        self.nb.add(frame, text="  📋 Transactions  ")

        toolbar = ttkb.Frame(frame, padding=(6, 4))
        toolbar.pack(fill=X)
        ttkb.Button(toolbar, text="⟳ Refresh",
                    bootstyle="outline-success",
                    command=self._refresh_transactions).pack(side=LEFT)

        cols = ("ID", "Status", "Method", "Amount", "Redeem Date", "Payment Date")
        self.tree_tx = ttkb.Treeview(frame, columns=cols, show="headings",
                                     bootstyle="dark", height=20)
        widths = (220, 80, 100, 80, 150, 150)
        for col, w in zip(cols, widths):
            self.tree_tx.heading(col, text=col)
            self.tree_tx.column(col, width=w, minwidth=50)

        sb = ttkb.Scrollbar(frame, orient=VERTICAL, command=self.tree_tx.yview)
        sb.pack(side=RIGHT, fill=Y)
        self.tree_tx.pack(fill=BOTH, expand=True, padx=6, pady=4)

    # ─── Tab: Link Device ────────────────────────────────────────────────────

    def _build_tab_link_device(self):
        frame = ttkb.Frame(self.nb)
        self.nb.add(frame, text="  🔗 Link Device  ")

        inner = ttkb.Frame(frame)
        inner.place(relx=0.5, rely=0.4, anchor="center")

        ttkb.Label(inner, text="Link a New Device",
                   font=("Segoe UI", 13, "bold")).pack(pady=(0, 16))

        ttkb.Label(inner, text="Device UUID  (format: sdk-node-XXXX...)",
                   font=("Segoe UI", 9)).pack(anchor=W)
        self.entry_uuid = ttkb.Entry(inner, width=48, font=("Consolas", 9))
        self.entry_uuid.pack(fill=X, pady=4)

        ttkb.Button(inner, text="  Link Device  ",
                    bootstyle="success",
                    command=self._on_link_device).pack(pady=10)

        ttkb.Label(inner,
                   text="Run EarnApp node on another machine, copy its UUID,\nthen paste it here to link it to your account.",
                   justify="center", foreground="#888", font=("Segoe UI", 8)).pack()

        # Check IP section
        sep = ttkb.Separator(inner, orient=HORIZONTAL)
        sep.pack(fill=X, pady=16)

        ttkb.Label(inner, text="Check if an IP is usable with EarnApp:",
                   font=("Segoe UI", 9)).pack(anchor=W)
        ip_row = ttkb.Frame(inner)
        ip_row.pack(fill=X)
        self.entry_ip = ttkb.Entry(ip_row, width=24, font=("Consolas", 9))
        self.entry_ip.pack(side=LEFT, padx=(0, 6))
        ttkb.Button(ip_row, text="Check IP",
                    bootstyle="outline-info",
                    command=self._on_check_ip).pack(side=LEFT)
        self.lbl_ip_result = ttkb.Label(inner, text="", font=("Segoe UI", 9))
        self.lbl_ip_result.pack(anchor=W, pady=4)

    # ─── Login Logic ─────────────────────────────────────────────────────────

    def _on_login_click(self):
        token = self.entry_token.get().strip()
        if not token:
            messagebox.showwarning("Token Required", "Paste your oauth-refresh-token.")
            return
        self._do_login(token)

    def _do_login(self, token: str, silent: bool = False):
        self._set_status("Connecting…", "#f0ad4e")
        self._set_statusbar("Authenticating…")

        def _run():
            try:
                self.api.login(token)
                self._save_token(token)
                self.after(0, self._on_login_success)
            except Exception as e:
                err_msg = str(e)
                if not silent:
                    self.after(0, lambda m=err_msg: messagebox.showerror("Login Failed", m))
                self.after(0, lambda: self._set_status("● Login failed", "#e74c3c"))
                self.after(0, lambda: self._set_statusbar("Login failed"))

        threading.Thread(target=_run, daemon=True).start()

    def _on_login_success(self):
        self.login_frame.place_forget()
        self.stats_frame.pack(fill=BOTH, expand=True, padx=8, pady=8)
        self._set_status("● Connected", APP_COLOR)
        self._refresh_all()
        self._start_auto_refresh()

    def _logout(self):
        if not self.authenticated_state():
            return
        if messagebox.askyesno("Logout", "Log out and clear saved token?"):
            self.api.logout()
            self._clear_saved_token()
            self.stats_frame.pack_forget()
            self.login_frame.place(relx=0.5, rely=0.4, anchor="center")
            self._set_status("● Not connected", "#888888")
            if self._refresh_job:
                self.after_cancel(self._refresh_job)

    def authenticated_state(self):
        return self.api.authenticated

    def _toggle_token_visibility(self):
        cur = self.entry_token.cget("show")
        self.entry_token.config(show="" if cur == "*" else "*")

    # ─── Refresh ─────────────────────────────────────────────────────────────

    def _refresh_all(self):
        if not self.api.authenticated:
            return
        self._set_statusbar("Refreshing…")
        threading.Thread(target=self._fetch_all, daemon=True).start()

    def _fetch_all(self):
        try:
            money   = self.api.get_money()
            user    = self.api.get_user_data()
            devices = self.api.get_devices()
            dev_list = devices if isinstance(devices, list) else devices.get("devices", [])
            statuses = {}
            uuids = [d.get("uuid") for d in dev_list if d.get("uuid")]
            if uuids:
                try:
                    statuses = self.api.get_device_statuses(uuids) or {}
                except Exception:
                    statuses = {}
            self.after(0, lambda: self._update_overview(user, money, devices))
            self.after(0, lambda: self._update_devices_tree(devices, statuses))
        except Exception as e:
            err_msg = str(e)
            self.after(0, lambda m=err_msg: self._set_statusbar(f"Refresh error: {m}"))

    def _update_overview(self, user: dict, money: dict, devices):
        balance       = money.get("balance", 0)
        total         = money.get("earnings_total", 0)
        multiplier    = money.get("multiplier", 1)
        bonuses       = money.get("bonuses", 0)
        redeem_det    = money.get("redeem_details", {}) or {}
        payout_email  = redeem_det.get("email", "—")
        payout_method = redeem_det.get("payment_method", "—")

        dev_list = devices if isinstance(devices, list) else devices.get("devices", [])
        n_devices = len(dev_list)

        self.card_balance._value_label.config(text=self.api.fmt_money(balance))
        self.card_total._value_label.config(text=self.api.fmt_money(total))
        self.card_referral._value_label.config(text=self.api.fmt_money(bonuses))
        self.card_devices._value_label.config(text=str(n_devices))

        name  = user.get("name", user.get("first_name", "—"))
        email = user.get("email", "—")
        self.lbl_name.config(text=name)
        self.lbl_email.config(text=email)
        self.lbl_mult.config(text=f"Multiplier: {multiplier}×")
        self.lbl_redeem.config(text=f"Payout: {payout_email} ({payout_method})")
        self.lbl_lastup.config(text=f"Last updated: {datetime.now().strftime('%H:%M:%S')}")

        if payout_email and payout_email != "—":
            self.entry_paypal.delete(0, tk.END)
            self.entry_paypal.insert(0, payout_email)

        self._set_statusbar(f"Balance: {self.api.fmt_money(balance)}  |  Devices: {n_devices}")

    def _update_devices_tree(self, devices, statuses=None):
        for row in self.tree_devices.get_children():
            self.tree_devices.delete(row)

        dev_list = devices if isinstance(devices, list) else devices.get("devices", [])
        self.devices = dev_list
        status_map = statuses.get("statuses", statuses) if isinstance(statuses, dict) else {}

        for d in dev_list:
            uuid      = d.get("uuid", "")
            bw_used   = self.api.fmt_bytes(d.get("bandwidth_usage", 0))
            bw_total  = self.api.fmt_bytes(d.get("total_bandwidth_usage", 0))
            rate      = f"${d.get('rate', 0)}/GB"
            earned    = self.api.fmt_money(d.get("earned", 0))
            earned_t  = self.api.fmt_money(d.get("earned_total", 0))
            dev_type  = d.get("device_type") or "other"
            country   = d.get("country", "—")
            name      = d.get("name") or uuid[:16]
            st_info   = status_map.get(uuid)
            if isinstance(st_info, dict):
                status_txt = "Online" if st_info.get("online") else "Offline"
            elif isinstance(st_info, bool):
                status_txt = "Online" if st_info else "Offline"
            else:
                status_txt = "Hidden" if (d.get("hide_ts") or d.get("hidden")) else "—"

            self.tree_devices.insert("", END, values=(
                name, uuid, dev_type, status_txt,
                bw_used, bw_total, rate, earned, earned_t, country
            ))

    def _refresh_devices(self):
        if not self.api.authenticated:
            return
        def _run():
            try:
                data = self.api.get_devices()
                dev_list = data if isinstance(data, list) else data.get("devices", [])
                uuids = [d.get("uuid") for d in dev_list if d.get("uuid")]
                statuses = {}
                if uuids:
                    try:
                        statuses = self.api.get_device_statuses(uuids) or {}
                    except Exception:
                        statuses = {}
                self.after(0, lambda: self._update_devices_tree(data, statuses))
            except Exception as e:
                err_msg = str(e)
                self.after(0, lambda m=err_msg: messagebox.showerror("Error", m))
        threading.Thread(target=_run, daemon=True).start()

    def _refresh_transactions(self):
        if not self.api.authenticated:
            return
        def _run():
            try:
                data = self.api.get_transactions()
                txs  = data if isinstance(data, list) else data.get("transactions", [])
                self.after(0, lambda: self._update_tx_tree(txs))
            except Exception as e:
                err_msg = str(e)
                self.after(0, lambda m=err_msg: messagebox.showerror("Error", m))
        threading.Thread(target=_run, daemon=True).start()

    def _update_tx_tree(self, txs: list):
        for row in self.tree_tx.get_children():
            self.tree_tx.delete(row)
        for t in txs:
            self.tree_tx.insert("", END, values=(
                t.get("uuid", ""),
                t.get("status", ""),
                t.get("payment_method", ""),
                f"${t.get('amount', 0):.4f}",
                t.get("redeem_date", "")[:10] if t.get("redeem_date") else "—",
                t.get("payment_date", "")[:10] if t.get("payment_date") else "—",
            ))

    # ─── Device Actions ───────────────────────────────────────────────────────

    def _get_selected_uuid(self) -> str | None:
        sel = self.tree_devices.selection()
        if not sel:
            messagebox.showinfo("Select Device", "Select a device first.")
            return None
        return self.tree_devices.item(sel[0])["values"][1]

    def _delete_selected_device(self):
        uuid = self._get_selected_uuid()
        if not uuid:
            return
        if messagebox.askyesno("Delete Device", f"Delete device {uuid}?"):
            def _run():
                try:
                    self.api.delete_device(uuid)
                    self.after(0, self._refresh_devices)
                    self.after(0, lambda: self._set_statusbar(f"Deleted {uuid}"))
                except Exception as e:
                    err_msg = str(e)
                    self.after(0, lambda m=err_msg: messagebox.showerror("Error", m))
            threading.Thread(target=_run, daemon=True).start()

    def _rename_device(self):
        uuid = self._get_selected_uuid()
        if not uuid:
            return
        name = simpledialog.askstring("Rename Device", f"New name for {uuid[:20]}…:")
        if name:
            def _run():
                try:
                    self.api.rename_device(uuid, name)
                    self.after(0, self._refresh_devices)
                except Exception as e:
                    err_msg = str(e)
                    self.after(0, lambda m=err_msg: messagebox.showerror("Error", m))
            threading.Thread(target=_run, daemon=True).start()

    def _toggle_hide_device(self):
        uuid = self._get_selected_uuid()
        if not uuid:
            return
        sel  = self.tree_devices.selection()
        vals = self.tree_devices.item(sel[0])["values"]
        name = vals[0]
        dev_info = next((d for d in self.devices if d.get("uuid") == uuid), {})
        is_hidden = bool(dev_info.get("hide_ts") or dev_info.get("hidden"))
        def _run():
            try:
                if is_hidden:
                    self.api.show_device(uuid)
                    self.after(0, lambda n=name: self._set_statusbar(f"Shown: {n}"))
                else:
                    self.api.hide_device(uuid)
                    self.after(0, lambda n=name: self._set_statusbar(f"Hidden: {n}"))
                self.after(500, self._refresh_devices)
            except Exception as e:
                err_msg = str(e)
                self.after(0, lambda m=err_msg: messagebox.showerror("Error", m))
        threading.Thread(target=_run, daemon=True).start()

    # ─── Redeem ───────────────────────────────────────────────────────────────

    def _on_redeem(self):
        email = self.entry_paypal.get().strip()
        if not email or "@" not in email:
            messagebox.showwarning("Invalid Email", "Enter a valid PayPal email.")
            return
        balance = self.card_balance._value_label.cget("text")
        if not messagebox.askyesno("Confirm Redeem",
                                   f"Redeem {balance} to {email} via PayPal?"):
            return
        def _run():
            try:
                result = self.api.redeem(email)
                ok = result.get("ok", result.get("status", ""))
                self.after(0, lambda: messagebox.showinfo(
                    "Redeem", f"Success! {ok}" if ok else f"Response: {result}"))
                self.after(1000, self._refresh_all)
            except Exception as e:
                err_msg = str(e)
                self.after(0, lambda m=err_msg: messagebox.showerror("Redeem Failed", m))
        threading.Thread(target=_run, daemon=True).start()

    def _on_update_redeem(self):
        email = self.entry_paypal.get().strip()
        if not email or "@" not in email:
            messagebox.showwarning("Invalid Email", "Enter a valid PayPal email.")
            return
        def _run():
            try:
                self.api.set_redeem_details(email)
                self.after(0, lambda: self._set_statusbar(f"Payout email updated to {email}"))
            except Exception as e:
                err_msg = str(e)
                self.after(0, lambda m=err_msg: messagebox.showerror("Error", m))
        threading.Thread(target=_run, daemon=True).start()

    # ─── Link Device ─────────────────────────────────────────────────────────

    def _on_link_device(self):
        uuid = self.entry_uuid.get().strip()
        if not uuid.startswith("sdk-node-"):
            messagebox.showwarning("Invalid UUID",
                                   "UUID must start with 'sdk-node-'")
            return
        def _run():
            try:
                result = self.api.link_device(uuid)
                self.after(0, lambda: messagebox.showinfo("Linked!", f"Device linked:\n{result}"))
                self.after(500, self._refresh_devices)
            except Exception as e:
                err_msg = str(e)
                self.after(0, lambda m=err_msg: messagebox.showerror("Link Failed", m))
        threading.Thread(target=_run, daemon=True).start()

    def _on_check_ip(self):
        ip = self.entry_ip.get().strip()
        if not ip:
            return
        def _run():
            try:
                result = self.api.check_ip(ip)
                blocked = result.get("ip_blocked", None)
                if blocked is False:
                    self.after(0, lambda: self.lbl_ip_result.config(
                        text=f"✅ {ip} is usable with EarnApp", foreground="#2ecc71"))
                elif blocked is True:
                    self.after(0, lambda: self.lbl_ip_result.config(
                        text=f"❌ {ip} is BLOCKED on EarnApp", foreground="#e74c3c"))
                else:
                    self.after(0, lambda: self.lbl_ip_result.config(
                        text=f"⚠ Unknown: {result}", foreground="#f0ad4e"))
            except Exception as e:
                err_msg = str(e)
                self.after(0, lambda m=err_msg: self.lbl_ip_result.config(
                    text=f"Error: {m}", foreground="#e74c3c"))
        threading.Thread(target=_run, daemon=True).start()

    # ─── Settings ────────────────────────────────────────────────────────────

    def _open_settings(self):
        win = ttkb.Toplevel(self)
        win.title("Settings")
        win.geometry("360x260")
        win.resizable(False, False)

        ttkb.Label(win, text="Settings", font=("Segoe UI", 12, "bold")).pack(pady=12)

        ttkb.Label(win, text="Auto-refresh interval (seconds):",
                   font=("Segoe UI", 9)).pack(anchor=W, padx=20)
        interval_var = tk.StringVar(value=str(self.config.get("refresh_interval", 60)))
        entry = ttkb.Entry(win, textvariable=interval_var, width=8)
        entry.pack(anchor=W, padx=20, pady=4)

        ttkb.Label(win, text="Theme:", font=("Segoe UI", 9)).pack(anchor=W, padx=20, pady=(10, 0))
        theme_var = tk.StringVar(value=self.config.get("theme", "darkly"))
        combo = ttkb.Combobox(win, textvariable=theme_var,
                              values=["darkly", "cyborg", "vapor", "solar", "superhero",
                                      "flatly", "litera", "minty"],
                              width=18, state="readonly")
        combo.pack(anchor=W, padx=20, pady=4)

        def save():
            try:
                self.config["refresh_interval"] = int(interval_var.get())
                self.config["theme"]             = theme_var.get()
                self._save_config()
                win.destroy()
                messagebox.showinfo("Settings", "Saved. Restart app to apply theme change.")
            except ValueError:
                messagebox.showerror("Error", "Interval must be a number.")
        ttkb.Button(win, text="Save", bootstyle="success", command=save).pack(pady=14)

    # ─── Auto-refresh ────────────────────────────────────────────────────────

    def _start_auto_refresh(self):
        interval = self.config.get("refresh_interval", 60) * 1000
        self._refresh_job = self.after(interval, self._auto_refresh_tick)

    def _auto_refresh_tick(self):
        self._refresh_all()
        self._start_auto_refresh()

    # ─── Status helpers ──────────────────────────────────────────────────────

    def _set_status(self, text: str, color: str):
        self.lbl_status.config(text=text, foreground=color)

    def _set_statusbar(self, text: str):
        self.statusbar.config(text=text)

    # ─── Config ──────────────────────────────────────────────────────────────

    def _load_config(self):
        try:
            with open(CONFIG_FILE, "r") as f:
                self.config = json.load(f)
        except Exception:
            self.config = {"refresh_interval": 60, "theme": "darkly"}

    def _save_config(self):
        try:
            with open(CONFIG_FILE, "w") as f:
                json.dump(self.config, f, indent=2)
        except Exception:
            pass

    def _get_saved_token(self) -> str | None:
        return self.config.get("token")

    def _save_token(self, token: str):
        self.config["token"] = token
        self._save_config()

    def _clear_saved_token(self):
        self.config.pop("token", None)
        self._save_config()


if __name__ == "__main__":
    app = LiteEarnApp()
    app.mainloop()
