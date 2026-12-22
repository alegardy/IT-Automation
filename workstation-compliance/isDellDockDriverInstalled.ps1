# checks if dell dock driver files exist on this computer
# will check for Dell Dock D3100 and Dell Dock D6000


if (
    (Test-Path -Path C:\Windows\System32\drivers\IndirectKmd.sys) -and
    (Test-Path -Path C:\Windows\System32\drivers\UMDF\dlidusb4.dll) -and
    (Test-Path -Path C:\Windows\System32\drivers\UMDF\ella-dock-release.spkg) -and
    (Test-Path -Path C:\Windows\System32\drivers\UMDF\firefly-monitor-release.spkg) -and
    (Test-Path -Path C:\Windows\System32\drivers\UMDF\navarro-dock-release.spkg) -and
    (Test-Path -Path C:\Windows\System32\drivers\UMDF\ridge-dock-release.spkg) -and
    (Test-Path -Path C:\Windows\System32\drivers\WUDFPf.sys) 
) {
    Write-Host 'Dell Dock D3100: YES' -ForegroundColor Green
} else {
    Write-Host 'Missing one or more Dell Dock D3100 Drivers' - -ForegroundColor Red
}

write-host "Dell Dock D6000: TBD"



