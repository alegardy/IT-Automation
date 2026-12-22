# Disable usb power

Get-CimInstance -ClassName MSPower_DeviceEnable -Namespace root/WMI | Set-CimInstance -Property @{Enable = $false}

# Check to make sure that power has been disabled for all USB instances by
# Creating an array of USB device Instances. Each instance contains an "Enable" property
# The Enable property tells us if that port will send power to a USB device
$USBPower = Get-CimInstance -ClassName MSPower_DeviceEnable -Namespace root/WMI

if ($USBPower.Enable -contains $true) {

    write-host "[ FAIL ] USB power is still enabled to at least one instance" -ForegroundColor Red

    else {       
        write-host "[ PASS ] USB power has been disabled" -ForegroundColor Green 
    }
}
