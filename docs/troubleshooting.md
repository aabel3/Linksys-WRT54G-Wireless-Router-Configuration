# Troubleshooting

## Cannot reach `192.168.1.1`

- Check that Host A is cabled to a **LAN** port, not the Internet port.
- Check Host A has an address in `192.168.1.0/24` (`ip addr` or `ipconfig`). If it has a `169.254.x.x` address, DHCP did not answer; check the cable and the link light.
- Make sure the router was reset. After the lab settings are saved, the router is at `172.31.1.1` instead.

## The connection drops after Save Settings

This is expected. The router's address changed, so Host A's old lease is on the wrong subnet. Renew the lease and browse to `http://172.31.1.1`:

```bash
# Windows
ipconfig /renew
# Linux (NetworkManager)
nmcli device reapply <interface>
# Linux (without NetworkManager)
sudo dhclient -r && sudo dhclient
```

## Settings disappear

Each tab must be saved before you leave it. Select **Save Settings** (and **Continue**) on every page.

## The DHCP start address still shows `192.168.1.x`

The pool prefix only updates after the new LAN address is saved. Save, reconnect at `172.31.1.1` and check again ([screenshot 05](../screenshots/05-lan-dhcp-before-save.png) versus [07](../screenshots/07-lan-dhcp-after-reconnect.png)).

## Login problems

- On a reset router, leave the user name blank and use the default password.
- After you change the password, the lab signs in as `admin` with the new password.
- If you forget the new password, reset the router again (see [setup.md](setup.md), step 1). All settings are lost.

## A wireless client does not see the network

- The router broadcasts a **G-only** network on **2.4 GHz** channel 1. A 5 GHz-only device will not see it.
- Make sure SSID broadcast is enabled and the settings were saved.
- Select Refresh in the client's network list.

## A wireless client cannot connect

- Re-enter the key. It is case sensitive.
- The router uses **WPA with TKIP**. Some current phones and laptops warn about or refuse TKIP. Use WPA2 with AES if the firmware offers it.
- Check that the mode is G-Only and the client supports 802.11g.

## Ping to a wireless client fails

- A PC firewall may block ICMP echo. Allow it, or turn the firewall off temporarily, and turn it back on afterwards.
- Confirm the client is in the DHCP table and that you are using the address shown there.

## `^Z` and `Stopped` appear after a ping

Ctrl+Z suspends the ping instead of ending it, which leaves a stopped job (as in [screenshot 13](../screenshots/13-ping-host-b.png)). Use **Ctrl+C** to stop a ping cleanly and get the packet statistics.

## No clients in the DHCP table

Select Refresh in the DHCP Active IP window. The client must have joined the Wi-Fi and received a lease. Leases last one day (lease time `0`).

## The router clock is wrong

The time zone is set to Pacific Time in the screenshots. Set your own zone under Setup > Basic Setup > Time Setting.
