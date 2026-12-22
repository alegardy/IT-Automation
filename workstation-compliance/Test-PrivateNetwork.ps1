#Set Corp Wifi to private network

# SSID name may be baker.local or leroy8391
$networkName = Get-NetConnectionProfile | Select-Object -ExpandProperty Name 
Set-NetConnectionProfile -Name $networkName -NetworkCategory 'private'
Write-Host "Corp Wi-Fi set to" (Get-NetConnectionProfile | Select-Object -ExpandProperty NetworkCategory) -ForegroundColor Green
