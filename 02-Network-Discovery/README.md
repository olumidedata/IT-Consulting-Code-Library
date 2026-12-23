# Network Discovery

PowerShell tools for finding the network a PC is on and checking which addresses respond.

## Scripts

| Script | What it does |
|---|---|
| | `Get-NetworkPrefix.ps1` | Finds the active connection and shows its IPv4 address, gateway and network prefix (e.g. 192.168.1) |
| `NetworkInventory.ps1` | Lists network adapters with status, speed, IPv4 address, gateway and DNS servers |
| `NetworkDiscovery.ps1` | Pings a range of addresses and saves detailed and summary CSV reports |

## How to use NetworkDiscovery.ps1

1. Run `Get-NetworkPrefix.ps1` and note the `NetworkPrefix` value, e.g. `192.168.1`.
2. Edit section 2 of `NetworkDiscovery.ps1` to set the prefix and host range.
3. Run `./NetworkDiscovery.ps1`.

The function can also be called directly:

```powershell
Test-NetworkRange -NetworkPrefix "192.168.1" -StartHost 1 -EndHost 20
```

## Input validation

- The prefix must be three numbers separated by dots (checked with a regular expression).
- Each number must be between 0 and 255.
- Host numbers must be between 1 and 254, and the start must not be after the end.

## Limitations

- A device that does not reply to ping is not necessarily offline; many firewalls block ping.
- Only scan networks you own or have permission to test.
- Assumes a /24 network (e.g. 192.168.1.1–254). Larger or smaller networks need a different range.

## Why I built this

## Why I built this

Small businesses rarely keep an up-to-date picture of what is connected to their network.
I built these scripts to find a PC's network details and quickly see which addresses in a
range respond, as a first step towards a network inventory.

Building them taught me to validate input before using it (checking the prefix format with
a regular expression and the number ranges with code), to produce structured results and
CSV reports, and to report honestly on limits: a device that does not reply to ping may
still be online behind a firewall.