powercfg /batteryreport 
#Start-Sleep -Seconds 2 # Wait for the battery report to be generated
$bh = select-string -Path ".\battery-report.html" -Pattern "mWh" | Select-Object -First 3
$max_health = (($bh -split  'FULL CHARGE CAPACITY' -split '<td>')[10] -split ' ')[0] -as [int]
$current_health = (($bh -split 'DESIGN CAPACITY' -split '>')[-1] -split ' ')[0] -as [int]
$health_percentage = [math]::Round(($current_health / $max_health) * 100, 2)
Write-Host "Battery Health Percentage: $health_percentage%" -ForegroundColor Green
Remove-Item -Path ".\battery-report.html"