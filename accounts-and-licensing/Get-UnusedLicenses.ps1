# 1. Fetch all disabled users with their license properties
$DisabledUsers = Get-MgUser -Filter "accountEnabled eq false" -All -Property Id, DisplayName, UserPrincipalName, AssignedLicenses, onPremisesDistinguishedName

# 2. Filter out disabled account users that have NOT been offboarded
$OffboardedUsers = $DisabledUsers | Where-Object {$_.OnPremisesDistinguishedName -like '*Former Employees*'}

# 2. Get a map of the tenant's SKU IDs to readable product names (e.g., "Microsoft Teams Pro")
$Skus = Get-MgSubscribedSku | Select-Object SkuId, SkuPartNumber
$SkuMap = @{}
foreach ($Sku in $Skus) {
    $SkuMap[$Sku.SkuId.ToString()] = $Sku.SkuPartNumber
}

# 3. Filter and report only the disabled users who have licenses assigned
$Report = foreach ($User in $OffboardedUsers) {
    if ($User.AssignedLicenses -and $User.AssignedLicenses.Count -gt 0) {
        
        # Translate the GUID SkuIds into human-readable product names
        $LicenseNames = foreach ($License in $User.AssignedLicenses) {
            $SkuIdStr = $License.SkuId.ToString()
            if ($SkuMap.ContainsKey($SkuIdStr)) { $SkuMap[$SkuIdStr] } else { $SkuIdStr }
        }

        [PSCustomObject]@{
            DisplayName       = $User.DisplayName
            UserPrincipalName = $User.UserPrincipalName
            AssignedLicenses  = $LicenseNames -join ", "
        }
    }
}


# View the results in a grid table or export to CSV
$Report | Out-GridView -Title "Disabled Users with Active Licenses"
