# Get matching members of two different groups

Param (
    [Parameter(Mandatory=$true, position=0, HelpMessage="Enter the displayname of the group")]
    [string]$groupNameOne,
    [Parameter(Mandatory=$true, position=1, HelpMessage="Enter the displayname of the group")]
    [string]$groupNameTwo
)

$groupOne = Get-MgGroup -Filter "Displayname eq '$groupNameOne'"
$groupTwo = Get-MgGroup -Filter "Displayname eq '$groupNameTwo'"

Write-Host "Getting matching members for groups $($groupOne.Displayname) and $($groupTwo.Displayname)"

$groupOneMemberIDs = Get-MgGroupTransitiveMember -GroupId $groupOne.Id -All | Sort-Object -Property Id
$groupTwoMemberIDs = Get-MgGroupTransitiveMember -GroupId $groupTwo.Id -All | Sort-Object -Property Id

$diff = Compare-Object -ReferenceObject $groupOneMemberIDs -DifferenceObject $groupTwoMemberIDs -ExcludeDifferent -IncludeEqual -Property Id

foreach ($id in $diff.id) {
    Get-MgUser -UserId $id | Select-Object Displayname, UserPrincipalname
}
