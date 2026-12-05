# Setup

Step-by-step build. Replace `<wpa-passphrase>` and `<router-password>` with your own strong values.

## 1. Reset the router

1. Unplug the power.
2. Hold the reset button in (a pin works) and plug the power back in while holding it.
3. Keep holding for 10 to 15 seconds, then release.

A reset router is at `http://192.168.1.1` with DHCP on.

## 2. Connect Host A

1. Plug a straight-through Ethernet cable from Host A into a **LAN** port on the back of the router. Do **not** use the Internet (WAN) port.
2. Wait for the link light, and check the router's power light is on.
3. Check that Host A received an address in `192.168.1.0/24`:

```bash
# Linux
ip addr
# Windows
ipconfig
```

4. If the host firewall blocks ping, turn it off temporarily.

## 3. Ping the router

```bash
ping 192.168.1.1
```

Replies mean Host A can reach the router. See [screenshot 02](../screenshots/02-ping-router-default.png). Stop the ping with **Ctrl+C**.

## 4. Open the web interface

Browse to `http://192.168.1.1`. A login box appears ([screenshot 03](../screenshots/03-router-login-prompt.png)). Leave the user name blank and use the default password for a reset router.

## 5. Configure the WAN (Setup tab)

There is no Internet in this lab, but the WAN is still configured:

| Field | Value |
|---|---|
| Connection type | Static IP |
| Internet IP address | `198.133.219.1` |
| Subnet mask | `255.255.255.0` |
| Gateway | `198.133.219.254` |
| Static DNS 1 | `198.133.219.10` |

See [screenshot 04](../screenshots/04-wan-static-ip.png).

## 6. Configure the LAN and DHCP (Setup tab, Network Setup)

| Field | Value |
|---|---|
| Local IP address | `172.31.1.1` |
| Subnet mask | `255.255.255.224` |
| DHCP server | Enable |
| Starting IP address | `5` (last octet) |
| Maximum number of users | `25` |

The starting address still shows `192.168.1.5` until the settings are saved ([screenshot 05](../screenshots/05-lan-dhcp-before-save.png)).

## 7. Save and reconnect

1. Select **Save Settings** at the bottom of the page. Moving to another tab first discards your changes.
2. The connection drops because the router's address changed. Renew Host A's address:

```bash
# Windows
ipconfig /renew
# Linux (NetworkManager)
nmcli device reapply <interface>
# Linux (without NetworkManager)
sudo dhclient -r && sudo dhclient
```

3. Browse to `http://172.31.1.1` and check that the settings match steps 5 and 6: [WAN](../screenshots/06-wan-after-reconnect.png) and [LAN with the DHCP pool](../screenshots/07-lan-dhcp-after-reconnect.png). The pool now starts at `172.31.1.5`.

## 8. Configure Wi-Fi (Wireless tab, Basic Wireless Settings)

| Field | Value |
|---|---|
| Wireless network mode | G-Only |
| SSID | `MyHomeNetworkC` (use your own station letter) |
| Channel | 1 - 2.412 GHz |
| SSID broadcast | Enable |

Save, then continue. See [screenshot 08](../screenshots/08-wireless-basic-settings.png).

## 9. Secure Wi-Fi (Wireless tab, Wireless Security)

| Field | Value |
|---|---|
| Security mode | WPA Pre-Shared Key (use WPA2 Personal if your firmware offers it) |
| Algorithm | TKIP (use AES if offered) |
| WPA shared key | `<wpa-passphrase>` |
| Group key renewal | 3600 seconds |

Save, then continue. See [screenshot 09](../screenshots/09-wireless-security.png) (key redacted).

## 10. Change the router password (Administration tab, Management)

1. Enter a new `<router-password>` in both fields.
2. Leave remote management disabled.
3. Save. The router asks for a login again. Use the user name `admin` and the new password.

See [screenshot 10](../screenshots/10-administration.png).

## 11. Connect the wireless clients

1. On Host B, select `MyHomeNetworkC` and enter `<wpa-passphrase>`.
2. Do the same on the cellphone. Both receive addresses from the router automatically.
3. On Host A, open **Status > Local Network > DHCP Clients Table** and select Refresh. The clients appear ([screenshot 11](../screenshots/11-dhcp-active-table.png)).
4. Open **Status > Wireless** to see the radio settings ([screenshot 12](../screenshots/12-wireless-status.png)).

## 12. Test connectivity

From Host A:

```bash
ping 172.31.1.6        # Host B
ping 172.31.1.7        # cellphone
./scripts/verify-connectivity.sh 172.31.1.1 172.31.1.6 172.31.1.7
```

Evidence: [screenshot 13](../screenshots/13-ping-host-b.png) and [screenshot 14](../screenshots/14-ping-cellphone.png). From the cellphone's browser, `http://172.31.1.1` also reaches the router login.
