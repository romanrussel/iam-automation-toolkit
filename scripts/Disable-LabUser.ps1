<#
.SYNOPSIS
Offboarding: disables a departing user's Active Directory account.

.DESCRIPTION
Saves the user's group memberships to a text file (so access can be restored
if needed), removes the user from those groups, disables the account, stamps
the description with the date, and moves the account to a "Disabled" OU.

Run it with -WhatIf first to see what it would do without changing anything.

.EXAMPLE
.\Disable-LabUser.ps1 -SamAccountName jane.doe -DisabledOU "OU=Disabled,DC=lab,DC=local" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [string]$SamAccountName,

    [Parameter(Mandatory)]
    [string]$DisabledOU
)

Import-Module ActiveDirectory

$user = Get-ADUser -Identity $SamAccountName -Properties MemberOf

if (-not $PSCmdlet.ShouldProcess($SamAccountName, "Offboard user")) {
    return
}

# Keep a record of what the user had before removing it.
$recordFile = "$SamAccountName-groups-$(Get-Date -Format yyyyMMdd).txt"
$user.MemberOf | Out-File -FilePath $recordFile

foreach ($group in $user.MemberOf) {
    Remove-ADGroupMember -Identity $group -Members $user -Confirm:$false
}

Disable-ADAccount -Identity $user
Set-ADUser -Identity $user -Description ("Disabled {0:yyyy-MM-dd} by offboarding script" -f (Get-Date))
Move-ADObject -Identity $user.DistinguishedName -TargetPath $DisabledOU

Write-Output "Offboarded $SamAccountName. Old groups saved to $recordFile"
