# Purpose: Show the active connection's IPv4 address, gateway and network prefix,
#          to find the network range to use with NetworkDiscovery.ps1.
# Note   : Ignores 169.254.x.x addresses (assigned when no DHCP server answers).

# Find the active connection: the adapter that is up and has a default gateway
$config = Get-NetIPConfiguration |
    Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq "Up" } |
    Select-Object -First 1

if (-not $config) {
    Write-Warning "No active network connection with a default gateway was found."
    return
}

# Take its IPv4 address, ignoring 169.254.x.x
$ip = $config.IPv4Address |
    Where-Object { $_.IPAddress -notlike "169.254.*" } |
    Select-Object -First 1

# Build the prefix from the first three numbers, e.g. 192.168.0.116 -> 192.168.0
$parts  = $ip.IPAddress.Split('.')
$prefix = "$($parts[0]).$($parts[1]).$($parts[2])"

[PSCustomObject]@{
    Interface     = $config.InterfaceAlias
    IPAddress     = $ip.IPAddress
    PrefixLength  = $ip.PrefixLength
    Gateway       = $config.IPv4DefaultGateway.NextHop
    NetworkPrefix = $prefix
}

if ($ip.PrefixLength -ne 24) {
    Write-Warning "This network is /$($ip.PrefixLength), not /24. NetworkDiscovery.ps1 assumes /24, so the prefix above may not cover the whole network."
}