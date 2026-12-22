# The purpose of this script is to return a list of members belonging 
# to a distribution list

#The script expects to receive the display name of the group 
# or the email address of the group


param (
    [Parameter(Position = 0, Mandatory =$true, ParameterSetName = 'Identity')]
    [string]$Identity
)


Get-DistributionGroupMember -Identity $Identity  -ResultSize Unlimited |
        Select-Object  Name, PrimarySmtpAddress, RecipientType
