# Linksys WRT54G Wireless Router Configuration

A hands-on **wireless networking** lab that takes a **Linksys WRT54G** (Wireless-G) router from factory reset to a working small network: a **static WAN** interface, a **/27 LAN** with a **DHCP** pool, a **WPA-protected Wi-Fi** network, a changed **admin password**, and **wired and wireless clients** (a laptop, a second PC and a cellphone) verified with **ping** and the router's own status pages.

![Router](https://img.shields.io/badge/Router-Linksys%20WRT54G-6A5ACD)
![Wireless](https://img.shields.io/badge/Wireless-802.11g%20%7C%20WPA--PSK-1565C0)
![Services](https://img.shields.io/badge/Services-DHCP%20%7C%20Static%20WAN-2E7D32)

**Last updated:**  July 3, 2026

---

## 📚 Project Objectives

- Reset the router and reach its web interface at the default address
- Configure the Internet-facing (WAN) interface with a static address
- Re-address the LAN to `172.31.1.1/27` and set up a DHCP pool of 25 clients
- Create a G-only Wi-Fi network on channel 1 and protect it with a WPA pre-shared key
- Replace the default router password
- Connect a second PC and a cellphone, confirm their DHCP leases and test connectivity with ping

---

## 🗺️ Network Topology

[![Network diagram](screenshots/01-network-diagram.png)](screenshots/01-network-diagram.png)

Packet Tracer view of the lab. Packet Tracer has no WRT54G model, so the **WRT300N** wireless router stands in for it. A redrawn diagram with the addressing, including the cellphone, is in [docs/topology.md](docs/topology.md).

---

## 📂 Repository Layout

```
Linksys-WRT54G-Wireless-Router-Configuration/
├── README.md
├── .gitignore
├── configs/
│   └── router-settings.txt         # every setting used, secrets as placeholders
├── docs/
│   ├── images/topology.svg         # redrawn diagram with addressing
│   ├── setup.md                    # step-by-step build
│   ├── topology.md                 # addressing, DHCP pool and subnet maths
│   ├── verification.md             # checks, expected results and evidence
│   └── troubleshooting.md
├── scripts/
│   └── verify-connectivity.sh      # ping and web check from Host A
└── screenshots/                    # 14 numbered screenshots (sensitive fields redacted)
```

---

## 🧰 Requirements

- 1 Linksys WRT54G / WRT54GL Wireless-G router (firmware v3.01.3 shown) with its power adapter
- 2 computers, one wired with a straight-through Ethernet cable and one with a wireless adapter
- 1 cellphone with Wi-Fi
- A browser on Host A, and a command line for `ping`

---

## ⚙️ Setup

The full walkthrough, with a screenshot for every step, is in [docs/setup.md](docs/setup.md). In short:

1. Reset the router, cable Host A to a LAN port (not the Internet port) and confirm Host A can ping `192.168.1.1`.
2. Log in at `http://192.168.1.1`.
3. Set the WAN to a static address, then change the LAN to `172.31.1.1/27` with the DHCP pool starting at `.5`.
4. Save, renew Host A's address and log back in at `http://172.31.1.1`.
5. Set the wireless mode, SSID and channel, then the WPA key.
6. Change the router password.
7. Join the second PC and the cellphone to the Wi-Fi network and test with ping.

---

## 🖥️ Configuration

The complete list is in [configs/router-settings.txt](configs/router-settings.txt).

### Router interfaces

| Interface | Setting | Value |
|---|---|---|
| WAN (simulated) | Connection type | Static IP |
| WAN | Address / mask | `198.133.219.1` / `255.255.255.0` |
| WAN | Gateway / DNS 1 | `198.133.219.254` / `198.133.219.10` |
| LAN | Address / mask | `172.31.1.1` / `255.255.255.224` (/27) |
| LAN | DHCP server | Enabled, starts at `172.31.1.5`, 25 users |
| LAN | Lease time | `0` (one day) |

### Wireless

| Setting | Value |
|---|---|
| Network mode | G-Only |
| SSID | `MyHomeNetworkC` (broadcast enabled) |
| Channel | 1 (2.412 GHz) |
| Security mode | WPA Pre-Shared Key |
| Algorithm | TKIP |
| Key | `<wpa-passphrase>` (group key renewal 3600 s) |

### Administration

| Setting | Value |
|---|---|
| Router password | `<router-password>` |
| Access server | HTTP |
| Remote management | Disabled |
| UPnP | Enabled (default) |

---

## ✅ Usage & Verification

From Host A, ping the router at its new address, the second PC and the cellphone, or run the check script:

```bash
./scripts/verify-connectivity.sh 172.31.1.1 172.31.1.6 172.31.1.7
```

```
##################################################
  Linksys router lab: connectivity check
  Router: 172.31.1.1  Host B: 172.31.1.6  Phone: 172.31.1.7
##################################################

1. Router
[ OK ]   Router answers ping (172.31.1.1)
2. Router web interface
[ OK ]   Web page responds (HTTP 401; 401 means the login prompt is working)
3. Host B (wireless PC)
[ OK ]   Host B answers ping (172.31.1.6)
4. Cellphone
[ OK ]   Cellphone answers ping (172.31.1.7)

Result: 4 passed, 0 failed
```

The lab itself was verified with these results (see the screenshots):

| Test | Result |
|---|---|
| Host A pings the default router `192.168.1.1` | 3 replies, about 0.9 ms |
| DHCP Active IP Table | three clients: `172.31.1.5`, `.6` and `.7` |
| Wireless status | G-Only, SSID `MyHomeNetworkC`, channel 1, encryption enabled |
| Host A pings Host B `172.31.1.6` | replies received (TTL 128) |
| Host A pings the cellphone `172.31.1.7` | 4 sent, 4 received, 0% packet loss |

Every check is described in [docs/verification.md](docs/verification.md).

---

## 🔍 How It Works

1. **Reset and first contact.** A reset router answers at `192.168.1.1` and hands out `192.168.1.x` leases, so Host A can reach it.
2. **WAN.** There is no real upstream. The WAN is given a static address so the Internet interface is configured as it would be on a real link.
3. **LAN.** Changing the router to `172.31.1.1/255.255.255.224` moves the network to `172.31.1.0/27`. The connection drops when you save, because Host A's old lease is now on the wrong subnet. Renewing the lease picks up a `172.31.1.x` address.
4. **DHCP pool.** With a start of `.5` and 25 users, leases run from `172.31.1.5` to `172.31.1.29`, which fits the /27 (usable `.1` to `.30`).
5. **Wireless.** The radio runs in G-only mode on channel 1 and broadcasts the SSID. Clients must present the pre-shared key to join.
6. **Verification.** Clients that join receive a lease from the router, which then appears in the DHCP Active IP Table. Ping confirms layer 3 reachability in both directions across wired and wireless links.

---

## 🖼️ Screenshots

| # | Screenshot | File |
|---|------------|------|
| 1 | Packet Tracer network diagram | [01-network-diagram.png](screenshots/01-network-diagram.png) |
| 2 | Host A pings the reset router | [02-ping-router-default.png](screenshots/02-ping-router-default.png) |
| 3 | Router login prompt | [03-router-login-prompt.png](screenshots/03-router-login-prompt.png) |
| 4 | Static WAN settings | [04-wan-static-ip.png](screenshots/04-wan-static-ip.png) |
| 5 | LAN settings before saving | [05-lan-dhcp-before-save.png](screenshots/05-lan-dhcp-before-save.png) |
| 6 | WAN after reconnecting at 172.31.1.1 | [06-wan-after-reconnect.png](screenshots/06-wan-after-reconnect.png) |
| 7 | LAN address and DHCP pool after reconnecting | [07-lan-dhcp-after-reconnect.png](screenshots/07-lan-dhcp-after-reconnect.png) |
| 8 | Wireless basics: G-only, SSID, channel | [08-wireless-basic-settings.png](screenshots/08-wireless-basic-settings.png) |
| 9 | Wireless security: WPA key (redacted) | [09-wireless-security.png](screenshots/09-wireless-security.png) |
| 10 | Administration: password and remote management | [10-administration.png](screenshots/10-administration.png) |
| 11 | DHCP Active IP Table (names and MACs redacted) | [11-dhcp-active-table.png](screenshots/11-dhcp-active-table.png) |
| 12 | Wireless status (MAC redacted) | [12-wireless-status.png](screenshots/12-wireless-status.png) |
| 13 | Host A pings Host B | [13-ping-host-b.png](screenshots/13-ping-host-b.png) |
| 14 | Host A pings the cellphone | [14-ping-cellphone.png](screenshots/14-ping-cellphone.png) |

Screenshots have the Wi-Fi key, other people's device names and device MAC addresses blacked out.


---

## 🔐 Security Notes

- **TKIP is outdated.** WPA with TKIP is weak and some modern devices refuse it. This router firmware offered it for the lab. On real hardware use WPA2 with AES, or WPA3.
- **Change the default password.** A reset router uses a published default password. Set a strong one straight away.
- **Do not reuse lab credentials.** Lab passphrases and passwords are widely shared, so this repo uses placeholders. Choose your own strong values.
- **Admin over plain HTTP.** The screenshots show "Not Secure". The HTTPS option is available but was left off. Prefer HTTPS where the firmware supports it.
- **Wireless access to the admin page** is enabled, so anyone on the Wi-Fi can reach the login. Disable it when it is not needed.
- **Turn off UPnP** unless something needs it. It lets devices open ports on the router automatically.
- **Remote management is disabled**, which is the safe setting.
- **Old firmware.** v3.01.3 is long out of support. Do not use it on an Internet-facing network.
- **Firewalls.** The lab suggests turning host firewalls off to test ping. Turn them back on afterwards.
- **Hidden details.** The screenshots have the Wi-Fi key, other people's device names and device MAC addresses blacked out.

---

## 📖 References

- [Linksys WRT54GL user guide](https://downloads.linksys.com/downloads/userguide/WRT54GL_V11_UG_C-Web.pdf)
- [Wi-Fi Alliance: security](https://www.wi-fi.org/discover-wi-fi/security)
- [IPv4 subnetting reference (RFC 4632, CIDR)](https://www.rfc-editor.org/rfc/rfc4632)
