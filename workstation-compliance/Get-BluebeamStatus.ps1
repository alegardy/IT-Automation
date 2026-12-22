<#
    .DESCRIPTION
    This function will determine if Bluebeam is installed with the specified compliant version.

    .NOTES
    BluebeamOCR is not Bluebeam, this is a service installed with Bluebeam to help orchestrate updates for Bluebeam. This application
    can be installed when Bluebeam is not installed.

    There are two different methods being used to determine version compliance: Method 1.) Switch | Method 2.) If Statements. Delete or comment out the
    method you don't want to use.
#>
function Get-BluebeamStatus {

    Param(
        [parameter()]$Compliant_Version
    )

    # Get the current install status for Bluebeam
    $Bluebeam_Status = (Get-Package -Name 'Bluebeam*' -ErrorAction SilentlyContinue  | Select-Object Name,Version)

    # If Compliant_Version is not specified, use the specified version
    if ($null -eq $Compliant_Version) { 
        $Compliant_Version = '21.6.1'
    }

    # Method 1.) Switch
    switch ($Bluebeam_Status) {
        { $_.Version -eq $Compliant_Version } { Write-Host "$($Bluebeam_Status.Name) is compliant $Compliant_Version" -ForegroundColor Green }
        default { Write-Warning "$($Bluebeam_Status.Name) is not compliant $($Bluebeam_Status.Version)" }
    }

    # Method 2.) If Statements
    if ($Bluebeam_Status.Version -eq $Compliant_Version ) {
        Write-Host "$($Bluebeam_Status.Name) is compliant $Compliant_Version" -ForegroundColor Green
    } else {
        Write-Warning "$($Bluebeam_Status.Name) is not compliant $($Bluebeam_Status.Version)"
    }

}