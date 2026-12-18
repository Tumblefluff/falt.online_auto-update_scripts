# FALT.online Auto-Update Scripts

Automated dynamic IP link generator and updater for hosts sharing FALT sites on **[falt.online](https://falt.online)**.

This repository contains two scripts designed to run on your FALT host:
* **`falt_ip_update.py`** — Detects your host's current public IPv4 and/or IPv6 address, encodes your FALT URLs, and writes them to `/usr/local/sbin/list.json`.
* **`falt_online_update.sh`** — Runs `falt_ip_update.py` and pushes the updated JSON payload to the `falt.online` directory API using your personal API key.

---

## Prerequisites

1. A registered owner profile on **[falt.online](https://falt.online)** with your **API Auto-Update Key** (`falt_...`).
2. **Python 3.10+** (uses only the Python standard library—no third-party `pip` packages required).
3. **`curl`** installed on your Linux host.

---

## Installation

### 1. Place the Scripts in `/usr/local/sbin/`
Copy both scripts into `/usr/local/sbin/` and make them executable:

```bash
sudo cp falt_ip_update.py falt_online_update.sh /usr/local/sbin/
sudo chmod 755 /usr/local/sbin/falt_ip_update.py
sudo chmod 700 /usr/local/sbin/falt_online_update.sh
```
*(Setting `700` on `falt_online_update.sh` keeps your API key readable only by `root`.)*

---

### 2. Create Your Configuration File (`/usr/local/sbin/gen.json`)
`falt_ip_update.py` reads your site definitions from `/usr/local/sbin/gen.json`. Each top-level key becomes the **Link Name** displayed on `falt.online` (for example, `"tree"` displays as `=tree`).

Create `/usr/local/sbin/gen.json`:

```json
{
  "site1": {
    "Name": "site1",
    "Port": 443,
    "SSL": 1,
    "IPv": 4
  },
  "site2": {
    "Name": "site2",
    "Port": 80,
    "SSL": 0,
    "IPv": 6
  }
}
```

#### Configuration Fields

| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| **`Name`** | String | Yes | Target FALT domain or emoji name (cannot contain spaces, `/`, or `\`). |
| **`Port`** | Integer | Yes | Destination port (`1`–`65535`). |
| **`SSL`** | `1`/`0` or `true`/`false` | No | Uses `https://falt/...` when `1`/`true` (default), or `http://falt/...` when `0`/`false`. |
| **`IPv`** | `4` or `6` | No | Public IP version to look up and encode (`4` for IPv4, `6` for IPv6; defaults to `4`). |

---

### 3. Add Your API Key to `falt_online_update.sh`
Open `/usr/local/sbin/falt_online_update.sh` and replace the placeholder API key (`falt_YOUR_API_KEY_HERE`) with the key generated in your **My Profile** panel on `falt.online`:

```bash
API_KEY="falt_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
```

> **Important:** Keep your API key private. If your key is ever exposed, log into **My Profile** on `falt.online` and click **Generate New Key** to immediately invalidate the old one.

---

### 4. Test Manually
Run the wrapper script once to verify that your links generate and push cleanly:

```bash
sudo /usr/local/sbin/falt_online_update.sh
```

A successful update returns:
```json
{"ok":true,"updated_links":2,"updates_remaining":1}
```

---

## Automating Daily Updates with Cron

`falt.online` enforces a limit of **2 automated API updates per day** per owner ID, and automatically purges links that have not been updated within **1 year**.

Scheduling a **once-daily cron job** keeps your IP fresh and prevents your links from expiring while staying well within the daily limit.

1. Open root's crontab:
   ```bash
   sudo crontab -e
   ```
2. Add a daily schedule (for example, every day at **4:15 AM**):
   ```cron
   15 4 * * * /usr/local/sbin/falt_online_update.sh >> /var/log/falt_online_update.log 2>&1
   ```
3. Save and exit.

*(Optional: If you run a Dynamic DNS client such as `ddclient`, you can also trigger `/usr/local/sbin/falt_online_update.sh` as a post-update hook so your FALT links only push when your IP actually changes.)*

---

## License

Released under the **GNU General Public License v3.0 (GPL-3.0)**. See [LICENSE](LICENSE) for details.
