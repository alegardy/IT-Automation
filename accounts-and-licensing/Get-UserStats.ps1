#purpose: get main user properties and AD groups


$server = ""
$log_file_path = ""

param(
    [string]$username
)

#######################################################################################################################


$properties = @(
    'title'
    'name'
    'department'
    'MemberOf'
    'manager'
    'company'
    'mobile'
    'mobilephone'
    'ipphone'
    'manager'
    'employeeID'
    'enabled'
    "LockedOut"
    'AccountLockoutTime'
    'proxyaddresses'
    'whenCreated'
    'UserPrincipalName'
    'DisplayName'
    'extensionAttribute8'
)

$displayed_properties = @(
    'company'
    'title'
    'department'
    'mobile'
    'mobilephone'
    'ipphone'
    'employeeID'
    'enabled'
    "LockedOut"
    'AccountLockoutTime'
    'whenCreated'
    'UserPrincipalName'
    'extensionAttribute8'
)


#########################################################################################################################
Start-Transcript -Path $log_file_path -Force -Append | Out-Null

# Check to see if user exist
try {
    $user = Get-ADUser -Identity $username -Server $server -Properties $properties -ErrorAction Stop
}
catch {
    Write-Host "User not found big dawg."
    break
}


# Display user properties 
$user | Select-Object $displayed_properties 

#Display all Groups (intune & AD)
try {
    $MgUser = Get-MgUserByUserPrincipalName -UserPrincipalName $user.UserPrincipalName
}
catch {
    <#Do this if a terminating exception happens#>
    Write-Host "Either user doesn't exist or connect to MG-Graph first"
}

Write-Host "All Groups:" -ForegroundColor green
Get-MgUserMemberOfAsGroup -UserId $MgUser.id |
    Select-Object -ExpandProperty DisplayName |
    Sort-Object 

# Display User's Full Name
Write-Host "`nDisplay Name: " $user.DisplayName

# Display Manager
if ($user.manager) {
    Write-Host "Manager: " ($user.manager.split(",")).split("=")[1] -ForegroundColor DarkYellow
}

#Display SMTP proxy addresses 
if ($user.proxyaddresses) {
    $email_list = @()
    $proxy = $user | Select-Object -ExpandProperty proxyaddresses
    foreach ($email in $proxy) {
        if ($email.ToLower() -like "*smtp*") {
            $email_list += $email.replace("smtp:", "proxy: ").replace("SMTP:", "MAIN: ") 
        }
    }
    $email_list | Sort-Object | write-host 
} else {
    Write-Host 'No Proxy Addresses' 
}

# print warning if user is locked out
if ($user.LockedOut) {
    Write-Warning "THIS ACCOUNT IS LOCKED OUT!!!" 

}

if ($user.enabled -eq $false) {
    Write-Warning "This User is OFFBOARDED!!!"
}


Stop-Transcript | Out-Null

##############################################################################################################
### GET DEVICES ###
##############################################################################################################

$filter = "UserPrincipalName eq '{0}'" -f $user.UserPrincipalName
$deviceProperties = ('SerialNumber', 'DeviceName', 'Model', 'OSVersion', 'ComplianceState', 'SubscriberCarrier', 'Imei', 'PhoneNumber', 'FreeStorageSpaceInBytes', 'TotalStorageSpaceInBytes', 'LastSyncDateTime')
Get-MgDeviceManagementManagedDevice -Filter $filter | Select-Object $deviceProperties

