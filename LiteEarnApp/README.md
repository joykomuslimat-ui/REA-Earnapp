# EarnApp Lite

Lightweight EarnApp dashboard — reconstructed from reverse engineering `earnapp-setup-1.761.692.exe`.

**~5 MB** vs original **~180 MB**.

## Features

- ✅ Dashboard: balance, total earned, referral bonus, device count
- ✅ Devices list: bandwidth, earnings, rate, country, type per device
- ✅ Transactions history
- ✅ Link/delete/rename/hide devices
- ✅ Redeem balance to PayPal
- ✅ Check IP blocked status
- ✅ Auto-refresh (configurable interval)
- ✅ Token saved locally (never sent anywhere except EarnApp)
- ✅ Dark mode

## Setup

```bash
pip install -r requirements.txt
python app.py
```

## Build standalone .exe

```bash
python build.py
# Output: dist/LiteEarnApp.exe (~25MB standalone)
```

## How to get your token

1. Open `https://earnapp.com/dashboard` in Chrome
2. Press F12 → Application → Cookies → earnapp.com
3. Copy value of `oauth-refresh-token`
4. Paste it in EarnApp Lite login screen

## Technical

Reverse engineered using:
- **REA** (Reverse Engineer Anything) CLI v7.0.0 — `inspect-artifact`, `inspect-pe-imports`, `inspect-managed-members`
- **Ghidra 12.2** — deep native decompilation of `distributed_compute_sdk.exe`  
- **Sysinternals strings64** — binary string extraction
- Cross-reference: `fazalfarhan01/EarnApp-API`, `Woodie-07/EarnApp.py`

## API Endpoints Used

| Endpoint | Method | Purpose |
|---|---|---|
| `/dashboard/api/user_data` | GET | User info |
| `/dashboard/api/money` | GET | Balance & earnings |
| `/dashboard/api/devices` | GET | Device list |
| `/dashboard/api/device_statuses` | POST | Online status |
| `/dashboard/api/transactions` | GET | Payout history |
| `/dashboard/api/link_device` | POST | Add device |
| `/dashboard/api/device/<uuid>` | DELETE | Remove device |
| `/dashboard/api/redeem` | POST | Cash out |
| `/dashboard/api/check_ip/<ip>` | GET | IP check |

> **Disclaimer**: For personal/educational use only. EarnApp and BrightData are trademarks of their respective owners.
