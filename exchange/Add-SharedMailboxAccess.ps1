param (
    [Parameter(Mandatory)]
    [string]$User,

    [Parameter(Mandatory)]
    [string]$Mailbox
)

# Specify the domain controller.
$Server = ''

# ---------------------------------------------------------------------------
# Validate the Active Directory user
# ---------------------------------------------------------------------------

try {
    $adUser = Get-ADUser `
        -Identity $User `
        -Server $Server `
        -Properties Enabled, UserPrincipalName `
        -ErrorAction Stop

    if (-not $adUser.Enabled) {
        Write-Host "$User exists but is disabled in Active Directory." `
            -ForegroundColor Yellow
        return
    }
}
catch {
    Write-Host 'user or server does not exist' -ForegroundColor Red
    return
}

# ---------------------------------------------------------------------------
# Validate the shared mailbox
# ---------------------------------------------------------------------------

try {
    $sharedMailbox = Get-Mailbox `
        -Identity $Mailbox `
        -ErrorAction Stop

    if ($sharedMailbox.RecipientTypeDetails -ne 'SharedMailbox') {
        throw "The recipient is not a shared mailbox."
    }
}
catch {
    Write-Host "mailbox doesn't exist or is not a shared mailbox" `
        -ForegroundColor Red
    return
}

# ---------------------------------------------------------------------------
# Grant Full Access and Send As
# ---------------------------------------------------------------------------

try {
    # Allow the user to open and manage the mailbox.
    Add-MailboxPermission `
        -Identity $sharedMailbox.Identity `
        -User $adUser.UserPrincipalName `
        -AccessRights FullAccess `
        -InheritanceType All `
        -ErrorAction Stop `
        -Verbose

    # Allow the user to send messages as the mailbox.
    Add-RecipientPermission `
        -Identity $sharedMailbox.Identity `
        -Trustee $adUser.UserPrincipalName `
        -AccessRights SendAs `
        -Confirm:$false `
        -ErrorAction Stop `
        -Verbose

    Write-Host "$User has been added to $Mailbox." -ForegroundColor Green
}
catch {
    Write-Host 'something went wrong' -ForegroundColor Red

    # Useful for troubleshooting without changing the requested message.
    Write-Verbose "Error: $($_.Exception.Message)"
    return
}

# ---------------------------------------------------------------------------
# Verify the resulting permissions
# ---------------------------------------------------------------------------

try {
    $fullAccessPermission = Get-MailboxPermission `
        -Identity $sharedMailbox.Identity `
        -User $adUser.UserPrincipalName `
        -ErrorAction Stop |
        Where-Object {
            $_.AccessRights -contains 'FullAccess' -and
            -not $_.Deny
        }

    $sendAsPermission = Get-RecipientPermission `
        -Identity $sharedMailbox.Identity `
        -Trustee $adUser.UserPrincipalName `
        -ErrorAction Stop |
        Where-Object {
            $_.AccessRights -contains 'SendAs'
        }

    if ($fullAccessPermission -and $sendAsPermission) {
        Write-Host 'Permission verification succeeded.' -ForegroundColor Green
    }
    else {
        Write-Warning 'One or more permissions could not be verified.'
    }
}
catch {
    Write-Warning "Permissions were added, but verification failed: $($_.Exception.Message)"
}