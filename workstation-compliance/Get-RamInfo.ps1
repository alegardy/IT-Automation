#Gets ram specs of 'this' computer
#Display amount of ram stick installed, speed, memory type, and capacity in Gebibytes


$ramInfo = Get-CimInstance -ClassName Win32_PhysicalMemory | 
Select-Object Tag, 
    speed, 
    configuredclockspeed, 
    SMBIOSMemoryType, 
    @{Name='capacity (GB)'; Expression={$_.capacity / 1GB}}

$ramInfo
Write-Host "21 = DDR2 `n24 = DDR3 `n26 = DDR4 `n34 = DDR5"