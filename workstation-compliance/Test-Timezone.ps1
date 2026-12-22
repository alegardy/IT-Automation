#Set Correct Timezone

$pst = Get-TimeZone -Id "Pacific Standard Time"
Set-TimeZone -Id $pst.Id

if ((Get-TimeZone) -eq $pst) {
    Write-Host "[ PASS ] Timezone is set to Pacific Standard Time" -ForegroundColor Green
}
else {
    Write-Host "[ FAIL ] Something went wrong" -ForegroundColor Red
}
