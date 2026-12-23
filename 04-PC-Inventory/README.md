# PC Inventory

A PowerShell script that collects hardware, operating system, disk and network details
for a Windows PC and saves them as a dated CSV report (one row per PC).

## What it collects

| Area | Columns |
|---|---|
| Identity | ComputerName, Manufacturer, Model, SerialNumber, BIOSVersion |
| Operating system | OS, OSBuild, LastBoot, UptimeDays |
| Hardware | CPU, CPUCores, RAM_GB |
| Storage | Disks (size, used and % free for each local drive, in one column) |
| Network | IPAddresses (IPv4), MACAddresses |

## How to use

Open PowerShell 7 in this folder and run:

```powershell
./PC-Inventory.ps1
```

The details are shown on screen, and a report named
`PCInventory_<COMPUTERNAME>_<date>.csv` is saved in the same folder.

## Example output (made-up values)

```
ComputerName : PC-EXAMPLE01
Manufacturer : ExampleCorp
Model        : Business Laptop 14
SerialNumber : ABC1234XYZ
OS           : Microsoft Windows 11 Pro
CPU          : Intel(R) Core(TM) i5 CPU
RAM_GB       : 16
UptimeDays   : 2
Disks        : C: 476.9GB, 210.4GB used (55.9% free)
IPAddresses  : ABC.DEF.1.50
MACAddresses : XX:11:XX:33:44:XX
```

## Privacy

Reports contain serial numbers, IP and MAC addresses and computer names.
Keep them private; they are excluded from this repository by `.gitignore`.

## Why I built this

## Why I built this

Many small organisations don't have an up-to-date list of their computers, which makes it
hard to plan replacements, check warranties or spot machines that are short on storage or
memory. I built this script to produce a quick, consistent inventory of each workstation:
its hardware, storage, RAM and network identity.

Building it taught me how to collect information from Windows with CIM, calculate useful
values such as used space and percentage free, and summarise several disks into one row so
that each PC is a single line in the report. It also made me think carefully about which
details, such as serial numbers and IP addresses, must be kept private.

## Next steps

- Version 2: collect inventory from many PCs at once using Active Directory.