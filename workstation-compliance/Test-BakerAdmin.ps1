#Confirm bakeradmin account is created

if ([bool](Get-LocalUser -name 'BakerAdmin')) {
    write-Host '[ PASS ] BakerAdmin user Exist' -ForegroundColor Green
} else {
    Write-Host '[ FAIL ] BakerAdmin does NOT exist' -ForegroundColor Red
}