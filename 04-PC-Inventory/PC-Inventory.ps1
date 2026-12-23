# =====================================================
# Script : PC-Inventory.ps1
# Purpose: Collect hardware, OS, disk and network details
#          for a Windows PC and save a dated CSV report.
# =====================================================

function Get-PCInventory {
    $os = Get-CimInstance Win32_OperatingSystem
    $cs = Get-CimInstance Win32_ComputerSystem
    $b  = Get-CimInstance Win32_BIOS
    $p  = Get-CimInstance Win32_Processor | Select-Object -First 1
    $l  = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
    $n  = Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=True"

    # One text summary for all disks, e.g. "C: 237.3GB (33.4% free); D: ..."
    $diskSummary = ($l | ForEach-Object {
        $sizeGB  = [Math]::Round($_.Size / 1GB, 1)
        $freePct = [Math]::Round(($_.FreeSpace / $_.Size) * 100, 1)
        $usedGB = [Math]::Round(($_.Size - $_.FreeSpace) / 1GB, 1)
                 "$($_.DeviceID) $($sizeGB)GB, $($usedGB)GB used ($freePct% free)"
    }) -join "; "

    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        Manufacturer = $cs.Manufacturer
        Model        = $cs.Model
        SerialNumber = $b.SerialNumber
        BIOSVersion  = $b.SMBIOSBIOSVersion
        OS           = $os.Caption
        OSBuild      = $os.BuildNumber
        CPU          = $p.Name
        CPUCores     = $p.NumberOfCores
        RAM_GB       = [Math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
        LastBoot     = $os.LastBootUpTime
        UptimeDays   = ((Get-Date) - $os.LastBootUpTime).Days
        Disks        = $diskSummary
        IPAddresses  = ($n.IPAddress | Where-Object { $_ -notlike "*:*" }) -join ", "
        MACAddresses = $n.MACAddress -join ", "
    }
}

# ---------------- Run ----------------
$inventory = Get-PCInventory
$inventory | Format-List

$stamp  = Get-Date -Format "yyyy-MM-dd_HH-mm"
$report = Join-Path $PSScriptRoot "PCInventory_$($env:COMPUTERNAME)_$stamp.csv"
$inventory | Export-Csv -Path $report
"Inventory saved: $report"