# Topology and Addressing

![Network topology](images/topology.svg)

The Packet Tracer view (with the WRT300N standing in for the WRT54G) is in [../screenshots/01-network-diagram.png](../screenshots/01-network-diagram.png).

## Devices

| Device | Connection | Address | Source |
|---|---|---|---|
| Linksys WRT54G router | LAN gateway | `172.31.1.1/27` | static |
| Linksys WRT54G router | WAN (simulated) | `198.133.219.1/24`, gateway `198.133.219.254` | static |
| Host A (laptop) | Ethernet, LAN port | `172.31.1.5` | DHCP |
| Host B (PC) | Wi-Fi | `172.31.1.6` | DHCP |
| Cellphone | Wi-Fi | `172.31.1.7` | DHCP |

The three leases are the first three addresses of the pool, shown in the [DHCP Active IP Table](../screenshots/11-dhcp-active-table.png).

## LAN subnet maths

Mask `255.255.255.224` is `/27`: 32 addresses per subnet in blocks of 32.

| Item | Value |
|---|---|
| Network address | `172.31.1.0` |
| First usable | `172.31.1.1` (the router) |
| Last usable | `172.31.1.30` |
| Broadcast | `172.31.1.31` |
| DHCP start | `172.31.1.5` |
| DHCP pool size | 25 addresses, `172.31.1.5` to `172.31.1.29` |
| Left over | `.2` to `.4` and `.30` (usable for static devices) |

## WAN

The WAN is a /24 (`198.133.219.0/24`) with the gateway at the top of the range (`.254`). Nothing is connected upstream, so the interface is configured but unused.

## Wireless

| Item | Value |
|---|---|
| Standard | 802.11g (G-Only) |
| Band / channel | 2.4 GHz, channel 1 (2.412 GHz) |
| SSID | `MyHomeNetworkC`, broadcast on |
| Security | WPA pre-shared key, TKIP |

Channel 1 does not overlap with channels 6 and 11, which are the other two non-overlapping 2.4 GHz choices.

## Reading the TTL values

The ping replies show TTL 128 from Host B and TTL 64 from the cellphone. Those are common defaults for Windows and for Linux or Android, which fits a Windows PC and an Android phone.
