# This script will search for dell command updates and apply them if found
# ran /scan found 6 updates exit code = 0
# ran /applyupdates, found 6 updates, applied them, exit code = 1, suggesting restart
# ran /applyUpdates again immediately after, exit code = 5 suggesting restart

# Define the path to the Dell Command Update CLI
$dcuPath = "${env:ProgramFiles}\Dell\CommandUpdate\dcu-cli.exe"
if (-not (Test-Path $dcuPath)) {
    $dcuPath = "${env:ProgramFiles(x86)}\Dell\CommandUpdate\dcu-cli.exe"
}

# Verify the tool exists on the system
if (Test-Path $dcuPath) {
    Write-Host "Dell Command Update found. Starting scan..." -ForegroundColor Cyan
    
    # Run the scan to check for available updates
    $scanResult = Start-Process -FilePath $dcuPath -ArgumentList "/scan", "-silent" -Wait -PassThru
    
    # Dell CLI exit code 2 usually means updates are available
    if ($scanResult.ExitCode -eq 2) {
        Write-Host "Updates found! Applying silently..." -ForegroundColor Yellow
        
        # Apply updates silently and allow a reboot if required by the update
        Start-Process -FilePath $dcuPath -ArgumentList "/applyUpdates", "-silent", "-reboot=enable" -Wait
        
        Write-Host "Update process completed." -ForegroundColor Green
    } elseif ($scanResult.ExitCode -eq 0) {
        Write-Host "No updates available. System is up to date." -ForegroundColor Green
    } else {
        Write-Host "Scan completed with exit code: $($scanResult.ExitCode)" -ForegroundColor LightGray
    }
} else {
    Write-Warning "Dell Command Update CLI not found on this machine."
}
