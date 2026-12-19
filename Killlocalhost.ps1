# Stop the process(es) listening on a local port (default 8080), for example a
# Start-WebServer.ps1 window that was left running.
# Usage:
#   .\Killlocalhost.ps1             # stop whatever listens on 8080 (asks first)
#   .\Killlocalhost.ps1 -Port 3000
#   .\Killlocalhost.ps1 -WhatIf     # only show what would be stopped
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [ValidateRange(1, 65535)]
    [int]$Port = 8080
)

$owners = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty OwningProcess -Unique |
    Where-Object { $_ -gt 4 }   # never touch the Idle (0) or System (4) process

if (-not $owners) {
    Write-Host "Nothing is listening on port $Port."
    return
}

foreach ($processId in $owners) {
    $proc = Get-Process -Id $processId -ErrorAction SilentlyContinue
    if (-not $proc) { continue }
    if ($PSCmdlet.ShouldProcess("$($proc.ProcessName) (PID $processId) on port $Port", 'Stop-Process')) {
        try {
            Stop-Process -Id $processId -Force -ErrorAction Stop
            Write-Host "Stopped $($proc.ProcessName) (PID $processId)."
        }
        catch {
            Write-Warning "Could not stop PID ${processId}: $($_.Exception.Message)"
        }
    }
}
