# =====================================================
# Script : PC-Health-Check.ps1
# Purpose: Check services, disk, uptime and Defender
#          and produce one CSV report.
# =====================================================

function Get-DiskHealth {
    param (
        [int]$MinFreePercent = 15
    )

    $disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"

    foreach ($disk in $disks) {
        $freePct = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 1)

        if ($freePct -lt $MinFreePercent) {
            $status = "WARN"
            $note   = "Below $MinFreePercent% threshold"
        } else {
            $status = "OK"
            $note   = ""
        }

        [PSCustomObject]@{
            Check  = "Disk"
            Item   = $disk.DeviceID
            Status = $status
            Value  = "$freePct% free"
            Note   = $note
        }
    }
}

function Get-UptimeHealth {
    param (
        [int]$MaxDays = 7
    )

    $os   = Get-CimInstance Win32_OperatingSystem
    $days = ((Get-Date) - $os.LastBootUpTime).Days

    if ($days -gt $MaxDays) {
        $status = "WARN"
        $note   = "Not restarted for over $MaxDays days; updates may be pending"
    } else {
        $status = "OK"
        $note   = ""
    }

    [PSCustomObject]@{
        Check  = "Uptime"
        Item   = $env:COMPUTERNAME
        Status = $status
        Value  = "$days days"
        Note   = $note
    }
}


function Get-DefenderHealth {
    param (
        [int]$MaxSignatureAgeDays = 2
    )

    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop

        # Real-time protection
        [PSCustomObject]@{
            Check  = "Defender"
            Item   = "Real-time protection"
            Status = if ($mp.RealTimeProtectionEnabled) { "OK" } else { "FAIL" }
            Value  = "$($mp.RealTimeProtectionEnabled)"
            Note   = if ($mp.RealTimeProtectionEnabled) { "" } else { "Real-time protection is OFF" }
        }

        # Virus definitions age
        $age = $mp.AntivirusSignatureAge
        [PSCustomObject]@{
            Check  = "Defender"
            Item   = "Virus definitions"
            Status = if ($age -le $MaxSignatureAgeDays) { "OK" } else { "WARN" }
            Value  = "$age days old"
            Note   = if ($age -le $MaxSignatureAgeDays) { "" } else { "Definitions out of date" }
        }
    }
    catch {
        [PSCustomObject]@{
            Check  = "Defender"
            Item   = "Status"
            Status = "WARN"
            Value  = "Unknown"
            Note   = "Could not read Defender status: $($_.Exception.Message)"
        }
    }
}
function Get-ServiceHealth {
    param (
        [string]$CsvPath = (Join-Path $PSScriptRoot "services.csv")
    )

    $list = Import-Csv -Path $CsvPath

    foreach ($item in $list) {
        $critical = $item.Critical -eq "Yes"

        try {
            $svc = Get-Service -Name $item.Name -ErrorAction Stop

            if ($svc.Status -eq "Running") {
                $status = "OK";   $note = ""
            } elseif ($critical) {
                $status = "FAIL"; $note = "Critical service not running"
            } elseif ($svc.StartType -eq "Automatic") {
                $status = "WARN"; $note = "Automatic service not running"
            } else {
                $status = "OK";   $note = "Manual service, stopped is normal"
            }

            [PSCustomObject]@{
                Check  = "Service"
                Item   = $svc.DisplayName
                Status = $status
                Value  = "$($svc.Status) ($($svc.StartType))"
                Note   = $note
            }
        }
        catch {
            [PSCustomObject]@{
                Check  = "Service"
                Item   = $item.Name
                Status = if ($critical) { "FAIL" } else { "WARN" }
                Value  = "NotFound"
                Note   = $_.Exception.Message
            }
        }
    }
}
# ---------------- Run the checks ----------------
$results = @()
$results += Get-DiskHealth
$results += Get-UptimeHealth
$results += Get-DefenderHealth
$results += Get-ServiceHealth

# ---------------- Show results ----------------
$results | Format-Table -AutoSize

$fail = ($results | Where-Object Status -eq "FAIL").Count
$warn = ($results | Where-Object Status -eq "WARN").Count
$ok   = ($results | Where-Object Status -eq "OK").Count

"Summary for $env:COMPUTERNAME : $ok OK, $warn WARN, $fail FAIL"

$problems = $results | Where-Object Status -ne "OK"
if ($problems) {
    "Items needing attention:"
    $problems | Format-Table Check, Item, Status, Note -AutoSize
} else {
    "No problems found."
}

# ---------------- Save report ----------------
$stamp  = Get-Date -Format "yyyy-MM-dd_HH-mm"
$report = Join-Path $PSScriptRoot "HealthCheck_$($env:COMPUTERNAME)_$stamp.csv"
$results | Export-Csv -Path $report
"Report saved: $report"