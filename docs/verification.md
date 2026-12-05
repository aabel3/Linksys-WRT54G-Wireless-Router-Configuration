# Verification

## Checks and evidence

| # | Check | Expected | Evidence |
|---|---|---|---|
| 1 | Host A pings the reset router `192.168.1.1` | replies, about 1 ms | [02](../screenshots/02-ping-router-default.png) |
| 2 | Router login prompt at `http://192.168.1.1` | username and password box | [03](../screenshots/03-router-login-prompt.png) |
| 3 | WAN configured | Static IP `198.133.219.1/24`, gateway `.254`, DNS `198.133.219.10` | [04](../screenshots/04-wan-static-ip.png) |
| 4 | LAN set before saving | local IP `172.31.1.1`, mask `.224`, DHCP start shows `192.168.1.5` until saved | [05](../screenshots/05-lan-dhcp-before-save.png) |
| 5 | WAN after reconnecting at `172.31.1.1` | same values as step 3 | [06](../screenshots/06-wan-after-reconnect.png) |
| 6 | LAN and DHCP after reconnecting | DHCP start `172.31.1.5`, 25 users, lease `0` | [07](../screenshots/07-lan-dhcp-after-reconnect.png) |
| 7 | Wireless basics | G-Only, SSID `MyHomeNetworkC`, channel 1, broadcast on | [08](../screenshots/08-wireless-basic-settings.png) |
| 8 | Wireless security | WPA Pre-Shared Key, TKIP, key set (redacted) | [09](../screenshots/09-wireless-security.png) |
| 9 | Administration | password changed, remote management disabled | [10](../screenshots/10-administration.png) |
| 10 | DHCP Active IP Table | leases for `172.31.1.5`, `.6` and `.7` | [11](../screenshots/11-dhcp-active-table.png) |
| 11 | Wireless status | G-Only, SSID `MyHomeNetworkC`, channel 1, encryption enabled | [12](../screenshots/12-wireless-status.png) |
| 12 | Host A pings Host B `172.31.1.6` | replies, TTL 128 | [13](../screenshots/13-ping-host-b.png) |
| 13 | Host A pings the cellphone `172.31.1.7` | 4 sent, 4 received, 0% loss, TTL 64 | [14](../screenshots/14-ping-cellphone.png) |

## Ping results

Router, before reconfiguration:

```
PING 192.168.1.1 (192.168.1.1) 56(84) bytes of data.
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.905 ms
64 bytes from 192.168.1.1: icmp_seq=2 ttl=64 time=0.964 ms
64 bytes from 192.168.1.1: icmp_seq=3 ttl=64 time=0.904 ms
```

Host B:

```
64 bytes from 172.31.1.6: icmp_seq=1 ttl=128 time=28.0 ms
64 bytes from 172.31.1.6: icmp_seq=2 ttl=128 time=4.04 ms
64 bytes from 172.31.1.6: icmp_seq=3 ttl=128 time=3.40 ms
64 bytes from 172.31.1.6: icmp_seq=4 ttl=128 time=2.79 ms
64 bytes from 172.31.1.6: icmp_seq=5 ttl=128 time=8.91 ms
```

Cellphone:

```
64 bytes from 172.31.1.7: icmp_seq=1 ttl=64 time=41.2 ms
64 bytes from 172.31.1.7: icmp_seq=2 ttl=64 time=8.97 ms
64 bytes from 172.31.1.7: icmp_seq=3 ttl=64 time=8.96 ms
64 bytes from 172.31.1.7: icmp_seq=4 ttl=64 time=61.4 ms

--- 172.31.1.7 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3004ms
rtt min/avg/max/mdev = 8.960/30.149/61.423/22.352 ms
```

Wireless links show higher and more variable times (up to 61 ms here) than the wired link to the router (under 1 ms).

## Script check

```bash
./scripts/verify-connectivity.sh 172.31.1.1 172.31.1.6 172.31.1.7
```

Expected: four `[ OK ]` lines and `Result: 4 passed, 0 failed`. The exit status is the number of failed checks.

| Failing line | Likely cause |
|---|---|
| Router does not answer ping | Host A is not on `172.31.1.x`; renew its lease |
| Web page code `000` | router unreachable or the browser address is wrong |
| Host B or cellphone does not answer | client firewall blocks ping, or it is not connected to the Wi-Fi |

## Final checklist

- [ ] Host A reached `192.168.1.1` after the reset
- [ ] WAN and LAN settings match [configs/router-settings.txt](../configs/router-settings.txt)
- [ ] The DHCP table lists three clients
- [ ] Wireless status shows G-Only, channel 1 and encryption enabled
- [ ] Host A can ping Host B and the cellphone
- [ ] The default password has been changed
