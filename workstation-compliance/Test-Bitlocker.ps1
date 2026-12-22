# Test to see if Bitlocker is enabled

if ((Get-BitLockerVolume | Select-Object -ExpandProperty protectionstatus) -eq 'On') {
    Write-Host '[ PASS ] BitLocker is enabled' -ForegroundColor Green
} else {
    Write-Host '[ FAIL ] BitLocker is NOT enabled' -ForegroundColor Red
}