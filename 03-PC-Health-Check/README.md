# PC Health Check

A PowerShell script that checks the health of a Windows PC and saves a dated CSV report.

## What it checks

| Check | What it looks at | Status rules |
|---|---|---|
| Disk | Free space on each local drive | WARN below 15% free |
| Uptime | Days since last restart | WARN over 7 days (updates may be pending) |
| Defender | Real-time protection and virus definition age | FAIL if protection off; WARN if definitions over 2 days old |
| Services | Services listed in `services.csv` | FAIL if a critical service is not running or missing; WARN if a non-critical Automatic service is stopped or missing |

Every check returns the same columns (Check, Item, Status, Value, Note), so all results combine into one report.

## How to use

1. Edit `services.csv` to list the services you want to check, and mark each one `Critical` Yes or No.
2. Open PowerShell 7 in this folder and run:

   ```powershell
   ./PC-Health-Check.ps1
   ```

3. Read the summary on screen. A report named `HealthCheck_<COMPUTERNAME>_<date>.csv` is saved in the same folder.

## Example output

```
Summary for PC-EXAMPLE01 : 9 OK, 1 WARN, 0 FAIL
Items needing attention:

Check Item Status Note
----- ---- ------ ----
Disk  C:   WARN   Below 15% threshold
```

## Requirements

- Windows 10/11
- PowerShell 7 (most checks also work in Windows PowerShell 5.1)
- Microsoft Defender for the Defender checks (other antivirus products show "Unknown")

## Why I built this

Many small businesses have no IT staff and only discover problems when something
stops working. I built this script to give a quick, repeatable health check that
produces a report a non-technical manager can read.

Building it taught me PowerShell functions, error handling with try/catch, and
CSV reporting. While developing the service checks, I also uncovered a real
malware infection on a test PC, which showed me why regular checks matter.

## Limitations and next steps

- Checks one PC at a time. Planned: Version 2 for many PCs using Active Directory, and Version 3 using Intune.
- Shows Defender configuration, not proof that a PC is free of malware.
- Add a check for suspicious Microsoft Defender exclusions (malware sometimes adds these to hide).